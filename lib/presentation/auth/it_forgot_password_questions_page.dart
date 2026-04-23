import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/it_auth_provider.dart';

class ITForgotPasswordQuestionsPage extends ConsumerStatefulWidget {
  const ITForgotPasswordQuestionsPage({super.key});

  @override
  ConsumerState<ITForgotPasswordQuestionsPage> createState() => _ITForgotPasswordQuestionsPageState();
}

class _ITForgotPasswordQuestionsPageState extends ConsumerState<ITForgotPasswordQuestionsPage> {
  final List<TextEditingController> _controllers = List.generate(3, (_) => TextEditingController());
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(itAuthProvider.notifier).generateRandomQuestions();
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final answers = _controllers.map((c) => c.text).toList();
      final success = ref.read(itAuthProvider.notifier).validateAnswers(answers);
      
      if (success) {
        context.push(AppConstants.itResetPasswordRoute);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Incorrect answers. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final itState = ref.watch(itAuthProvider);

    if (itState.selectedQuestions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Identity')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Please answer the following security questions to reset your password:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 24),
              for (int i = 0; i < itState.selectedQuestions.length; i++) ...[
                Text(
                  'Question ${i + 1}: ${itState.selectedQuestions[i].question}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _controllers[i],
                  decoration: const InputDecoration(
                    hintText: 'Your answer',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Answer is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
              ],
              ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('VERIFY', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
