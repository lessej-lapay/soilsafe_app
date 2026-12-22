import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/app_user.dart';
import '../domain/auth_failure.dart';

class UserRepository {
  UserRepository({SupabaseClient? client}) : _supabaseClient = client;

  final SupabaseClient? _supabaseClient;

  bool get isReady {
    if (_supabaseClient != null) return true;

    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  SupabaseClient get _client {
    if (!isReady) {
      throw const AuthFailure('Supabase is not initialized. Please try again.');
    }

    return _supabaseClient ?? Supabase.instance.client;
  }

  /// Watches one user's Supabase profile.
  Stream<AppUser?> watchUser(String uid) {
    return _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', uid)
        .map((rows) {
          if (rows.isEmpty) return null;

          return AppUser.fromMap(uid, rows.first);
        });
  }

  /// Retrieves one user's profile.
  Future<AppUser?> getUser(String uid) async {
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();

      if (data == null) return null;

      return AppUser.fromMap(uid, data);
    } on PostgrestException catch (error) {
      throw AuthFailure(error.message);
    }
  }

  /// Profile creation is handled by the handle_new_user()
  /// database trigger after Supabase Auth registration.
  ///
  /// This method is retained for compatibility. It does not
  /// insert or overwrite profile data from the client.
  @Deprecated('Supabase creates farmer profiles automatically.')
  Future<void> createFarmerProfile(AppUser user) async {
    final existingProfile = await getUser(user.uid);

    if (existingProfile == null) {
      throw const AuthFailure(
        'The farmer profile has not been created yet. '
        'Please try again shortly.',
      );
    }
  }

  /// Updates only the authenticated user's editable profile fields.
  Future<void> updateOwnProfile({
    required String uid,
    required Map<String, dynamic> fields,
  }) async {
    try {
      final currentUid = _client.auth.currentUser?.id;

      if (currentUid == null || currentUid != uid) {
        throw const AuthFailure(
          'You are not authorized to update this profile.',
        );
      }

      const allowedFields = {
        'full_name',
        'contact_number',
        'farm_name',
        'farm_location',
        'municipality',
        'province',
      };

      final safeFields = <String, dynamic>{};

      for (final entry in fields.entries) {
        if (allowedFields.contains(entry.key)) {
          safeFields[entry.key] = entry.value;
        }
      }

      if (safeFields.isEmpty) return;

      safeFields['updated_at'] = DateTime.now().toUtc().toIso8601String();

      await _client.from('profiles').update(safeFields).eq('id', uid);
    } on AuthFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw AuthFailure(error.message);
    }
  }

  /// Watches profiles, optionally filtered by role or status.
  Stream<List<AppUser>> watchUsers({UserRole? role, AccountStatus? status}) {
    return _client.from('profiles').stream(primaryKey: ['id']).map((rows) {
      var users = rows
          .map((row) => AppUser.fromMap(row['id']?.toString() ?? '', row))
          .where((user) => user.uid.isNotEmpty)
          .toList();

      if (role != null) {
        users = users.where((user) => user.role == role).toList();
      }

      if (status != null) {
        users = users.where((user) => user.status == status).toList();
      }

      users.sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;

        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;

        return bDate.compareTo(aDate);
      });

      return users;
    });
  }

  /// Uses the secure Supabase RPC for farmer account moderation.
  ///
  /// Only block and unblock are supported because new farmer
  /// accounts are activated through email verification.
  Future<void> reviewFarmerAccount({
    required String uid,
    required AccountModerationAction action,
    String? reason,
  }) async {
    if (action != AccountModerationAction.block &&
        action != AccountModerationAction.unblock) {
      throw const AuthFailure(
        'Approval and rejection are not supported in the '
        'email-verification registration workflow.',
      );
    }

    try {
      await _client.rpc(
        'moderate_farmer_account',
        params: {'p_farmer_uid': uid, 'p_action': action.storageValue},
      );
    } on PostgrestException catch (error) {
      throw AuthFailure(error.message);
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    }
  }
}
