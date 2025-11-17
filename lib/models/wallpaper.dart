class Wallpaper {
  final String id;
  final String title;
  final String url;
  final String category;
  final String author;

  Wallpaper({
    required this.id,
    required this.title,
    required this.url,
    required this.category,
    required this.author,
  });

  factory Wallpaper.fromJson(Map<String, dynamic> json) {
    return Wallpaper(
      id: json['id'] as String,
      title: json['title'] as String,
      url: json['url'] as String,
      category: json['category'] as String,
      author: json['author'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'category': category,
      'author': author,
    };
  }
}
