import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/jobs_provider.dart';
import '../providers/match_preferences_provider.dart';

class MatchPreferencesScreen extends StatefulWidget {
  const MatchPreferencesScreen({super.key});

  @override
  State<MatchPreferencesScreen> createState() => _MatchPreferencesScreenState();
}

class _MatchPreferencesScreenState extends State<MatchPreferencesScreen> {
  late final TextEditingController _skillsController;
  late final TextEditingController _locationController;
  late RangeValues _salary;
  late Set<String> _selectedTypes;

  static const _minSalary = 120000.0;
  static const _maxSalary = 1800000.0;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<MatchPreferencesProvider>().prefs;
    _skillsController = TextEditingController(text: prefs.skills.join(', '));
    _locationController = TextEditingController(text: prefs.preferredLocation);
    _salary = RangeValues(
      prefs.expectedSalaryMin.toDouble().clamp(_minSalary, _maxSalary),
      prefs.expectedSalaryMax.toDouble().clamp(_minSalary, _maxSalary),
    );
    _selectedTypes = Set<String>.from(prefs.preferredJobTypes);
  }

  @override
  void dispose() {
    _skillsController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final skillTokens = _skillsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    await context.read<MatchPreferencesProvider>().save(
          MatchPreferences(
            skills: skillTokens,
            preferredLocation: _locationController.text.trim(),
            expectedSalaryMin: _salary.start.round(),
            expectedSalaryMax: _salary.end.round(),
            preferredJobTypes: _selectedTypes,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Match preferences updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final jobs = context.watch<JobsProvider>();
    final money = NumberFormat.currency(
      locale: 'en_IN',
      symbol: 'Rs ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart match preferences'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.auto_awesome_rounded),
          label: const Text('Save preferences'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          Text(
            'Set your preferences and we rank jobs with an AI-like match score.',
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _skillsController,
            decoration: const InputDecoration(
              labelText: 'Skills',
              hintText: 'electrician, wiring, maintenance',
              helperText: 'Separate skills with commas',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Preferred location',
              hintText: 'Mumbai',
            ),
          ),
          const SizedBox(height: 20),
          Text('Preferred annual salary', style: text.titleSmall),
          const SizedBox(height: 4),
          Text(
            '${money.format(_salary.start)} - ${money.format(_salary.end)}',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          RangeSlider(
            values: _salary,
            min: _minSalary,
            max: _maxSalary,
            divisions: 14,
            labels: RangeLabels(
              money.format(_salary.start),
              money.format(_salary.end),
            ),
            onChanged: (next) => setState(() => _salary = next),
          ),
          const SizedBox(height: 12),
          Text('Preferred job types', style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: jobs.jobTypes.map((type) {
              final selected = _selectedTypes.contains(type);
              return FilterChip(
                label: Text(type),
                selected: selected,
                onSelected: (on) {
                  setState(() {
                    if (on) {
                      _selectedTypes.add(type);
                    } else {
                      _selectedTypes.remove(type);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
