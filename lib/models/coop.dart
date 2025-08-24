// models/coop.dart
import '../models/coop_log.dart';
import '../models/pending.dart';

class Coop {
  final String coopID;
  final String todoID;
  final Map<String, String> members; 
  final List<CoopLog> logs;
  final Map<String, Pending> pendingMembers; // Renamed from Pendings for consistency

  Coop({
    required this.coopID,
    required this.todoID,
    required this.members,
    this.logs = const [],
    this.pendingMembers = const {}, 
  });

  factory Coop.fromMap(Map<String, dynamic> map) {
    Map<String, Pending> parsedPendingMembers = {};
    if (map['pending'] != null && map['pending'] is Map) { // Changed from 'pending' to 'pending'
      (map['pending'] as Map<dynamic, dynamic>).forEach((key, value) {
        if (value is Map) {
          parsedPendingMembers[key.toString()] = Pending.fromMap(key.toString(), value);
        }
      });
    }

    return Coop(
      coopID: map['coopID'] ?? '',
      todoID: map['todoID'] ?? '',
      members: Map<String, String>.from(map['members'] ?? {}),
      logs: (map['logs'] as List<dynamic>? ?? [])
          .map((e) => CoopLog.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      pendingMembers: parsedPendingMembers,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'coopID': coopID,
      'todoID': todoID,
      'members': members,
      'logs': logs.map((e) => e.toMap()).toList(),
      'pending': pendingMembers.map((key, value) => MapEntry(key, value.toMap())), // Changed from 'pending' to 'pendingMembers'
    };
  }
}