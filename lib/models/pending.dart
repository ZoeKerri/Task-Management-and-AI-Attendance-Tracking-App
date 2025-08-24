// models/pending_member.dart
class Pending {
  final String key;
  final String verifiedName;
  final String invitedBy;
  final String status;
  final int? invitedAt;

  Pending({
    required this.key,
    required this.verifiedName,
    required this.invitedBy,
    required this.status,
    this.invitedAt,
  });

  // Convert from JSON/Map
  factory Pending.fromMap(String key, Map<dynamic, dynamic> data) {
    return Pending(
      key: key,
      verifiedName: data['verifiedName'] as String? ?? '',
      invitedBy: data['invitedBy'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      invitedAt: data['invitedAt'] as int?,
    );
  }

  // Convert to Map (for potential updates)
  Map<String, dynamic> toMap() {
    return {
      'verifiedName': verifiedName,
      'invitedBy': invitedBy,
      'status': status,
      'invitedAt': invitedAt,
    };
  }
}