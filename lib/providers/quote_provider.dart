import 'package:flutter/foundation.dart';

import '../models/quote.dart';
import '../services/quote_service.dart';

class QuoteProvider extends ChangeNotifier {
  QuoteProvider(this._service);

  final QuoteService _service;

  static const _offlineTips = [
    Quote(id: -1, text: 'Small steps every day lead to big results.', author: 'Daily tip'),
    Quote(id: -2, text: 'Start with two minutes. Showing up is the habit.', author: 'Daily tip'),
    Quote(id: -3, text: 'Never miss twice in a row.', author: 'Daily tip'),
  ];

  Quote? quote;
  bool loading = false;

  /// True when the API could not be reached and a local tip is shown.
  bool offline = false;

  Future<void> load() async {
    if (loading) return;
    loading = true;
    notifyListeners();
    try {
      quote = await _service.fetchRandomQuote();
      offline = false;
    } catch (_) {
      quote = _offlineTips[DateTime.now().day % _offlineTips.length];
      offline = true;
    }
    loading = false;
    notifyListeners();
  }
}
