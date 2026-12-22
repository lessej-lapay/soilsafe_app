import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_failure.dart';
import '../domain/farmer_registration.dart';

class SupabaseAuthService {
  SupabaseAuthService({SupabaseClient? client})
      : _supabaseClient = client;

  final SupabaseClient? _supabaseClient;

  SupabaseClient get _client =>
      _supabaseClient ?? Supabase.instance.client;

  bool get isReady {
  if (_supabaseClient != null) return true;

  try {
    Supabase.instance.client;
    return true;
  } catch (_) {
    return false;
  }
}

  Stream<User?> authStateChanges() {
    if (!isReady) return Stream<User?>.value(null);

    return _client.auth.onAuthStateChange.map(
      (state) => state.session?.user,
    );
  }

  User? get currentUser =>
      isReady ? _client.auth.currentUser : null;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'Something went wrong. Please try again.',
      );
    }
  }

  Future<void> registerFarmer(
    FarmerRegistration registration,
  ) async {
    try {
      final response = await _client.auth.signUp(
      email: registration.email.trim(),
      password: registration.password,
      emailRedirectTo: kIsWeb ? Uri.base.origin : null,
      data: {
          'full_name': registration.fullName.trim(),
          'contact_number': registration.contactNumber.trim(),
          'farm_name': registration.farmName.trim(),
          'farm_location': registration.farmLocation.trim(),
          'municipality': registration.municipality.trim(),
          'province': registration.province.trim(),
        },
      );

      if (response.user == null) {
        throw const AuthFailure(
          'Account registration failed. Please try again.',
        );
      }
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'Account registration failed. Please try again.',
      );
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim(),
      );
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'Something went wrong. Please try again.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure(
        'Unable to sign out. Please try again.',
      );
    }
  }
}
