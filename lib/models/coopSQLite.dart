class CoopSQLite {
  final int? coopID; 
  final String todoID;
  final String userID;
  final String role;

  CoopSQLite({
    this.coopID,
    required this.todoID,
    required this.userID,
    required this.role,
  });

  // Phương thức copyWith để tạo bản sao với các giá trị tùy chọn
  CoopSQLite copyWith({
    int? coopID,
    String? todoID,
    String? userID,
    String? role,
  }) {
    return CoopSQLite(
      coopID: coopID ?? this.coopID,
      todoID: todoID ?? this.todoID,
      userID: userID ?? this.userID,
      role: role ?? this.role,
    );
  }

  // Chuyển đổi object thành Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'coopID': coopID,
      'todoID': todoID,
      'userID': userID,
      'role': role,
    };
  }

  // Tạo object từ Map (dữ liệu từ SQLite)
  factory CoopSQLite.fromMap(Map<String, dynamic> map) {
    return CoopSQLite(
      coopID: map['coopID'] as int?,
      todoID: map['todoID'] as String,
      userID: map['userID'] as String,
      role: map['role'] as String,
    );
  }
}