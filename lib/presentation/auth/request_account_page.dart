import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';
import '../providers/request_provider.dart';
import '../widgets/theme_toggle_button.dart';

class RequestAccountPage extends ConsumerStatefulWidget {
  const RequestAccountPage({super.key});

  @override
  ConsumerState<RequestAccountPage> createState() => _RequestAccountPageState();
}

class _RequestAccountPageState extends ConsumerState<RequestAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _childrenController = TextEditingController(text: '0');
  UserRole? _selectedRole;
  DateTime? _dateOfBirth;
  bool _isMarried = false;
  String _partnerStatus = 'alive';
  bool _hasChildren = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uri = GoRouterState.of(context).uri;
    final roleParam = uri.queryParameters['role'];
    if (roleParam != null && _selectedRole == null) {
      _selectedRole = UserRoleExtension.fromString(roleParam);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _childrenController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate() || _selectedRole == null || _dateOfBirth == null) {
      if (_dateOfBirth == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your date of birth')),
        );
      }
      return;
    }

    final notifier = ref.read(requestNotifierProvider.notifier);
    await notifier.submitRequest(
      fullName: _nameController.text.trim(),
      role: _selectedRole!,
      dateOfBirth: _dateOfBirth!,
      gender: 'male', // Default or handle elsewhere
      isMarried: _isMarried,
      partnerStatus: _isMarried ? _partnerStatus : null,
      hasChildren: _hasChildren,
      childrenCount: _hasChildren ? int.tryParse(_childrenController.text) ?? 0 : 0,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request sent to IT! Please Wait for approval.'),
          backgroundColor: Colors.green,
        ),
      );
      context.go(AppConstants.loginRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Request'),
        actions: const [ThemeToggleButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Personal & Family Information',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Applying for: ${_selectedRole?.value.toUpperCase()}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              
              // Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter your full name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter your name';
                  if (RegExp(r'[0-9]').hasMatch(value)) return 'No numbers allowed in names';
                  if (value.contains('@')) return 'Email addresses are not allowed as names';
                  if (!RegExp(r'^[a-zA-Z\s\.]+$').hasMatch(value)) return 'Only letters, spaces and dots allowed';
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
                    _dateOfBirth == null
                        ? 'Select your birthday'
                        : DateFormat('yyyy-MM-dd').format(_dateOfBirth!),
                  ),
                ),
              ),
              // Marital Status
              SwitchListTile(
                title: const Text('Are you married?'),
                value: _isMarried,
                secondary: const Icon(Icons.favorite),
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => setState(() => _isMarried = v),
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
              const SizedBox(height: 16),
              
              // Children
              SwitchListTile(
                title: const Text('Do you have kids?'),
                value: _hasChildren,
                secondary: const Icon(Icons.child_care),
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => setState(() => _hasChildren = v),
              ),
              if (_hasChildren) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _childrenController,
                  decoration: const InputDecoration(
                    labelText: 'Number of Children',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.numbers),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (int.tryParse(v) == null) return 'Invalid number';
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Request Account', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Change Role'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
