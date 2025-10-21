class CardEntity {
  final int? id;
  final String name;
  final String suit;
  final String? imageUrl; // asset path
  final String? imageBytes; // optional base64
  final int? folderId;
  final DateTime createdAt;

  CardEntity({
    this.id,
    required this.name,
    required this.suit,
    this.imageUrl,
    this.imageBytes,
    this.folderId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'suit': suit,
        'imageUrl': imageUrl,
        'imageBytes': imageBytes,
        'folderId': folderId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CardEntity.fromMap(Map<String, dynamic> map) => CardEntity(
        id: map['id'] as int?,
        name: map['name'] as String,
        suit: map['suit'] as String,
        imageUrl: map['imageUrl'] as String?,
        imageBytes: map['imageBytes'] as String?,
        folderId: map['folderId'] as int?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
