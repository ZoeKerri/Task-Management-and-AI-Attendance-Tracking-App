class Status {
  int? statusID;
  final String statusName;

  Status({this.statusID, required this.statusName});

  Status copyWith({
    int? statusID,
    String? statusName,
  }) {
    return Status(
      statusID: statusID ?? this.statusID,
      statusName: statusName ?? this.statusName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'statusID': statusID,
      'statusName': statusName,
    };
  }

  factory Status.fromMap(Map<String, dynamic> map) {
    return Status(
      statusID: map['statusID'],
      statusName: map['statusName'],
    );
  }
}