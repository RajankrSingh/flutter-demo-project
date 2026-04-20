import '../models/job.dart';
import '../providers/match_preferences_provider.dart';

class JobMatcher {
  const JobMatcher._();

  static int scoreFor(Job job, MatchPreferences prefs) {
    double score = 25;

    final blob = [
      job.title,
      job.companyName,
      job.location,
      job.category,
      job.description,
      ...job.requirements,
    ].join(' ').toLowerCase();

    if (prefs.skills.isNotEmpty) {
      var matched = 0;
      for (final s in prefs.skills) {
        if (blob.contains(s.toLowerCase())) matched++;
      }
      score += (matched / prefs.skills.length) * 35;
    } else {
      score += 10;
    }

    if (prefs.preferredLocation.trim().isNotEmpty) {
      final loc = prefs.preferredLocation.toLowerCase();
      if (job.location.toLowerCase().contains(loc) || loc.contains(job.location.toLowerCase())) {
        score += 20;
      }
    } else {
      score += 8;
    }

    if (prefs.preferredJobTypes.isNotEmpty) {
      if (prefs.preferredJobTypes.contains(job.jobType)) {
        score += 15;
      }
    } else {
      score += 6;
    }

    final overlapStart = job.salaryMin > prefs.expectedSalaryMin
        ? job.salaryMin
        : prefs.expectedSalaryMin;
    final overlapEnd =
        job.salaryMax < prefs.expectedSalaryMax ? job.salaryMax : prefs.expectedSalaryMax;
    final overlap = overlapEnd > overlapStart ? overlapEnd - overlapStart : 0;
    final prefRange = (prefs.expectedSalaryMax - prefs.expectedSalaryMin).abs();
    if (prefRange > 0) {
      final ratio = overlap / prefRange;
      score += (ratio > 1 ? 1 : ratio) * 20;
    }

    final rounded = score.round();
    if (rounded < 10) return 10;
    if (rounded > 99) return 99;
    return rounded;
  }
}
