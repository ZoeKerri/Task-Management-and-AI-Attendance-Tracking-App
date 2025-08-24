class Reminder{
  String reminderID;
  String todoID;
  String reminderDate;

  Reminder({
    required this.reminderID,
    required this.todoID,
    required this.reminderDate,
  });

  Reminder copyWith({
    String? reminderID,
    String? todoID,
    String? reminderDate,
  }) {
    return Reminder(
      reminderID: reminderID ?? this.reminderID,
      todoID: todoID ?? this.todoID,
      reminderDate: reminderDate ?? this.reminderDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reminderID': reminderID,
      'todoID': todoID,
      'reminderDate': reminderDate,
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      reminderID: map['reminderID'],
      todoID: map['todoID'],
      reminderDate: map['reminderDate'],
    );
  }
}