class Users {
  final String id;
  final String name;
  final String email;
  final String? password;
  String? imageUrl;
  bool isVerified;
  String? verifiedName; 

  Users({
    required this.id,
    required this.name,
    required this.email,
    this.password,
    this.imageUrl,
    this.isVerified = false,
    this.verifiedName,
  });

  Users copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? imageUrl,
    bool? isVerified,
    String? verifiedName,
  }) {
    return Users(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerified: isVerified ?? this.isVerified,
      verifiedName: verifiedName ?? this.verifiedName,
    );
  }

  //dùng cho cả sqlite và firebase
  Map<String, dynamic> toMap() {
    return {
      'userID': id,
      'username': name,
      'email': email,
      'password': password,
      'imageUrl': imageUrl,
      'isVerified': isVerified ? 1 : 0, 
      'verifiedName': verifiedName,
    };
  }

  factory Users.fromMap(Map<String, dynamic> map) {
    return Users(
      id: map['userID'] ?? '',
      name: map['username'] ?? '',
      email: map['email'] ?? '',
      password: map['password'],
      imageUrl: map['imageUrl'],
      isVerified: (map['isVerified'] == 1),
      verifiedName: map['verifiedName'],
    );
  }
}
