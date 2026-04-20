import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kAppliedJobIds = 'applied_job_ids';

class AppliedJobsProvider extends ChangeNotifier {
  AppliedJobsProvider();

  final Set<String> _ids = {};
  bool _ready = false;

  bool get isReady => _ready;
  Set<String> get ids => Set.unmodifiable(_ids);

  bool isApplied(String jobId) => _ids.contains(jobId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kAppliedJobIds) ?? [];
    _ids
      ..clear()
      ..addAll(list);
    _ready = true;
    notifyListeners();
  }

  Future<void> apply(String jobId) async {
    if (_ids.contains(jobId)) return;
    _ids.add(jobId);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kAppliedJobIds, _ids.toList());
  }
}
