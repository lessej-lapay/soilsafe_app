//import 'package:cloud_firestore/cloud_firestore.dart';


enum UserRole { farmer, admin }

enum AccountStatus { pending, active, rejected, blocked }

enum AccountModerationAction { approve, reject, block, unblock }

extension AccountModerationActionStorage on AccountModerationAction {
  String get storageValue => switch (this) {
        AccountModerationAction.approve => 'approve',
        AccountModerationAction.reject => 'reject',
        AccountModerationAction.block => 'block',
        AccountModerationAction.unblock => 'unblock',
      };
}

enum AccessDestination {
  unauthenticated,
  loading,
  farmerDashboard,
  adminDashboard,
  pendingApproval,
  rejected,
  blocked,
  accessDenied,
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.contactNumber,
    required this.farmName,
    required this.farmLocation,
    required this.municipality,
    required this.province,
    required this.role,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.approvedBy,
    this.approvedByName,
    this.approvedAt,
    this.rejectedBy,
    this.rejectedByName,
    this.rejectedAt,
    this.rejectionReason,
    this.blockedBy,
    this.blockedByName,
    this.blockedAt,
    this.unblockedBy,
    this.unblockedByName,
    this.unblockedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String contactNumber;
  final String farmName;
  final String farmLocation;
  final String municipality;
  final String province;
  final UserRole role;
  final AccountStatus status;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final String? approvedBy;
  final String? approvedByName;
  final DateTime? approvedAt;

  final String? rejectedBy;
  final String? rejectedByName;
  final DateTime? rejectedAt;
  final String? rejectionReason;

  final String? blockedBy;
  final String? blockedByName;
  final DateTime? blockedAt;

  final String? unblockedBy;
  final String? unblockedByName;
  final DateTime? unblockedAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isFarmer => role == UserRole.farmer;
  bool get isActive => status == AccountStatus.active;

  String get displayName {
    if (fullName.trim().isNotEmpty) return fullName.trim();

    final local = email.split('@').first;

    if (local.isEmpty) {
      return isAdmin ? 'Admin' : 'Farmer';
    }

    return '${local[0].toUpperCase()}${local.substring(1)}';
  }

  /// Reads both Supabase snake_case and legacy Firebase camelCase keys.
  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: _stringValue(data['id'] ?? data['uid']).isNotEmpty
          ? _stringValue(data['id'] ?? data['uid'])
          : uid,
      fullName: _stringValue(
        data['full_name'] ?? data['fullName'],
      ),
      email: _stringValue(data['email']),
      contactNumber: _stringValue(
        data['contact_number'] ?? data['contactNumber'],
      ),
      farmName: _stringValue(
        data['farm_name'] ?? data['farmName'],
      ),
      farmLocation: _stringValue(
        data['farm_location'] ?? data['farmLocation'],
      ),
      municipality: _stringValue(data['municipality']),
      province: _stringValue(data['province']),
      role: userRoleFromString(_stringValue(data['role'])),
      status: accountStatusFromString(_stringValue(data['status'])),

      createdAt: _toDate(
        data['created_at'] ?? data['createdAt'],
      ),
      updatedAt: _toDate(
        data['updated_at'] ?? data['updatedAt'],
      ),

      approvedBy: _optionalString(
        data['approved_by'] ?? data['approvedBy'],
      ),
      approvedByName: _optionalString(
        data['approved_by_name'] ?? data['approvedByName'],
      ),
      approvedAt: _toDate(
        data['approved_at'] ?? data['approvedAt'],
      ),

      rejectedBy: _optionalString(
        data['rejected_by'] ?? data['rejectedBy'],
      ),
      rejectedByName: _optionalString(
        data['rejected_by_name'] ?? data['rejectedByName'],
      ),
      rejectedAt: _toDate(
        data['rejected_at'] ?? data['rejectedAt'],
      ),
      rejectionReason: _optionalString(
        data['rejection_reason'] ?? data['rejectionReason'],
      ),

      blockedBy: _optionalString(
        data['blocked_by'] ?? data['blockedBy'],
      ),
      blockedByName: _optionalString(
        data['blocked_by_name'] ?? data['blockedByName'],
      ),
      blockedAt: _toDate(
        data['blocked_at'] ?? data['blockedAt'],
      ),

