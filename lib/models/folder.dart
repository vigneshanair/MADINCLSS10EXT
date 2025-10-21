class FolderEntity {
  final int? id;
  final String name;
  final String? previewImage;
  final DateTime createdAt;

  FolderEntity(
      {this.id,
      required this.name,
      this.previewImage,
      required this.createdAt});

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'previewImage': previewImage,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FolderEntity.fromMap(Map<String, dynamic> map) => FolderEntity(
        id: map['id'] as int?,
        name: map['name'] as String,
        previewImage: map['previewImage'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
