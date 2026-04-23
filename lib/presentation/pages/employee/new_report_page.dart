import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/report.dart';
import '../../../domain/entities/user.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../presentation/providers/report_provider.dart';
import '../../widgets/juice_form_field.dart';

class NewReportPage extends ConsumerStatefulWidget {
  const NewReportPage({super.key});

  @override
  ConsumerState<NewReportPage> createState() => _NewReportPageState();
}

class _NewReportPageState extends ConsumerState<NewReportPage> {
  final _formKey = GlobalKey<FormState>();
  final List<Juice> _juices = [];

  void _addJuice() {
    setState(() {
      _juices.add(Juice(
        name: '',
        arabicName: '',
        brix: 0,
        temperature: 0,
        viscosity: 0,
        ph: 0,
      ));
    });
  }

  void _removeJuice(int index) {
    setState(() {
      _juices.removeAt(index);
    });
  }

  void _updateJuice(int index, Juice juice) {
    setState(() {
      _juices[index] = juice;
    });
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;
    if (_juices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one juice')),
      );
      return;
    }

    // Validate all juices
    for (var juice in _juices) {
      if (juice.name.isEmpty || juice.arabicName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all juice fields')),
        );
        return;
      }
    }

    final user = ref.read(authNotifierProvider).valueOrNull;
    if (user == null || user.role != UserRole.employee) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be an employee to create a report')),
      );
      return;
    }

    final now = DateTime.now();
    final expiresAt = now.add(const Duration(days: 30));

    final report = Report(
      reportId: '', // Will be set by repository
      submittedBy: SubmittedBy(
        uid: user.uid,
        name: user.fullName,
        email: user.email,
      ),
      role: 'employee',
      submittedAt: now,
      expiresAt: expiresAt,
      juices: _juices,
    );

    try {
      final reportNotifier = ref.read(reportNotifierProvider.notifier);
      await reportNotifier.createReport(report);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report created successfully')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create report: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(reportNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Juice Report'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add Juice Production Data',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              ...List.generate(_juices.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: JuiceFormField(
                    juice: _juices[index],
                    onChanged: (juice) => _updateJuice(index, juice),
                    onRemove: () => _removeJuice(index),
                    showRemove: _juices.length > 1,
                  ),
                );
              }),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _addJuice,
                icon: const Icon(Icons.add),
                label: const Text('Add Juice'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: reportState.isLoading ? null : _submitReport,
                child: reportState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
