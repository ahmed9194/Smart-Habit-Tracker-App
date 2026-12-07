import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote.dart';

class QuoteService {
  QuoteService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _url = Uri.parse('https://dummyjson.com/quotes/random');

  Future<Quote> fetchRandomQuote() async {
    final response =
        await _client.get(_url).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('Server error ${response.statusCode}');
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    return Quote.fromJson(json as Map<String, dynamic>);
  }
}
