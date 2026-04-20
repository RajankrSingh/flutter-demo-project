import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kBookmarkIds = 'bookmarked_job_ids';

class BookmarksProvider extends ChangeNotifier {
  BookmarksProvider();

  final Set<String> _ids = {};
  bool _ready = false;

  bool get isReady => _ready;
  Set<String> get ids => Set.unmodifiable(_ids);

  bool isBookmarked(String jobId) => _ids.contains(jobId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kBookmarkIds) ?? [];
    _ids
      ..clear()
      ..addAll(list);
    _ready = true;
    notifyListeners();
  }

  Future<void> toggle(String jobId) async {
    if (_ids.contains(jobId)) {
      _ids.remove(jobId);
    } else {
      _ids.add(jobId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kBookmarkIds, _ids.toList());
  }
}
