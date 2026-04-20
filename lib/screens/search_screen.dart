import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/jobs_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _query;
  late final TextEditingController _location;
  String? _jobType;
  late RangeValues _salary;

  static const _salaryMinBound = 120000.0;
  static const _salaryMaxBound = 1800000.0;

  @override
  void initState() {
    super.initState();
    final f = context.read<JobsProvider>().filters;
    _query = TextEditingController(text: f.query);
    _location = TextEditingController(text: f.locationQuery);
    _jobType = f.jobType;
    _salary = RangeValues(
      f.salaryMin.toDouble().clamp(_salaryMinBound, _salaryMaxBound),
      f.salaryMax.toDouble().clamp(_salaryMinBound, _salaryMaxBound),
    );
  }

  @override
  void dispose() {
    _query.dispose();
    _location.dispose();
    super.dispose();
  }

  void _apply() {
    context.read<JobsProvider>().setFilters(
          JobFilters(
            query: _query.text,
            jobType: _jobType,
            locationQuery: _location.text,
            salaryMin: _salary.start.round(),
            salaryMax: _salary.end.round(),
          ),
        );
    context.pop();
  }

  void _reset() {
    setState(() {
      _query.clear();
      _location.clear();
      _jobType = null;
      _salary = const RangeValues(_salaryMinBound, _salaryMaxBound);
    });
  }

  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<JobsProvider>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final money = NumberFormat.currency(
      locale: 'en_IN',
      symbol: 'Rs ',
      decimalDigits: 0,
    );

    final types = jobs.jobTypes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & filters'),
        actions: [
          TextButton(onPressed: _reset, child: const Text('Reset')),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _apply,
          child: const Text('Apply filters'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Text(
            'Find shifts, trades, and field roles that fit your life.',
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _query,
            decoration: const InputDecoration(
              labelText: 'Keywords',
              hintText: 'Welder, warehouse, electrician...',
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _location,
            decoration: const InputDecoration(
              labelText: 'Location contains',
              hintText: 'City or state',
            ),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            initialValue: _jobType,
            decoration: const InputDecoration(labelText: 'Job type'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Any schedule'),
              ),
              ...types.map(
                (t) => DropdownMenuItem<String?>(value: t, child: Text(t)),
              ),
            ],
            onChanged: (v) => setState(() => _jobType = v),
          ),
          const SizedBox(height: 24),
          Text('Salary band (yearly)', style: text.titleSmall),
          const SizedBox(height: 6),
          Text(
            '${money.format(_salary.start)} – ${money.format(_salary.end)}',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          RangeSlider(
            values: _salary,
            min: _salaryMinBound,
            max: _salaryMaxBound,
            divisions: 13,
            labels: RangeLabels(
              money.format(_salary.start),
              money.format(_salary.end),
            ),
            onChanged: (v) => setState(() => _salary = v),
          ),
          const SizedBox(height: 8),
          Text(
            'Tip: widen the band if you are exploring a new trade or relocating.',
            style: text.bodySmall?.copyWith(color: scheme.outline),
          ),
        ],
      ),
    );
  }
}
