import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/models/practitioner_model.dart';

final authRepositoryProvider = Provider<PractitionerAuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PractitionerAuthRepository(apiClient: apiClient);
});

class PractitionerAuthRepository {
  final ApiClient _apiClient;

  PractitionerAuthRepository({required this._apiClient});

  Future<PractitionerModel> updateProfile({
    required String id,
    required String firstname,
    required String lastname,
    required String mobile,
    required String serviceType,
    required String professionalExp,
    required String reference,
  }) async {
    final response = await _apiClient.post(
      'practitioner_update_profile',
      {
        'id': id,
        'firstname': firstname,
        'lastname': lastname,
        'mobile': mobile,
        'service_type': serviceType,
        'professional_exp': professionalExp,
        'reference': reference,
      },
    );

    if (response['error'] == false && response['user'] != null) {
      return PractitionerModel.fromJson(response['user']);
    }
    
    throw Exception(response['message'] ?? 'Failed to update profile');
  }

  Future<PractitionerModel> signIn(String email, String password) async {
    final response = await _apiClient.post(
      'practitioner_signin',
      {
        'email': email,
        'password': password,
      },
    );

    if (response['error'] == true || response['error'] == 'true' || response['user'] == null) {
      throw Exception(response['message'] ?? 'Sign in failed');
    }
    
    // The PHP API returns the practitioner in the 'user' field, despite the endpoint name
    return PractitionerModel.fromJson(response['user']);
  }

  Future<PractitionerModel> signUp({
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
    final response = await _apiClient.post(
      'practitioner_signup',
      {
        'firstname': firstname,
        'lastname': lastname,
        'email': email,
        'ccode': ccode,
        'mobile': mobile,
        'gender': gender,
        'service_type': serviceType,
        'professional_exp': professionalExp,
        'reference': reference,
        'udp': '',
        'auth': '',
        'password': password,
      },
    );

    if (response['error'] == true || response['error'] == 'true' || response['user'] == null) {
      throw Exception(response['message'] ?? 'Sign up failed');
    }

    return PractitionerModel.fromJson(response['user']);
  }

  Future<bool> forgotPassword(String email) async {
    final response = await _apiClient.post(
      'forget_password_request_practitioner',
      {'email': email},
    );
    if (response['error'] == true || response['error'] == 'true') {
      throw Exception(response['message'] ?? 'Failed to send OTP');
    }
    return true;
  }

  Future<bool> verifyOtp(String email, String otp) async {
    final response = await _apiClient.post(
      'otp_verification_practitioner',
      {
        'email': email,
        'otp': otp,
      },
    );
    if (response['error'] == true || response['error'] == 'true') {
      throw Exception(response['message'] ?? 'Invalid OTP');
    }
    return true;
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    final response = await _apiClient.post(
      'change_password_practitioner',
      {
        'email': email,
        'password': newPassword,
      },
    );
    if (response['error'] == true || response['error'] == 'true') {
      throw Exception(response['message'] ?? 'Failed to reset password');
    }
    return true;
  }
}
