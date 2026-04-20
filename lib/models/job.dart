import 'package:intl/intl.dart';

class Job {
  const Job({
    required this.id,
    required this.title,
    required this.companyName,
    required this.location,
    required this.salaryMin,
    required this.salaryMax,
    required this.jobType,
    required this.category,
    required this.description,
    required this.requirements,
  });

  final String id;
  final String title;
  final String companyName;
  final String location;
  final int salaryMin;
  final int salaryMax;
  final String jobType;
  final String category;
  final String description;
  final List<String> requirements;

  String get salaryRangeLabel {
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: 'Rs ',
      decimalDigits: 0,
    );
    return '${fmt.format(salaryMin)} – ${fmt.format(salaryMax)} / yr';
  }

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] as String,
      title: json['title'] as String,
      companyName: json['companyName'] as String,
      location: json['location'] as String,
      salaryMin: (json['salaryMin'] as num).toInt(),
      salaryMax: (json['salaryMax'] as num).toInt(),
      jobType: json['jobType'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      requirements: (json['requirements'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'companyName': companyName,
        'location': location,
        'salaryMin': salaryMin,
        'salaryMax': salaryMax,
        'jobType': jobType,
        'category': category,
        'description': description,
        'requirements': requirements,
      };
}
