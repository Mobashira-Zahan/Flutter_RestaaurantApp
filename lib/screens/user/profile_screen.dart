// lib/screens/user/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/models/user_model.dart';
import 'package:restaurant/core/utils/validators.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone ?? '';
      _addressController.text = user.address ?? '';
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser!;
    user.name = _nameController.text.trim();
    user.email = _emailController.text.trim();
    user.phone = _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim();
    user.address = _addressController.text.trim().isEmpty ? null : _addressController.text.trim();
    user.updatedAt = DateTime.now().toIso8601String();
    // In a real app, you'd call an update method in authProvider.
    // We'll assume authProvider has an updateUser method.
    // For now, we'll just show success.
    setState(() {
      _isEditing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated (mock)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                if (!_isEditing) _loadUser(); // revert changes
              });
            },
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[300],
                      child: const Icon(Icons.person, size: 50),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      enabled: _isEditing,
                      validator: _isEditing ? Validators.validateName : null,
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _emailController,
                      label: 'Email',
                      enabled: _isEditing,
                      validator: _isEditing ? Validators.validateEmail : null,
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _phoneController,
                      label: 'Phone',
                      enabled: _isEditing,
                      keyboardType: TextInputType.phone,
                      validator: _isEditing
                          ? (value) {
                              if (value != null && value.isNotEmpty) {
                                return Validators.validatePhone(value);
                              }
                              return null;
                            }
                          : null,
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _addressController,
                      label: 'Address',
                      enabled: _isEditing,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    if (_isEditing)
                      AppButton(
                        onPressed: _saveProfile,
                        text: 'Save Changes',
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}