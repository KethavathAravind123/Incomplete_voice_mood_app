import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:8000';
  final storage = const FlutterSecureStorage();

  // ==========================================================
  // REGISTER
  // ==========================================================
  Future<void> registerUser({
    required String firstName,
    required String email,
    required String password,
    required String confirmPassword,
    required String gender,
    String? phoneNumber,
    int? age,
    String? bio,
  }) async {
    final Uri url = Uri.parse('$baseUrl/api/register/');
    
    final Map<String, dynamic> body = {
      'first_name': firstName,
      'last_name': '',
      'email': email,
      'password': password,
      'confirm_password': confirmPassword,
      'gender': gender,
      'phone_number': phoneNumber ?? '',
      'age': age,
      'bio': bio ?? '',
    };

    debugPrint('REGISTER REQUEST\nURL: $url\nBODY: $body');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      debugPrint('REGISTER STATUS: ${response.statusCode}');

      if (response.statusCode == 201) {
        debugPrint('Registration successful!');
        
        final dynamic decoded = jsonDecode(response.body);
        final accessToken = decoded['access'];
        await storage.write(key: 'access_token', value: accessToken);
        
        return;
      }

      final contentType = response.headers['content-type'] ?? '';
      if (contentType.contains('application/json')) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          throw Exception(_extractErrorMessage(decoded));
        }
      }

      throw Exception('Django server returned ${response.statusCode}.');
    } on http.ClientException catch (_) {
      throw Exception('Could not connect to Django. Make sure the server is running.');
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================================
  // LOGIN
  // ==========================================================
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) throw Exception('Email is required.');
    if (password.trim().isEmpty) throw Exception('Password is required.');

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(trimmedEmail)) {
      throw Exception('Please enter a valid email address.');
    }

    final Uri url = Uri.parse('$baseUrl/api/login/');
    final Map<String, dynamic> body = {
      'email': trimmedEmail,
      'password': password,
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      debugPrint('LOGIN STATUS: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          final accessToken = decoded['access'];
          await storage.write(key: 'access_token', value: accessToken);
          return decoded;
        }
        throw Exception('Invalid response received from server.');
      }

      final contentType = response.headers['content-type'] ?? '';
      if (contentType.contains('application/json')) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          throw Exception(_extractErrorMessage(decoded));
        }
      }

      throw Exception('Login failed. Server returned ${response.statusCode}.');
    } on http.ClientException catch (_) {
      throw Exception('Could not connect to Django. Make sure the server is running.');
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================================
  // FETCH PROFILE (GET)
  // ==========================================================
  Future<Map<String, dynamic>?> fetchUserProfile() async {
    final token = await storage.read(key: 'access_token');

    if (token == null) {
      debugPrint('No token found. User needs to log in.');
      return null;
    }

    final url = Uri.parse('$baseUrl/api/profile/');

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', 
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      debugPrint('Failed to load profile: ${response.statusCode}');
      return null;
    }
  }

  // ==========================================================
  // UPDATE PROFILE (PATCH)
  // ==========================================================
  Future<bool> updateUserProfile(Map<String, dynamic> updatedFields) async {
    final token = await storage.read(key: 'access_token');
    if (token == null) return false;

    final url = Uri.parse('$baseUrl/api/profile/');

    try {
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(updatedFields),
      );

      if (response.statusCode == 200) {
        debugPrint('Profile updated successfully');
        return true;
      }
      debugPrint('Failed to update profile: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('UPDATE ERROR: $e');
      return false;
    }
  }

  // ==========================================================
  // DELETE ACCOUNT (DELETE)
  // ==========================================================
  Future<bool> deleteAccount() async {
    final token = await storage.read(key: 'access_token');
    if (token == null) return false;

    final url = Uri.parse('$baseUrl/api/profile/');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 204) {
        debugPrint('Account deleted successfully');
        await logout(); 
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('DELETE ERROR: $e');
      return false;
    }
  }

  // ==========================================================
  // LOGOUT
  // ==========================================================
  Future<void> logout() async {
    await storage.delete(key: 'access_token');
    debugPrint('User logged out, token deleted.');
  }

  // ==========================================================
  // HELPER: EXTRACT ERRORS
  // ==========================================================
  String _extractErrorMessage(Map<String, dynamic> data) {
    if (data['error'] != null) return data['error'].toString();
    final List<String> errors = [];
    data.forEach((key, value) {
      if (value is List) {
        for (final error in value) {
          errors.add('$key: ${error.toString()}');
        }
      } else if (value is String) {
        errors.add('$key: $value');
      } else {
        errors.add('$key: ${value.toString()}');
      }
    });
    return errors.isNotEmpty ? errors.join('\n') : 'Something went wrong.';
  }
}