import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/report.dart';
import '../../../domain/entities/user.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../presentation/providers/report_provider.dart';
import '../../../core/constants/juice_list.dart';
import '../../../core/theme/app_theme.dart';

import '../../widgets/theme_toggle_button.dart';

class NewReportPage extends ConsumerStatefulWidget {
  final Report? existingReport;

  const NewReportPage({super.key, this.existingReport});

  @override
  ConsumerState<NewReportPage> createState() => _NewReportPageState();
}

class _NewReportPageState extends ConsumerState<NewReportPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, Map<String, TextEditingController>> _juiceControllers = {};

  @override
  void initState() {
    super.initState();
    // Initialize controllers for first 10 juices only
    for (var juice in JuiceList.juices.take(10)) {
      _juiceControllers[juice.name] = {
        'brix': TextEditingController(),
        'ph': TextEditingController(),
        'temperature': TextEditingController(),
        'viscosity': TextEditingController(),
      };
    }

    // If editing an existing report, prefill controllers with its data
    final existing = widget.existingReport;
    if (existing != null) {
      for (var juice in existing.juices) {
        final controllers = _juiceControllers[juice.name];
        if (controllers != null) {
          controllers['brix']!.text =
              juice.brix == 0 ? '' : juice.brix.toString();
          controllers['ph']!.text =
              juice.ph == 0 ? '' : juice.ph.toString();
          controllers['temperature']!.text =
              juice.temperature == 0 ? '' : juice.temperature.toString();
          controllers['viscosity']!.text =
              juice.viscosity == 0 ? '' : juice.viscosity.toString();
        }
      }
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controllers in _juiceControllers.values) {
      for (var controller in controllers.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  List<Juice> _getFilledJuices() {
    final List<Juice> juices = [];
    for (var juiceItem in JuiceList.juices.take(10)) {
      final controllers = _juiceControllers[juiceItem.name]!;
      final brix = double.tryParse(controllers['brix']!.text) ?? 0;
      final ph = double.tryParse(controllers['ph']!.text) ?? 0;
      final temperature = double.tryParse(controllers['temperature']!.text) ?? 0;
      final viscosity = double.tryParse(controllers['viscosity']!.text) ?? 0;

      // Only add juice if at least one field is filled
      if (brix > 0 || ph > 0 || temperature > 0 || viscosity > 0) {
        juices.add(Juice(
          name: juiceItem.name,
          arabicName: juiceItem.arabicName,
          brix: brix,
          ph: ph,
          temperature: temperature,
          viscosity: viscosity,
        ));
      }
    }
    return juices;
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    final juices = _getFilledJuices();
    if (juices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill at least one juice entry')),
      );
      return;
    }

    final user = ref.read(authNotifierProvider).valueOrNull;
    if (user == null || user.role != UserRole.employee) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be an employee to create a report')),
      );
      return;
    }

    try {
      final reportNotifier = ref.read(reportNotifierProvider.notifier);
      if (widget.existingReport != null) {
        // Editing a commented report: update juices, clear manager comment,
        // mark comment as done, and unassign from any employee.
        final updatedReport = widget.existingReport!.copyWith(
          juices: juices,
          managerComment: null,
          commentReviewedByEmployee: true,
          assignedToEmail: null,
          assignedByEmail: null,
        );
        await reportNotifier.updateReport(updatedReport);

        // Ensure dependent UI refreshes after update.
        ref.invalidate(myReportsProvider);
        ref.invalidate(allReportsProvider);
      } else {
        final now = DateTime.now().toUtc();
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
          juices: juices,
        );

        await reportNotifier.createReport(report);
      }

      if (mounted) {
        final message = widget.existingReport != null
            ? 'Report updated successfully'
            : 'Report created successfully';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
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
    final isEditing = widget.existingReport != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Report' : 'Report Entry'),
        actions: const [
          ThemeToggleButton(),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing
                    ? 'Update juice measurements for this report'
                    : 'Enter juice measurements',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...JuiceList.juices.take(10).map((juiceItem) {
                final controllers = _juiceControllers[juiceItem.name]!;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${juiceItem.name} (${juiceItem.arabicName})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: controllers['brix'],
                                decoration: const InputDecoration(
                                  labelText: 'Brix',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                validator: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    if (double.tryParse(value) == null) {
                                      return 'Invalid';
                                    }
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: controllers['ph'],
                                decoration: const InputDecoration(
                                  labelText: 'pH (Sourness)',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                validator: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    final ph = double.tryParse(value);
                                    if (ph == null) {
                                      return 'Invalid';
                                    }
                                    if (ph < 0 || ph > 14) {
                                      return '0-14';
                                    }
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: controllers['temperature'],
                                decoration: const InputDecoration(
                                  labelText: 'Temperature',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                validator: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    if (double.tryParse(value) == null) {
                                      return 'Invalid';
                                    }
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: controllers['viscosity'],
                                decoration: const InputDecoration(
                                  labelText: 'Viscosity',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                validator: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    if (double.tryParse(value) == null) {
                                      return 'Invalid';
                                    }
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                  child: ElevatedButton(
                  onPressed: reportState.isLoading ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: reportState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEditing ? 'UPDATE REPORT' : 'SUBMIT REPORT',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
