class RealtimeCheckin {
  String member;
  bool isChecked;

  RealtimeCheckin({required this.member, this.isChecked = false});

  RealtimeCheckin copyWith({
    String? member,
    bool? isChecked,
  }) {
    return RealtimeCheckin(
      member: member ?? this.member,
      isChecked: isChecked ?? this.isChecked,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'member': member,
      'isChecked': isChecked,
    };
  }

  factory RealtimeCheckin.fromMap(Map<String, dynamic> map) {
    return RealtimeCheckin(
      member: map['member'],
      isChecked: map['isChecked'],
    );
  }
}