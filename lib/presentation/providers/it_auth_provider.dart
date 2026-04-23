import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SecurityQuestion {
  final String question;
  final String answer;

  SecurityQuestion(this.question, this.answer);
}

final List<SecurityQuestion> allITQuestions = [
  SecurityQuestion("What's my nickname?", "Sev7en"),
  SecurityQuestion("how old is my father", "45"),
  SecurityQuestion("how old is my mother", "44"),
  SecurityQuestion("how old is my sister", "21"),
  SecurityQuestion("how old is my brother", "19"),
  SecurityQuestion("do I have a cat", "yes"),
  SecurityQuestion("do I have a dog", "no"),
  SecurityQuestion("what's my favourite band", "Skillet"),
  SecurityQuestion("what's my favorite food", "fried chicken"),
  SecurityQuestion("what's my favorite season", "winter"),
];

class ITAuthNotifier extends StateNotifier<ITAuthState> {
  ITAuthNotifier() : super(ITAuthState());

  void generateRandomQuestions() {
    final random = Random();
    final List<SecurityQuestion> selected = [];
    final List<int> indices = List.generate(allITQuestions.length, (i) => i);
    indices.shuffle(random);
    
    for (int i = 0; i < 3; i++) {
      selected.add(allITQuestions[indices[i]]);
    }
    
    state = state.copyWith(selectedQuestions: selected, status: ITAuthStatus.answering);
  }

  bool validateAnswers(List<String> userAnswers) {
    if (state.selectedQuestions.length != 3 || userAnswers.length != 3) return false;
    
    for (int i = 0; i < 3; i++) {
      if (userAnswers[i].trim().toLowerCase() != 
          state.selectedQuestions[i].answer.trim().toLowerCase()) {
        return false;
      }
    }
    
    state = state.copyWith(status: ITAuthStatus.authorized);
    return true;
  }

  void resetFlow() {
    state = ITAuthState();
  }
}

enum ITAuthStatus { initial, answering, authorized, completed }

class ITAuthState {
  final List<SecurityQuestion> selectedQuestions;
  final ITAuthStatus status;

  ITAuthState({
    this.selectedQuestions = const [],
    this.status = ITAuthStatus.initial,
  });

  ITAuthState copyWith({
    List<SecurityQuestion>? selectedQuestions,
    ITAuthStatus? status,
  }) {
    return ITAuthState(
      selectedQuestions: selectedQuestions ?? this.selectedQuestions,
      status: status ?? this.status,
    );
  }
}

final itAuthProvider = StateNotifierProvider<ITAuthNotifier, ITAuthState>((ref) {
  return ITAuthNotifier();
});
