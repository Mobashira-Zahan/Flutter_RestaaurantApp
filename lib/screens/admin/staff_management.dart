// lib/screens/admin/staff_management.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/models/user_model.dart';
import 'package:restaurant/models/staff_model.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/core/enums/staff_role.dart';
import 'package:restaurant/core/utils/validators.dart';

class StaffManagement extends StatefulWidget {
  const StaffManagement({Key? key}) : super(key: key);

  @override
  State<StaffManagement> createState() => _StaffManagementState();
}

class _StaffManagementState extends State<StaffManagement> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _salaryController = TextEditingController();

  // ➕ New shift controllers
  final _shiftStartController = TextEditingController();
  final _shiftEndController = TextEditingController();

  StaffRole? _selectedRole;
  int? _editingUserId; // users.id
  int? _editingStaffId; // staff.id (নতুন)

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<StaffProvider>(context, listen: false).loadStaff();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _salaryController.dispose();
    _shiftStartController.dispose(); // dispose added
    _shiftEndController.dispose(); // dispose added
    super.dispose();
  }

  void _clearForm() {
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _phoneController.clear();
    _salaryController.clear();
    _shiftStartController.clear(); // clear added
    _shiftEndController.clear(); // clear added
    setState(() {
      _selectedRole = null;
      _editingUserId = null;
      _editingStaffId = null;
    });
  }

  void _editStaff(Map<String, dynamic> staffData) {
    setState(() {
      _editingUserId = staffData['id']; // users.id
      _editingStaffId = staffData['staff_id']; // staff.id (নিশ্চিত করুন)
      _nameController.text = staffData['name'] ?? '';
      _emailController.text = staffData['email'] ?? '';
      _phoneController.text = staffData['phone'] ?? '';
      _salaryController.text = staffData['salary']?.toString() ?? '';
      _shiftStartController.text = staffData['shift_start'] ?? ''; // added
      _shiftEndController.text = staffData['shift_end'] ?? ''; // added
      _selectedRole = StaffRole.values.firstWhere(
        (e) => e.name == staffData['staff_role'],
        orElse: () => StaffRole.waiter,
      );
    });
  }

  Future<void> _saveStaff() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRole == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select staff role')));
      return;
    }
    final staffProvider = Provider.of<StaffProvider>(context, listen: false);

    if (_editingUserId == null) {
      // ➕ Add new staff
      final user = UserModel(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: 'staff',
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );
      final staff = StaffModel(
        userId: 0, // will be set in repo
        staffRole: _selectedRole!.name,
        salary: double.tryParse(_salaryController.text.trim()),
        joiningDate: DateTime.now().toIso8601String(),
        shiftStart: _shiftStartController.text.trim(), // added
        shiftEnd: _shiftEndController.text.trim(), // added
      );
      final success = await staffProvider.addStaff(user, staff);
      if (success) _clearForm();
    } else {
      // ✏️ Update existing staff
      final user = UserModel(
        id: _editingUserId,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController
            .text, // note: password may not be changed in edit
        role: 'staff',
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        createdAt: '', // will be overwritten in repo
      );
      final staff = StaffModel(
        id: _editingStaffId,
        userId: _editingUserId!,
        staffRole: _selectedRole!.name,
        salary: double.tryParse(_salaryController.text.trim()),
        joiningDate: '', // will be overwritten
        shiftStart: _shiftStartController.text.trim(), // added
        shiftEnd: _shiftEndController.text.trim(), // added
      );
      await staffProvider.updateStaff(user, staff);
      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Staff updated successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final staffProvider = Provider.of<StaffProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Staff Management')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    validator: Validators.validateName,
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    validator: Validators.validateEmail,
                  ),
                  const SizedBox(height: 8),
                  if (_editingUserId == null)
                    CustomTextField(
                      controller: _passwordController,
                      label: 'Password',
                      obscureText: true,
                      validator: Validators.validatePassword,
                    ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _phoneController,
                    label: 'Phone',
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        return Validators.validatePhone(value);
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _salaryController,
                    label: 'Salary',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  // ➕ Shift start & end fields
                  CustomTextField(
                    controller: _shiftStartController,
                    label: 'Shift Start (e.g. 09:00)',
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _shiftEndController,
                    label: 'Shift End (e.g. 17:00)',
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<StaffRole>(
                    value: _selectedRole,
                    items: StaffRole.values.map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role.displayName),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedRole = val),
                    decoration: const InputDecoration(labelText: 'Role'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          onPressed: _saveStaff,
                          text: _editingUserId == null
                              ? 'Add Staff'
                              : 'Update Staff',
                        ),
                      ),
                      if (_editingUserId != null)
                        TextButton(
                          onPressed: _clearForm,
                          child: const Text('Cancel'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: staffProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: staffProvider.staffList.length,
                    itemBuilder: (ctx, index) {
                      final staff = staffProvider.staffList[index];
                      return ListTile(
                        title: Text(staff['name']),
                        subtitle: Text(
                          '${staff['staff_role']} - ${staff['email']}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _editStaff(staff),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                // staff['id'] হলো users.id
                                await staffProvider.deleteStaff(staff['id']);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
