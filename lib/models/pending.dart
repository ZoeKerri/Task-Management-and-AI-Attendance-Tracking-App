// models/pending_member.dart
class Pending {
  final String key;
  final String verifiedName;
  final String pendingMemberUID;
  final String status;
  final int? invitedAt;

  Pending({
    required this.key,
    required this.verifiedName,
    required this.pendingMemberUID,
    required this.status,
    this.invitedAt,
  });

  // Convert from JSON/Map
  factory Pending.fromMap(String key, Map<dynamic, dynamic> data) {
    return Pending(
      key: key,
      verifiedName: data['verifiedName'] as String? ?? '',
      pendingMemberUID: data['pendingMemberUID'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      invitedAt: data['invitedAt'] as int?,
    );
  }

  // Convert to Map (for potential updates)
  Map<String, dynamic> toMap() {
    return {
      'verifiedName': verifiedName,
      'pendingMemberUID': pendingMemberUID,
      'status': status,
      'invitedAt': invitedAt,
    };
  }
}