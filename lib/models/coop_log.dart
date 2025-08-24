class CoopLog {
  final String userID;
  final String action; 
  final String? message; 
  final DateTime timestamp;

  CoopLog({
    required this.userID,
    required this.action,
    this.message,
    required this.timestamp,
  });

  factory CoopLog.fromMap(Map<String, dynamic> map) {
    return CoopLog(
      userID: map['userID'] ?? '',
      action: map['action'] ?? '',
      message: map['message'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userID': userID,
      'action': action,
      'message': message,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}
