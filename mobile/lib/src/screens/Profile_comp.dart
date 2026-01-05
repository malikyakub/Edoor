import 'dart:convert';
import 'package:edoor/src/utils/app_colors.dart';
import 'package:edoor/utils/logger.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import 'package:edoor/providers/profiles_provider.dart';
import 'package:edoor/providers/auth_provider.dart';
import 'package:edoor/services/supabase_service.dart';

class ProfileComp extends StatefulWidget {
  @override
  _ProfileCompState createState() => _ProfileCompState();
}

class _ProfileCompState extends State<ProfileComp> {
  DateTime? _selectedDate;
  String? _selectedFaculty;
  String? _selectedDepartment;
  String? _selectedBatch;

  List<dynamic> _faculties = [];
  List<dynamic> _departments = [];
  Map<String, dynamic>? _studentIdConfig;
  
  // Form controllers
  final _studentIdController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Focus Nodes
  final _studentIdFocusNode = FocusNode();
  final _fullNameFocusNode = FocusNode();
  final _dateOfBirthFocusNode = FocusNode();
  final _batchFocusNode = FocusNode();


  @override
  void initState() {
    super.initState();
    _loadFaculties();
    _loadStudentIds();
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _fullNameController.dispose();
    _studentIdFocusNode.dispose();
    _fullNameFocusNode.dispose();
    _dateOfBirthFocusNode.dispose();
    _batchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadFaculties() async {
    final String response = await rootBundle.loadString(
      'assets/data/faculties.json',
    );
    final data = await json.decode(response);
    setState(() {
      _faculties = data['faculties'];
    });
  }

  Future<void> _loadStudentIds() async {
    try {
      final String response = await rootBundle.loadString(
        'assets/data/student_ids.json',
      );
      final data = json.decode(response) as Map<String, dynamic>;
      setState(() {
        _studentIdConfig = data;
      });
      Logger.debug('Loaded student_ids.json successfully', tag: 'ProfileComp');
    } catch (e) {
      Logger.error('Failed to load student_ids.json: $e', tag: 'ProfileComp');
    }
  }

  /// Validate the structure and existence of the student ID.
  /// Expected format: B{batch}{facultyCode}{number}, e.g. B4SC1137
  bool _isValidStudentId(String input) {
    if (_studentIdConfig == null) return false;

    final id = input.trim().toUpperCase();

    // Basic pattern: B + 1 digit batch + 2 letters faculty + 3–4 digits id
    final regex = RegExp(r'^B(\d)([A-Z]{2})(\d{3,4})$');
    final match = regex.firstMatch(id);
    if (match == null) {
      return false;
    }

    final batchDigit = match.group(1); // "4"
    final facultyCode = match.group(2); // "SC"

    // Check that batch selection (if any) aligns with ID prefix
    if (_selectedBatch != null) {
      // Expect _selectedBatch like "Batch 4"
      final batchMatch = RegExp(r'Batch\s+(\d+)').firstMatch(_selectedBatch!);
      if (batchMatch != null && batchMatch.group(1) != batchDigit) {
        return false;
      }
    }

    // Check faculty mapping from config
    final faculties = (_studentIdConfig!['faculties'] as List<dynamic>);
    final facultyEntry = faculties.firstWhere(
      (f) => f['code']?.toString().toUpperCase() == facultyCode,
      orElse: () => null,
    );

    if (facultyEntry == null) return false;

    final validIds =
        (facultyEntry['student_ids'] as List<dynamic>).cast<String>();
    return validIds.contains(id);
  }

  void _onFacultyChanged(String? newValue) {
    setState(() {
      _selectedFaculty = newValue;
      _selectedDepartment = null;
      if (newValue != null) {
        final faculty = _faculties.firstWhere(
          (faculty) => faculty['name'] == newValue,
        );
        _departments = List<String>.from(faculty['departments']);
      } else {
        _departments = [];
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColors.primary,
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary, // Button text color
              ),
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              backgroundColor: AppColors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) {
      Logger.warning('Profile completion form validation failed', tag: 'ProfileComp');
      return;
    }

    // Validate student ID against config
    final rawStudentId = _studentIdController.text;
    if (!_isValidStudentId(rawStudentId)) {
      Logger.warning('Invalid student ID entered: $rawStudentId', tag: 'ProfileComp');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid student ID. Please check your ID and try again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Validate required fields
    if (_selectedFaculty == null || _selectedDepartment == null) {
      Logger.warning('Required fields missing: Faculty or Department not selected', tag: 'ProfileComp');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Faculty and Department'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profilesProvider = Provider.of<ProfilesProvider>(context, listen: false);
    
    final user = authProvider.user;
    if (user == null) {
      Logger.error('User not found when trying to complete profile', tag: 'ProfileComp');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not found. Please login again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    Logger.info('Completing profile for user: ${user.id}', tag: 'ProfileComp');

    // Look up faculty_id from faculty name
    String? facultyId;
    if (_selectedFaculty != null) {
      try {
        final faculties = await SupabaseService.client
            .from('faculties')
            .select('id')
            .eq('name', _selectedFaculty!)
            .maybeSingle();
        if (faculties != null) {
          facultyId = faculties['id'] as String;
          Logger.debug('Found faculty_id: $facultyId for faculty: $_selectedFaculty', tag: 'ProfileComp');
        } else {
          Logger.warning('Faculty not found in database: $_selectedFaculty', tag: 'ProfileComp');
        }
      } catch (e) {
        Logger.error('Error looking up faculty_id: $e', tag: 'ProfileComp');
      }
    }

    // Look up department_id from department name
    String? departmentId;
    if (_selectedDepartment != null && facultyId != null) {
      try {
        final departments = await SupabaseService.client
            .from('departments')
            .select('id')
            .eq('name', _selectedDepartment!)
            .eq('faculty_id', facultyId)
            .maybeSingle();
        if (departments != null) {
          departmentId = departments['id'] as String;
          Logger.debug('Found department_id: $departmentId for department: $_selectedDepartment', tag: 'ProfileComp');
        } else {
          Logger.warning('Department not found in database: $_selectedDepartment', tag: 'ProfileComp');
        }
      } catch (e) {
        Logger.error('Error looking up department_id: $e', tag: 'ProfileComp');
      }
    }

    // Prepare profile update data
    final profileData = <String, dynamic>{
      'student_id': _studentIdController.text.trim().toUpperCase(),
      'full_name': _fullNameController.text.trim(),
    };

    // Add faculty_id and department_id if found
    if (facultyId != null) {
      profileData['faculty_id'] = facultyId;
    }
    if (departmentId != null) {
      profileData['department_id'] = departmentId;
    }

    // Add optional fields if they are selected
    if (_selectedDate != null) {
      profileData['date_of_birth'] = _selectedDate!.toIso8601String();
    }
    if (_selectedBatch != null) {
      profileData['batch'] = _selectedBatch; // Using 'batch' not 'year'
      Logger.debug('Adding batch: ${_selectedBatch}', tag: 'ProfileComp');
    }

    Logger.debug('Profile data to save: $profileData', tag: 'ProfileComp');

    // Update profile
    final response = await profilesProvider.updateProfile(user.id, profileData);

    setState(() {
      _isLoading = false;
    });

    if (response.hasError) {
      final errorMessage = response.err ?? 'Unknown error';
      Logger.error(
        'Failed to save profile for user: ${user.id} - $errorMessage',
        tag: 'ProfileComp',
      );
      if (mounted) {
        // Show a user-friendly error message
        String userFriendlyMessage = 'Failed to save profile';
        if (errorMessage.contains('duplicate key') || errorMessage.contains('already exists')) {
          userFriendlyMessage = 'Profile already exists. Please try again.';
        } else if (errorMessage.contains('null value') || errorMessage.contains('not null')) {
          userFriendlyMessage = 'Please fill in all required fields.';
        } else if (errorMessage.contains('column') && errorMessage.contains('does not exist')) {
          userFriendlyMessage = 'Database error: Column mismatch. Please contact support.';
        } else {
          userFriendlyMessage = 'Failed to save profile: ${errorMessage.length > 100 ? errorMessage.substring(0, 100) + "..." : errorMessage}';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userFriendlyMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } else {
      Logger.success('Profile completed successfully for user: ${user.id}', tag: 'ProfileComp');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Navigate to home page
        Logger.info('Navigating to home page after profile completion', tag: 'ProfileComp');
        Navigator.pushReplacementNamed(context, '/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Container(
              height: screenHeight * 0.4,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/background-flag.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0.0, -30.0),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: <Widget>[
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _studentIdController,
                          focusNode: _studentIdFocusNode,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'B4SC0000',
                            labelText: 'Student ID *',
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Student ID is required';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(_fullNameFocusNode);
                          },
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _fullNameController,
                          focusNode: _fullNameFocusNode,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'john doe',
                            labelText: 'Full Name *',
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Full Name is required';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(_dateOfBirthFocusNode);
                          },
                        ),
                      const SizedBox(height: 20),
                      InkWell(
                        onTap: () {
                          _selectDate(context);
                          FocusScope.of(context).requestFocus(_batchFocusNode);
                        },
                        focusNode: _dateOfBirthFocusNode,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth',
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                          ),
                          child: Text(
                            _selectedDate == null
                                ? 'Select Date'
                                : "${_selectedDate!.toLocal()}".split(
                                    ' ',
                                  )[0],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedFaculty,
                              hint: const Text('Faculty *'),
                              isExpanded: true,
                              items: _faculties.map<DropdownMenuItem<String>>((
                                faculty,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: faculty['name'],
                                  child: Text(
                                    faculty['name'],
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: _onFacultyChanged,
                              decoration: const InputDecoration(
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Faculty is required';
                                }
                                return null;
                              },
                              onTap: () {
                                // Move focus to batch when faculty is selected
                                FocusScope.of(context).requestFocus(_batchFocusNode);
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedBatch,
                              hint: const Text('Batch'),
                              isExpanded: true,
                              focusNode: _batchFocusNode,
                              items: List.generate(15, (i) => 'Batch ${i + 1}')
                                  .map(
                                    (label) => DropdownMenuItem(
                                      child: Text(label),
                                      value: label,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (newValue) {
                                setState(() {
                                  _selectedBatch = newValue;
                                });
                                // Move focus to department when batch is selected
                                FocusScope.of(context).nextFocus();
                              },
                              decoration: const InputDecoration(
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        value: _selectedDepartment,
                        hint: const Text('Department *'),
                        isExpanded: true,
                        items: _departments.map<DropdownMenuItem<String>>((
                          department,
                        ) {
                          return DropdownMenuItem<String>(
                            value: department,
                            child: Text(
                              department,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDepartment = newValue;
                          });
                        },
                        decoration: const InputDecoration(
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Department is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _continue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          disabledBackgroundColor: Colors.grey,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'CONTINUE',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                      ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
