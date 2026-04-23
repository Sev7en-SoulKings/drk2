import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/user.dart';
import '../providers/auth_provider.dart';
import '../providers/request_provider.dart';
import '../widgets/theme_toggle_button.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _childrenController = TextEditingController(text: '0');
  
  DateTime? _dateOfBirth;
  UserRole? _selectedRole;
  String? _requestId;
  
  // Biographical Information
  String _gender = 'male';
  bool _isMarried = false;
  String _partnerStatus = 'alive';
  bool _hasChildren = false;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uri = GoRouterState.of(context).uri;
    final roleParam = uri.queryParameters['role'];
    final idParam = uri.queryParameters['id'];
    final nameParam = uri.queryParameters['name'];
    
    if (roleParam != null && _selectedRole == null) {
      _selectedRole = UserRoleExtension.fromString(roleParam);
    }
    
    if (idParam != null && _requestId == null) {
      _requestId = idParam;
      if (nameParam != null) {
        final names = nameParam.split(' ');
        if (names.isNotEmpty) _firstNameController.text = names[0];
        if (names.length > 1) _lastNameController.text = names.sublist(1).join(' ');
      }
      
      // Load other bio info from request
      final dobStr = uri.queryParameters['dob'];
      if (dobStr != null && dobStr.isNotEmpty) {
        _dateOfBirth = DateFormat('yyyy-MM-dd').parse(dobStr);
      }
      _gender = uri.queryParameters['gender'] ?? 'male';
      _isMarried = uri.queryParameters['married'] == 'true';
      _partnerStatus = uri.queryParameters['partner'] ?? 'alive';
      _hasChildren = uri.queryParameters['hasChildren'] == 'true';
      _childrenController.text = uri.queryParameters['children'] ?? '0';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _childrenController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate() || _selectedRole == null) {
      if (_dateOfBirth == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select Date of Birth')));
      }
      return;
    }

    final authNotifier = ref.read(authNotifierProvider.notifier);
    try {
      await authNotifier.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: _usernameController.text.trim(),
        role: _selectedRole!,
        dateOfBirth: _dateOfBirth,
        gender: _gender,
        isMarried: _isMarried,
        partnerStatus: _isMarried ? _partnerStatus : null,
        hasChildren: _hasChildren,
        childrenCount: _hasChildren ? int.tryParse(_childrenController.text) ?? 0 : 0,
      );

      final state = ref.read(authNotifierProvider);
      if (state.hasValue && state.value != null) {
        if (_requestId != null) {
          await ref.read(requestNotifierProvider.notifier).removeRequest(_requestId!);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created!'), backgroundColor: Colors.green));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final currentUser = authState.value;
    final isIT = currentUser?.role == UserRole.it;

    return Scaffold(
      appBar: AppBar(
        title: Text(isIT ? 'Account Provisioning' : 'Sign Up'),
        actions: const [ThemeToggleButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isIT) ...[
                const Text(
                  'Provisioning User Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
                const SizedBox(height: 16),
              ],
              // Row: First Name & Last Name
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _firstNameController,
                      label: 'First Name',
                      icon: Icons.person,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter first name';
                        if (v.length < 2) return 'At least 2 characters';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v)) return 'Letters only';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _lastNameController,
                      label: 'Last Name',
                      icon: Icons.person_outline,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter last name';
                        if (v.length < 2) return 'At least 2 characters';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v)) return 'Letters only';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Username
              _buildTextField(
                controller: _usernameController,
                label: 'Username',
                icon: Icons.alternate_email,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter username';
                  if (v.length < 3) return 'At least 3 characters';
                  if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v)) return 'Letters, numbers, underscores only';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Email
              _buildTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter email';
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) {
                    return 'Enter a valid email (e.g., name@example.com)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Date of Birth
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _dateOfBirth == null ? 'Select date' : DateFormat('yyyy-MM-dd').format(_dateOfBirth!),
                    style: TextStyle(color: _dateOfBirth == null ? Colors.grey : null),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Biographical Section
              // ... (unchanged)
              const Text(
                'Biographical Information',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                items: ['male', 'female', 'other'].map((g) => DropdownMenuItem(
                  value: g,
                  child: Text(g.toUpperCase()),
                )).toList(),
                onChanged: (v) => setState(() => _gender = v!),
              ),
              const SizedBox(height: 16),
              
              SwitchListTile(
                title: const Text('Is Married'),
                subtitle: const Text('Check if the user is currently married'),
                value: _isMarried,
                onChanged: (v) => setState(() => _isMarried = v),
                secondary: const Icon(Icons.favorite),
                contentPadding: EdgeInsets.zero,
              ),
              if (_isMarried) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _partnerStatus,
                  decoration: const InputDecoration(
                    labelText: 'Partner Status',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.people),
                  ),
                  items: ['alive', 'deceased'].map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(s.toUpperCase()),
                  )).toList(),
                  onChanged: (v) => setState(() => _partnerStatus = v!),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Has Children'),
                subtitle: const Text('Check if the user has any children'),
                value: _hasChildren,
                onChanged: (v) => setState(() => _hasChildren = v),
                secondary: const Icon(Icons.child_care),
                contentPadding: EdgeInsets.zero,
              ),
              if (_hasChildren) ...[
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _childrenController,
                  label: 'Number of Children',
                  icon: Icons.numbers,
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 24),
              
              // Passwords
              _buildTextField(
                controller: _passwordController,
                label: 'Password',
                icon: Icons.lock,
                isPassword: true,
                obscureText: _obscurePassword,
                onToggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter password';
                  if (v.length < 8) return 'Must be at least 8 characters';
                  if (!v.contains(RegExp(r'[A-Z]'))) return 'Must have an uppercase letter';
                  if (!v.contains(RegExp(r'[0-9]'))) return 'Must have a number';
                  if (!v.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return 'Must have a special character';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _confirmPasswordController,
                label: 'Confirm Password',
                icon: Icons.lock_outline,
                isPassword: true,
                obscureText: _obscureConfirmPassword,
                onToggleVisibility: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                validator: (v) {
                  if (v != _passwordController.text) return 'Passwords do not match';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              // Role Selection
              DropdownButtonFormField<UserRole>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                items: UserRole.values.where((r) => r != UserRole.it).map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role.value.toUpperCase()),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedRole = v),
                validator: (v) => v == null ? 'Please select a role' : null,
              ),
              const SizedBox(height: 32),
              
              const SizedBox(height: 32),
              
              // Sign Up Button
              ElevatedButton(
                onPressed: authState.isLoading ? null : _handleSignup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 4,
                ),
                child: authState.isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Create Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(obscureText ? Icons.visibility : Icons.visibility_off),
                onPressed: onToggleVisibility,
              )
            : null,
      ),
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator ?? (value) => (value == null || value.isEmpty) ? 'Required' : null,
    );
  }
}