      unblockedBy: _optionalString(
        data['unblocked_by'] ?? data['unblockedBy'],
      ),
      unblockedByName: _optionalString(
        data['unblocked_by_name'] ?? data['unblockedByName'],
      ),
      unblockedAt: _toDate(
        data['unblocked_at'] ?? data['unblockedAt'],
      ),
    );
  }

  /// Supabase profile fields.
  ///
  /// The database trigger creates the profile during registration.
  /// Do not use this map to assign role or status from the client.
  Map<String, dynamic> toSupabaseProfileMap() {
    return {
      'full_name': fullName,
      'email': email,
      'contact_number': contactNumber,
      'farm_name': farmName,
      'farm_location': farmLocation,
      'municipality': municipality,
      'province': province,
    };
  }

  /// Fields that an authenticated farmer is allowed to update.
  /// Role, status, email, and audit fields are intentionally excluded.
  Map<String, dynamic> toSupabaseProfileUpdateMap() {
    return {
      'full_name': fullName,
      'contact_number': contactNumber,
      'farm_name': farmName,
      'farm_location': farmLocation,
      'municipality': municipality,
      'province': province,
    };
  }
    // TEMPORARY: Legacy Firebase compatibility.
  // Remove these after user_repository.dart and auth_controller.dart
  // have been fully migrated to Supabase.

  @Deprecated('Use toSupabaseProfileMap() for Supabase.')
  Map<String, dynamic> toCreateMap() {
    final now = DateTime.now();

    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'contactNumber': contactNumber,
      'farmName': farmName,
      'farmLocation': farmLocation,
      'municipality': municipality,
      'province': province,
      'role': role.storageValue,
      'status': status.storageValue,
      'createdAt': now,
      'updatedAt': now,
    };
  }

  @Deprecated('Use toSupabaseProfileUpdateMap() for Supabase.')
  Map<String, dynamic> toProfileUpdateMap() {
    return {
      'fullName': fullName,
      'contactNumber': contactNumber,
      'farmName': farmName,
      'farmLocation': farmLocation,
      'municipality': municipality,
      'province': province,
      'updatedAt': DateTime.now(),
    };
  }
  
  AppUser copyWith({
    String? fullName,
    String? contactNumber,
    String? farmName,
    String? farmLocation,
    String? municipality,
    String? province,
    AccountStatus? status,
    String? rejectionReason,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      contactNumber: contactNumber ?? this.contactNumber,
      farmName: farmName ?? this.farmName,
      farmLocation: farmLocation ?? this.farmLocation,
      municipality: municipality ?? this.municipality,
      province: province ?? this.province,
      role: role,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      approvedBy: approvedBy,
      approvedByName: approvedByName,
      approvedAt: approvedAt,
      rejectedBy: rejectedBy,
      rejectedByName: rejectedByName,
      rejectedAt: rejectedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      blockedBy: blockedBy,
      blockedByName: blockedByName,
      blockedAt: blockedAt,
      unblockedBy: unblockedBy,
      unblockedByName: unblockedByName,
      unblockedAt: unblockedAt,
    );
  }
}

extension UserRoleStorage on UserRole {
  String get storageValue => switch (this) {
        UserRole.farmer => 'farmer',
        UserRole.admin => 'admin',
      };

  String get label => switch (this) {
        UserRole.farmer => 'Farmer',
        UserRole.admin => 'Admin',
      };
}

extension AccountStatusStorage on AccountStatus {
  String get storageValue => switch (this) {
        AccountStatus.pending => 'pending',
        AccountStatus.active => 'active',
        AccountStatus.rejected => 'rejected',
        AccountStatus.blocked => 'blocked',
      };

  String get label => switch (this) {
        AccountStatus.pending => 'Pending verification',
        AccountStatus.active => 'Active',
        AccountStatus.rejected => 'Rejected',
        AccountStatus.blocked => 'Blocked',
      };
}

/// Maps stored roles onto the current model.
/// Existing documents using `regular` are treated as farmers.
UserRole userRoleFromString(String? value) {
  switch (value?.trim().toLowerCase()) {
    case 'admin':
      return UserRole.admin;
    case 'farmer':
    case 'regular':
    default:
      return UserRole.farmer;
  }
}

AccountStatus accountStatusFromString(String? value) {
  switch (value?.trim().toLowerCase()) {
    case 'active':
      return AccountStatus.active;
    case 'rejected':
      return AccountStatus.rejected;
    case 'blocked':
      return AccountStatus.blocked;
    case 'pending':
    default:
      return AccountStatus.pending;
  }
}

AccessDestination resolveAccess({
  required bool authReady,
  required bool profileReady,
  required bool signedIn,
  AppUser? profile,
}) {
  if (!authReady) return AccessDestination.loading;
  if (!signedIn) return AccessDestination.unauthenticated;
  if (!profileReady) return AccessDestination.loading;
  if (profile == null) return AccessDestination.accessDenied;

  if (profile.role == UserRole.admin) {
    return profile.status == AccountStatus.active
        ? AccessDestination.adminDashboard
        : AccessDestination.accessDenied;
  }

  switch (profile.status) {
    case AccountStatus.pending:
      return AccessDestination.pendingApproval;
    case AccountStatus.active:
      return AccessDestination.farmerDashboard;
    case AccountStatus.rejected:
      return AccessDestination.rejected;
    case AccountStatus.blocked:
      return AccessDestination.blocked;
  }
}

String _stringValue(Object? value) {
  if (value is! String) return '';
  return value.trim();
}

String? _optionalString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Handles Supabase ISO timestamps and legacy timestamp-like objects
/// without importing a Firebase or Supabase package into this model.
DateTime? _toDate(Object? value) {
  if (value is DateTime) return value;

  if (value is String) {
    return DateTime.tryParse(value);
  }

  // Supports legacy Firestore Timestamp objects during migration.
  try {
    final dynamic timestamp = value;
    final result = timestamp?.toDate();

    if (result is DateTime) return result;
  } catch (_) {
    // Unsupported timestamp format.
  }

  return null;
}
