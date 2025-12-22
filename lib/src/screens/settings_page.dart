
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:ecodeey/src/utils/app_colors.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isEditing = false;

  late TextEditingController _studentIdController;
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneNumberController;
  late TextEditingController _passwordController;
  late TextEditingController _newPasswordController;

  DateTime? _selectedDate;
  String? _selectedFaculty;
  String? _selectedDepartment;
  String? _selectedBatch;

  List<dynamic> _faculties = [];
  List<dynamic> _departments = [];

  @override
  void initState() {
    super.initState();
    _studentIdController = TextEditingController(text: 'B4SC0000');
    _fullNameController = TextEditingController(text: 'Edward Stark');
    _emailController = TextEditingController(text: 'stark@gmail.com');
    _phoneNumberController = TextEditingController(text: '+1234567890');
    _passwordController = TextEditingController();
    _newPasswordController = TextEditingController();

    _selectedDate = DateTime(1981, 3, 12);
    _selectedFaculty = 'Faculty of Engineering';
    _selectedDepartment = 'Civil Engineering';
    _selectedBatch = 'Batch 5';
    _loadFaculties();
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    _passwordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadFaculties() async {
    final String response = await rootBundle.loadString('assets/data/faculties.json');
    final data = await json.decode(response);
    setState(() {
      _faculties = data['faculties'];
      if (_selectedFaculty != null) {
        final faculty = _faculties.firstWhere((f) => f['name'] == _selectedFaculty, orElse: () => null);
        if (faculty != null) {
          _departments = List<String>.from(faculty['departments']);
        }
      }
    });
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

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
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
                _buildFacultyBatchCard(),
                _buildProfileInfo(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight),
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 50,
          backgroundImage: NetworkImage('https://i.pinimg.com/1200x/ff/1a/59/ff1a592a6094cb36ba03cb151d42901b.jpg'),
        ),
        const SizedBox(height: 10),
        Text(
          _fullNameController.text,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          'VID: ${_studentIdController.text}',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildFacultyBatchCard() {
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
                  children: const [
                    Text(
                      'Faculty',
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Computer Science',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Batch No',
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '2021 – 2025',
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
              const Icon(
                Icons.school,
                color: Colors.white,
                size: 32,
              ),
            ],
          ),
          SizedBox(height: 50,)
        ],
      )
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
          // Editable fields
          TextFormField(
            controller: _fullNameController,
            readOnly: !_isEditing,
            decoration: InputDecoration(
              labelText: 'Full Name',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _isEditing ? Colors.grey : Colors.transparent),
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
                borderSide: BorderSide(color: _isEditing ? Colors.grey : Colors.transparent),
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
                  borderSide: BorderSide(color: _isEditing ? Colors.grey : Colors.transparent),
                ),
              ),
              child: Text(
                _selectedDate == null
                    ? 'Select Date'
                    : "${_selectedDate!.toLocal()}".split(' ')[0],
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _phoneNumberController,
            readOnly: !_isEditing,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _isEditing ? Colors.grey : Colors.transparent),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.blue),
              ),
            ),
          ),
          if (_isEditing) ...[
            const SizedBox(height: 20),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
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
                labelText: 'New Password',
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          const Text("School Information", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),

          // Disabled fields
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
            value: _selectedFaculty,
            hint: const Text('Faculty'),
            isExpanded: true,
            items: _faculties.map<DropdownMenuItem<String>>((faculty) {
              return DropdownMenuItem<String>(
                value: faculty['name'],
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
            value: _selectedDepartment,
            hint: const Text('Department'),
            isExpanded: true,
            items: _departments.map<DropdownMenuItem<String>>((department) {
              return DropdownMenuItem<String>(
                value: department,
                child: Text(department, overflow: TextOverflow.ellipsis),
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
                .map((label) => DropdownMenuItem(
                      child: Text(label),
                      value: label,
                    ))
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
          SizedBox(height: 50,)
        ],
      ),
    );
  }
}
