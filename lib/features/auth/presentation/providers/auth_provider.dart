import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/auth_repository.dart';
import '../../domain/models/practitioner_model.dart';

const _practitionerKey = 'current_practitioner';

class AuthState {
  final PractitionerModel? practitioner;
  final bool isLoading;
  final String? error;

  AuthState({
    this.practitioner,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => practitioner != null;

  AuthState copyWith({
    PractitionerModel? practitioner,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      practitioner: practitioner ?? this.practitioner,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _loadStoredPractitioner();
    return AuthState();
  }

  Future<void> _loadStoredPractitioner() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final practitionerStr = prefs.getString(_practitionerKey);
      
      if (practitionerStr != null) {
        final practitionerMap = json.decode(practitionerStr);
        final practitioner = PractitionerModel.fromJson(practitionerMap);
        state = state.copyWith(practitioner: practitioner, isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      final practitioner = await authRepository.signIn(email, password);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_practitionerKey, json.encode(practitioner.toJson()));
      
      state = state.copyWith(practitioner: practitioner, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  Future<bool> signUp({
    required String firstname,
    required String lastname,
    required String email,
    required String ccode,
    required String mobile,
    required String gender,
    required String password,
    required String serviceType,
    required String professionalExp,
    required String reference,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      final practitioner = await authRepository.signUp(
        firstname: firstname,
        lastname: lastname,
        email: email,
        ccode: ccode,
        mobile: mobile,
        gender: gender,
        password: password,
        serviceType: serviceType,
        professionalExp: professionalExp,
        reference: reference,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_practitionerKey, json.encode(practitioner.toJson()));
      
      state = state.copyWith(practitioner: practitioner, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      await authRepository.forgotPassword(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      await authRepository.verifyOtp(email, otp);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      await authRepository.resetPassword(email, newPassword);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: e.toString().replaceAll('Exception: ', ''),
        isLoading: false,
      );
      return false;
    }
  }

  Future<bool> updateProfile({
    required String id,
    required String firstname,
    required String lastname,
    required String mobile,
    required String serviceType,
    required String professionalExp,
    required String reference,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      final updatedPractitioner = await authRepository.updateProfile(
        id: id,
        firstname: firstname,
        lastname: lastname,
        mobile: mobile,
        serviceType: serviceType,
        professionalExp: professionalExp,
        reference: reference,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('practitioner_data', jsonEncode(updatedPractitioner.toJson()));

      state = state.copyWith(
        isLoading: false,
        practitioner: updatedPractitioner,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_practitionerKey);
    state = AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
