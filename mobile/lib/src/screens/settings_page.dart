import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:edoor/src/utils/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:edoor/providers/auth_provider.dart';
import 'package:edoor/providers/profiles_provider.dart';
import 'package:edoor/services/supabase_service.dart';
import 'package:edoor/utils/logger.dart';
import 'package:image_picker/image_picker.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isEditing = false;
  bool _isLoading = true;
  bool _isSaving = false;

  late TextEditingController _studentIdController;
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _newPasswordController;

  DateTime? _selectedDate;
  String? _selectedFacultyId;
  String? _selectedDepartmentId;
  String? _selectedBatch;

  List<Map<String, dynamic>> _faculties = [];
  List<Map<String, dynamic>> _departments = [];
  Map<String, dynamic>? _profile;

  String? _facultyName;
  File? _selectedImage;
  bool _isUploadingImage = false;
  List<Map<String, dynamic>> _allowedElections = [];
  bool _isCheckingElections = true;

  @override
  void initState() {
    super.initState();
    _studentIdController = TextEditingController();
    _fullNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _loadProfileData().then((_) {
      _checkAllowedElections();
    });
  }

  Future<void> _checkAllowedElections() async {
    if (!mounted) return;
    setState(() {
      _isCheckingElections = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;
      if (user != null) {
        final elections = await SupabaseService.getActiveAllowedElections(
          user.id,
        );
        if (mounted) {
          setState(() {
            _allowedElections = elections;
          });
        }
      }
    } catch (e) {
      Logger.error('Error checking allowed elections: $e', tag: 'SettingsPage');
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingElections = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final profilesProvider = Provider.of<ProfilesProvider>(
        context,
        listen: false,
      );

      final user = authProvider.user;
      if (user == null) {
        Logger.error('No user found when loading profile', tag: 'SettingsPage');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Load profile
      final profileResponse = await profilesProvider.getCurrentProfile();
      if (profileResponse.isSuccess && profileResponse.data != null) {
        _profile = profileResponse.data;

        // Populate form fields
        _fullNameController.text = _profile!['full_name'] ?? '';
        _emailController.text = _profile!['email'] ?? user.email ?? '';
        _studentIdController.text = _profile!['student_id'] ?? '';
        _selectedBatch = _profile!['batch'];

        // Parse date of birth
        if (_profile!['date_of_birth'] != null) {
          try {
            _selectedDate = DateTime.parse(_profile!['date_of_birth']);
          } catch (e) {
            Logger.warning(
              'Error parsing date_of_birth: $e',
              tag: 'SettingsPage',
            );
          }
        }

        // Load faculty and department if IDs exist
        _selectedFacultyId = _profile!['faculty_id'];
        _selectedDepartmentId = _profile!['department_id'];

        // Load faculties from database
        await _loadFacultiesFromDatabase();

        // Load departments if faculty is selected
        if (_selectedFacultyId != null) {
          await _loadDepartmentsFromDatabase(_selectedFacultyId!);
        }

        // Update faculty name
        if (_selectedFacultyId != null && _faculties.isNotEmpty) {
          final faculty = _faculties.firstWhere(
            (f) => f['id'] == _selectedFacultyId,
            orElse: () => {},
          );
          if (faculty.isNotEmpty) {
            _facultyName = faculty['name'];
          }
        }
      } else {
        // Profile doesn't exist, use user email
        _emailController.text = user.email ?? '';
        _fullNameController.text = user.email?.split('@')[0] ?? '';
        await _loadFacultiesFromDatabase();
      }
    } catch (e) {
      Logger.error('Error loading profile data: $e', tag: 'SettingsPage');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFacultiesFromDatabase() async {
    try {
      final supabaseService = SupabaseService();
      final faculties = await supabaseService.getFaculties();
      setState(() {
        _faculties = faculties;

        // Find faculty name if faculty_id is set
        if (_selectedFacultyId != null) {
          final faculty = _faculties.firstWhere(
            (f) => f['id'] == _selectedFacultyId,
            orElse: () => {},
          );
          if (faculty.isNotEmpty) {
            _facultyName = faculty['name'];
          }
        }
      });
    } catch (e) {
      Logger.error('Error loading faculties: $e', tag: 'SettingsPage');
    }
  }

  Future<void> _loadDepartmentsFromDatabase(String facultyId) async {
    try {
      final supabaseService = SupabaseService();
      final departments = await supabaseService.getDepartments(facultyId);
      setState(() {
        _departments = departments;
      });
    } catch (e) {
      Logger.error('Error loading departments: $e', tag: 'SettingsPage');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _toggleEditing() async {
    if (_isEditing) {
      // Save changes
      await _saveProfile();
    } else {
      // Enter edit mode
      setState(() {
        _isEditing = true;
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final profilesProvider = Provider.of<ProfilesProvider>(
        context,
        listen: false,
      );

      final user = authProvider.user;
      if (user == null) {
        _showError('User not found. Please login again.');
        setState(() {
          _isSaving = false;
          _isEditing = false;
        });
        return;
      }

      // Prepare update data (don't update school info fields)
      final updateData = <String, dynamic>{
        'full_name': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        // Note: student_id, faculty_id, department_id, batch are not updated (read-only)
      };

      // Add optional fields (school info fields are read-only and not updated)
      if (_selectedDate != null) {
        updateData['date_of_birth'] = _selectedDate!.toIso8601String();
      }

      // Update profile
      final response = await profilesProvider.updateProfile(
        user.id,
        updateData,
      );

      if (response.hasError) {
        _showError('Failed to update profile: ${response.err}');
        setState(() {
          _isSaving = false;
        });
        return;
      }

      // Update password if provided
      if (_newPasswordController.text.isNotEmpty) {
        if (_passwordController.text.isEmpty) {
          _showError('Please enter your current password to change it.');
          setState(() {
            _isSaving = false;
          });
          return;
        }

        // Verify current password by attempting to sign in
        try {
          await SupabaseService.client.auth.signInWithPassword(
            email: user.email!,
            password: _passwordController.text,
          );

          // If successful, update password
          final passwordResponse = await authProvider.updatePassword(
            _newPasswordController.text,
          );
          if (passwordResponse.hasError) {
            _showError('Failed to update password: ${passwordResponse.err}');
            setState(() {
              _isSaving = false;
            });
            return;
          }
        } catch (e) {
          _showError('Current password is incorrect.');
          setState(() {
            _isSaving = false;
          });
          return;
        }
      }

      // Reload profile data
      await _loadProfileData();

      _showSuccess('Profile updated successfully!');
      setState(() {
        _isEditing = false;
        _isSaving = false;
        _passwordController.clear();
        _newPasswordController.clear();
      });
    } catch (e) {
      Logger.error('Error saving profile: $e', tag: 'SettingsPage');
      _showError('An error occurred: $e');
      setState(() {
        _isSaving = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          _isSaving
              ? Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.secondary,
                      ),
                    ),
                  ),
                )
              : TextButton(
                  onPressed: _toggleEditing,
                  child: Text(
                    _isEditing ? 'Save' : 'Edit Profile',
                    style: TextStyle(color: AppColors.secondary),
                  ),
                ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Stack(
              children: <Widget>[
                if (_allowedElections.isNotEmpty)
                  _buildVoteCard()
                else
                  _buildSchoolInfoCard(),
                _buildProfileInfo(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();

      // Show dialog to choose between camera and gallery
      final ImageSource? source = await showDialog<ImageSource>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );

      if (source == null) return;

      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 90,
      );

      if (image != null) {
        final imageFile = File(image.path);
        setState(() {
          _selectedImage = imageFile;
        });
        await _uploadProfileImage();
      }
    } catch (e) {
      Logger.error('Error picking image: $e', tag: 'SettingsPage');
      String errorMessage = 'Failed to pick image';
      if (e.toString().contains('permission')) {
        errorMessage =
            'Please grant camera and storage permissions in app settings';
      } else if (e.toString().contains('channel-error')) {
        errorMessage =
            'Image picker not available. Please restart the app or check permissions.';
      }
      _showError(errorMessage);
    }
  }

  Future<void> _uploadProfileImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isUploadingImage = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final profilesProvider = Provider.of<ProfilesProvider>(
        context,
        listen: false,
      );

      final user = authProvider.user;
      if (user == null) {
        _showError('User not found. Please login again.');
        setState(() {
          _isUploadingImage = false;
        });
        return;
      }

      // Read image file bytes
      final imageBytes = await _selectedImage!.readAsBytes();

      // Get file extension
      final fileName = _selectedImage!.path.split('/').last;
      final fileExtension = fileName.split('.').last.toLowerCase();

      // Upload to Supabase Storage
      final supabaseService = SupabaseService();
      final imageUrl = await supabaseService.uploadProfileImage(
        user.id,
        imageBytes,
        fileExtension,
      );

      Logger.success('Profile image uploaded: $imageUrl', tag: 'SettingsPage');

      // Update profile with new image URL
      final updateResponse = await profilesProvider.updateProfile(user.id, {
        'profile_image_url': imageUrl,
      });

      if (updateResponse.hasError) {
        _showError('Failed to update profile image URL: ${updateResponse.err}');
      } else {
        // Reload profile data to get updated image URL
        await _loadProfileData();
        _showSuccess('Profile image updated successfully!');
      }

      setState(() {
        _isUploadingImage = false;
        _selectedImage = null;
      });
    } catch (e) {
      Logger.error('Error uploading profile image: $e', tag: 'SettingsPage');
      _showError('Failed to upload image: $e');
      setState(() {
        _isUploadingImage = false;
      });
    }
  }

  Widget _buildHeader() {
    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight),
        const SizedBox(height: 20),
        Stack(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundImage: _selectedImage != null
                  ? FileImage(_selectedImage!)
                  : (_profile != null && _profile!['profile_image_url'] != null
                            ? NetworkImage(_profile!['profile_image_url'])
                            : null)
                        as ImageProvider?,
              child:
                  _selectedImage == null &&
                      (_profile == null ||
                          _profile!['profile_image_url'] == null)
                  ? Icon(Icons.person, size: 60, color: Colors.grey)
                  : null,
            ),
            if (_isEditing)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: _isUploadingImage
                      ? Center(
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        )
                      : IconButton(
                          icon: Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                          onPressed: _pickImage,
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(),
                        ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _fullNameController.text.isNotEmpty
              ? _fullNameController.text
              : 'User',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          _studentIdController.text.isNotEmpty
              ? 'VID: ${_studentIdController.text}'
              : 'No Student ID',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildVoteCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween, // Pushes children to the ends
            crossAxisAlignment:
                CrossAxisAlignment.center, // Vertically center items in the row
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment
                    .start, // Left-aligns the text in the column
                children: [
                  Text(
                    'You are allowed to vote in',
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(height: 5),
                  if (_allowedElections.length == 1)
                    Text(
                      _allowedElections.first['name'],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    Text(
                      '${_allowedElections.length} elections',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/vote',
                    arguments: _allowedElections,
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.transparent,
                  side: BorderSide(color: Colors.white, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                child: Text(
                  'Vote',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ],
          ),
          SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildSchoolInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Faculty', style: TextStyle(color: Colors.white70)),
                    SizedBox(height: 5),
                    Text(
                      _facultyName ?? 'Not set',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text('Batch No', style: TextStyle(color: Colors.white70)),
                    SizedBox(height: 5),
                    Text(
                      _selectedBatch ?? 'Not set',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.school, color: Colors.white, size: 32),
            ],
          ),
          SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildProfileInfo() {
    return Container(
      margin: const EdgeInsets.only(top: 125.0),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: <Widget>[
          TextFormField(
            controller: _fullNameController,
            readOnly: !_isEditing,
            decoration: InputDecoration(
              labelText: 'Full Name',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: _isEditing ? Colors.grey : Colors.transparent,
                ),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.blue),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _emailController,
            readOnly: !_isEditing,
            decoration: InputDecoration(
              labelText: 'Email',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: _isEditing ? Colors.grey : Colors.transparent,
                ),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.blue),
              ),
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: _isEditing ? () => _selectDate(context) : null,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Date of Birth',
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: _isEditing ? Colors.grey : Colors.transparent,
                  ),
                ),
              ),
              child: Text(
                _selectedDate == null
                    ? 'Select Date'
                    : "${_selectedDate!.toLocal()}".split(' ')[0],
              ),
            ),
          ),
          if (_isEditing) ...[
            const SizedBox(height: 20),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current Password (to change password)',
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password (optional)',
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          const Text(
            "School Information",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 20),
          // School Information - Always disabled (read-only)
          TextFormField(
            controller: _studentIdController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Student ID',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _selectedFacultyId,
            hint: const Text('Faculty'),
            isExpanded: true,
            items: _faculties.map<DropdownMenuItem<String>>((faculty) {
              return DropdownMenuItem<String>(
                value: faculty['id'],
                child: Text(faculty['name'], overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: null, // Always disabled
            decoration: const InputDecoration(
              labelText: 'Faculty',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              disabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _selectedDepartmentId,
            hint: const Text('Department'),
            isExpanded: true,
            items: _departments.map<DropdownMenuItem<String>>((department) {
              return DropdownMenuItem<String>(
                value: department['id'],
                child: Text(
                  department['name'],
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: null, // Always disabled
            decoration: const InputDecoration(
              labelText: 'Department',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              disabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _selectedBatch,
            hint: const Text('Batch'),
            isExpanded: true,
            items: List.generate(15, (i) => 'Batch ${i + 1}')
                .map(
                  (label) => DropdownMenuItem(child: Text(label), value: label),
                )
                .toList(),
            onChanged: null, // Always disabled
            decoration: const InputDecoration(
              labelText: 'Batch',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              disabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
            ),
          ),
          SizedBox(height: 50),
        ],
      ),
    );
  }
}
