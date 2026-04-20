import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kMatchSkills = 'match_pref_skills';
const _kMatchLocation = 'match_pref_location';
const _kMatchSalaryMin = 'match_pref_salary_min';
const _kMatchSalaryMax = 'match_pref_salary_max';
const _kMatchJobTypes = 'match_pref_job_types';

class MatchPreferences {
  const MatchPreferences({
    this.skills = const [],
    this.preferredLocation = '',
    this.expectedSalaryMin = 180000,
    this.expectedSalaryMax = 1200000,
    this.preferredJobTypes = const {},
  });

  final List<String> skills;
  final String preferredLocation;
  final int expectedSalaryMin;
  final int expectedSalaryMax;
  final Set<String> preferredJobTypes;

  MatchPreferences copyWith({
    List<String>? skills,
    String? preferredLocation,
    int? expectedSalaryMin,
    int? expectedSalaryMax,
    Set<String>? preferredJobTypes,
  }) {
    return MatchPreferences(
      skills: skills ?? this.skills,
      preferredLocation: preferredLocation ?? this.preferredLocation,
      expectedSalaryMin: expectedSalaryMin ?? this.expectedSalaryMin,
      expectedSalaryMax: expectedSalaryMax ?? this.expectedSalaryMax,
      preferredJobTypes: preferredJobTypes ?? this.preferredJobTypes,
    );
  }
}

class MatchPreferencesProvider extends ChangeNotifier {
  MatchPreferencesProvider();

  MatchPreferences _prefs = const MatchPreferences();
  bool _ready = false;

  MatchPreferences get prefs => _prefs;
  bool get isReady => _ready;

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final skills = (sp.getStringList(_kMatchSkills) ?? const [])
        .where((s) => s.trim().isNotEmpty)
        .map((s) => s.trim())
        .toList(growable: false);
    final location = sp.getString(_kMatchLocation) ?? '';
    final min = sp.getInt(_kMatchSalaryMin) ?? 180000;
    final max = sp.getInt(_kMatchSalaryMax) ?? 1200000;
    final types = (sp.getStringList(_kMatchJobTypes) ?? const []).toSet();
    _prefs = MatchPreferences(
      skills: skills,
      preferredLocation: location,
      expectedSalaryMin: min,
      expectedSalaryMax: max,
      preferredJobTypes: types,
    );
    _ready = true;
    notifyListeners();
  }

  Future<void> save(MatchPreferences next) async {
    _prefs = next;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(_kMatchSkills, next.skills);
    await sp.setString(_kMatchLocation, next.preferredLocation);
    await sp.setInt(_kMatchSalaryMin, next.expectedSalaryMin);
    await sp.setInt(_kMatchSalaryMax, next.expectedSalaryMax);
    await sp.setStringList(_kMatchJobTypes, next.preferredJobTypes.toList());
  }
}
