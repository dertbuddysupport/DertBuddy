class DertPost {
  final String id;
  final int? userId;
  final String author;
  final String handle;
  final String category;
  final String timeAgo;
  String content;
  int supportCount;
  int respectCount;
  int neutralCount;
  int commentCount;
  bool isSupported;
  bool isRespected;
  bool isNeutral;
  bool isEdited;
  DateTime? updatedAt;

  DertPost({
    required this.id,
    this.userId,
    required this.author,
    required this.handle,
    required this.category,
    required this.timeAgo,
    required this.content,
    this.supportCount = 0,
    this.respectCount = 0,
    this.neutralCount = 0,
    this.commentCount = 0,
    this.isSupported = false,
    this.isRespected = false,
    this.isNeutral = false,
    this.isEdited = false,
    this.updatedAt,
  });

  factory DertPost.fromJson(Map<String, dynamic> json) {
    final authorName = (json['authorName'] ?? 'Anonim').toString();
    final rawUpdatedAt = json['updatedAt']?.toString();

    return DertPost(
      id: json['id'].toString(),
      userId: json['userId'] is int
          ? json['userId'] as int
          : int.tryParse(json['userId']?.toString() ?? ''),
      author: authorName,
      handle:
          (json['handle'] ?? '@${authorName.toLowerCase().replaceAll(' ', '')}')
              .toString(),
      category: (json['category'] ?? 'Genel').toString(),
      timeAgo: (json['createdAt'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      isEdited: json['isEdited'] == true,
      updatedAt: rawUpdatedAt != null && rawUpdatedAt.isNotEmpty
          ? DateTime.tryParse(rawUpdatedAt)
          : null,
    );
  }

  void toggleSupport() {
    isSupported = !isSupported;
    supportCount += isSupported ? 1 : -1;
  }

  void toggleRespect() {
    isRespected = !isRespected;
    respectCount += isRespected ? 1 : -1;
  }
}
