import 'package:flutter/foundation.dart';

import '../models/job.dart';
import '../services/job_api_service.dart';

class JobFilters {
  const JobFilters({
    this.query = '',
    this.jobType,
    this.locationQuery = '',
    this.salaryMin = 180000,
    this.salaryMax = 1200000,
  });

  final String query;
  final String? jobType;
  final String locationQuery;
  final int salaryMin;
  final int salaryMax;
}

class JobsProvider extends ChangeNotifier {
  JobsProvider(this._api);

  final JobApiService _api;

  List<Job> _all = [];
  JobFilters _filters = const JobFilters();
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  int _visibleCount = 8;
  static const _pageSize = 8;

  List<Job> get allJobs => List.unmodifiable(_all);
  JobFilters get filters => _filters;
  bool get isLoading => _loading;
  bool get isLoadingMore => _loadingMore;
  String? get errorMessage => _error;

  List<String> get jobTypes {
    final set = _all.map((j) => j.jobType).toSet().toList()..sort();
    return set;
  }

  List<Job> get _filtered {
    final q = _filters.query.trim().toLowerCase();
    final loc = _filters.locationQuery.trim().toLowerCase();
    return _all.where((job) {
      if (_filters.jobType != null && job.jobType != _filters.jobType) {
        return false;
      }
      if (job.salaryMax < _filters.salaryMin ||
          job.salaryMin > _filters.salaryMax) {
        return false;
      }
      if (loc.isNotEmpty && !job.location.toLowerCase().contains(loc)) {
        return false;
      }
      if (q.isEmpty) return true;
      final blob =
          '${job.title} ${job.companyName} ${job.location} ${job.category}'
              .toLowerCase();
      return blob.contains(q);
    }).toList();
  }

  List<Job> get visibleJobs => _filtered.take(_visibleCount).toList();

  bool get canLoadMore => _visibleCount < _filtered.length;

  int get filteredTotal => _filtered.length;

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    _visibleCount = _pageSize;
    notifyListeners();
    try {
      _all = await _api.fetchAllJobs();
      _error = null;
    } catch (e) {
      _error = 'Could not load jobs. Pull to retry.';
      _all = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_loadingMore || !canLoadMore) return;
    _loadingMore = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _visibleCount = (_visibleCount + _pageSize).clamp(0, _filtered.length);
    _loadingMore = false;
    notifyListeners();
  }

  void setFilters(JobFilters next) {
    _filters = next;
    _visibleCount = _pageSize > _filtered.length ? _filtered.length : _pageSize;
    notifyListeners();
  }

  Job? jobById(String id) {
    for (final j in _all) {
      if (j.id == id) return j;
    }
    return null;
  }
}
