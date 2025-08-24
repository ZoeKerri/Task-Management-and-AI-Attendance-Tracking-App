class ToDo{
  final String todoID;
  String todoName;
  DateTime? startDate;
  DateTime? doneDate;
  String? description;
  int categoryID;
  int statusID;
  //isGroup dùng cho việc đổi màu todo khi sync (sync đc tính là coop nhưng 1 người)
  bool isGroup ;
  String? userID;

  ToDo({
    required this.todoID,
    required this.todoName,
    this.startDate,
    this.doneDate,
    this.description,
    required this.categoryID,
    required this.statusID,
    this.isGroup = false,
    this.userID = 'Guest'
  });

  ToDo copyWith({
    String? todoID,
    String? todoName,
    DateTime? startDate,
    DateTime? doneDate,
    String? description,
    int? categoryID,
    int? statusID,
    String? userID,
  }) {
    return ToDo(
      todoID: todoID ?? this.todoID,
      todoName: todoName ?? this.todoName,
      startDate: startDate ?? this.startDate,
      doneDate: doneDate ?? this.doneDate,
      description: description ?? this.description,
      categoryID: categoryID ?? this.categoryID,
      statusID: statusID ?? this.statusID,
      userID: userID ?? this.userID,
    );
  }
  //dùng chung cả sqlite và firebase
  Map<String, dynamic> toMap() {
    return {
      'todoID': todoID,
      'todoName': todoName,
      'startDate': startDate?.toIso8601String(),
      'doneDate': doneDate?.toIso8601String(),
      'description': description,
      'categoryID': categoryID,
      'statusID': statusID,
      'isGroup': isGroup ? 1 : 0,
      'userID': userID,
    };
  }
  

  factory ToDo.fromMap(Map<String, dynamic> map) {
    return ToDo(
      todoID: map['todoID'],
      todoName: map['todoName'],
      startDate: map['startDate'] != null ? DateTime.parse(map['startDate']) : null,
      doneDate: map['doneDate'] != null ? DateTime.parse(map['doneDate']) : null,
      description: map['description'],
      categoryID: map['categoryID'],
      statusID: map['statusID'],
      isGroup: map['isGroup'] == 1 ?? false,
      userID: map['userID'],
    );
  }
}