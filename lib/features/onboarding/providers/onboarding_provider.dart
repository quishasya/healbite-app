// [AREA ANGGOTA 1 - Asya] State & Simpan Jawaban Kuesioner ke Firestore
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingState {
  final int currentStep; // 0 sampai 5 (total 6 langkah)
  final String? stomachCondition;
  final String? symptomFrequency;
  final String? diagnosisStatus;
  final String? snackingHabit;
  final List<String> foodTriggers;
  final String? usageGoal;
  final bool isSaving;

  const OnboardingState({
    this.currentStep = 0,
    this.stomachCondition,
    this.symptomFrequency,
    this.diagnosisStatus,
    this.snackingHabit,
    this.foodTriggers = const [],
    this.usageGoal,
    this.isSaving = false,
  });

  bool get canProceed {
    switch (currentStep) {
      case 0:
        return stomachCondition != null;
      case 1:
        return symptomFrequency != null;
      case 2:
        return diagnosisStatus != null;
      case 3:
        return snackingHabit != null;
      case 4:
        return true; // Step 5 pemicu makanan opsional / multi-pilih
      case 5:
        return usageGoal != null;
      default:
        return false;
    }
  }

  OnboardingState copyWith({
    int? currentStep,
    String? stomachCondition,
    String? symptomFrequency,
    String? diagnosisStatus,
    String? snackingHabit,
    List<String>? foodTriggers,
    String? usageGoal,
    bool? isSaving,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      stomachCondition: stomachCondition ?? this.stomachCondition,
      symptomFrequency: symptomFrequency ?? this.symptomFrequency,
      diagnosisStatus: diagnosisStatus ?? this.diagnosisStatus,
      snackingHabit: snackingHabit ?? this.snackingHabit,
      foodTriggers: foodTriggers ?? this.foodTriggers,
      usageGoal: usageGoal ?? this.usageGoal,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingController, OnboardingState>((ref) {
  return OnboardingController();
});

class OnboardingController extends StateNotifier<OnboardingState> {
  OnboardingController() : super(const OnboardingState());

  void selectCondition(String val) => state = state.copyWith(stomachCondition: val);
  void selectFrequency(String val) => state = state.copyWith(symptomFrequency: val);
  void selectDiagnosis(String val) => state = state.copyWith(diagnosisStatus: val);
  void selectSnacking(String val) => state = state.copyWith(snackingHabit: val);
  void selectGoal(String val) => state = state.copyWith(usageGoal: val);

  void toggleTrigger(String trigger) {
    final list = List<String>.from(state.foodTriggers);
    list.contains(trigger) ? list.remove(trigger) : list.add(trigger);
    state = state.copyWith(foodTriggers: list);
  }

  void nextStep() {
    if (state.currentStep < 5) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  Future<bool> submitToFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;

    state = state.copyWith(isSaving: true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'stomachCondition': state.stomachCondition,
        'symptomFrequency': state.symptomFrequency,
        'diagnosisStatus': state.diagnosisStatus,
        'snackingHabit': state.snackingHabit,
        'foodTriggers': state.foodTriggers,
        'usageGoal': state.usageGoal,
        'isOnboardingCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      return false;
    }
  }
}