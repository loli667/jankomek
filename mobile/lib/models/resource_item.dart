class ResourceItemModel {
  const ResourceItemModel({
    required this.title,
    this.author,
    this.description,
    required this.url,
    this.coverUrl,
    required this.category,
    required this.emotionTags,
  });

  factory ResourceItemModel.fromJson(Map<String, dynamic> json) {
    final tags = json['emotion_tags'] as List<dynamic>? ?? [];
    return ResourceItemModel(
      title: json['title'] as String,
      author: json['author'] as String?,
      description: json['description'] as String?,
      url: json['url'] as String,
      coverUrl: json['cover_url'] as String?,
      category: json['category'] as String,
      emotionTags: tags.cast<String>(),
    );
  }

  final String title;
  final String? author;
  final String? description;
  final String url;
  final String? coverUrl;
  final String category;
  final List<String> emotionTags;
}
