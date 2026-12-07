/// Dart model for the JSON returned by https://dummyjson.com/quotes/random
/// Example: {"id": 1, "quote": "...", "author": "..."}
class Quote {
  const Quote({required this.id, required this.text, required this.author});

  final int id;
  final String text;
  final String author;

  factory Quote.fromJson(Map<String, dynamic> json) {
    final text = json['quote'];
    if (text is! String || text.isEmpty) {
      throw const FormatException('Missing "quote" field');
    }
    return Quote(
      id: json['id'] as int? ?? 0,
      text: text,
      author: json['author'] as String? ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'quote': text, 'author': author};
}
