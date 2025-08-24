class Category {
  int? categoryID;
  final String categoryName;

  Category({this.categoryID, required this.categoryName});

  Category copyWith({
    int? categoryID,
    String? categoryName,
  }) {
    return Category(
      categoryID: categoryID ?? this.categoryID,
      categoryName: categoryName ?? this.categoryName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryID': categoryID,
      'categoryName': categoryName,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      categoryID: map['categoryID'],
      categoryName: map['categoryName'],
    );
  }
}