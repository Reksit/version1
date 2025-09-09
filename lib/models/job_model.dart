class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String type;
  final String? salary;
  final String description;
  final List<String> requirements;
  final String postedBy;
  final String postedByName;
  final String postedByEmail;
  final String postedAt;
  final String? applicationUrl;
  final String? contactEmail;
  final String status;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    this.salary,
    required this.description,
    required this.requirements,
    required this.postedBy,
    required this.postedByName,
    required this.postedByEmail,
    required this.postedAt,
    this.applicationUrl,
    this.contactEmail,
    required this.status,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      company: json['company'] ?? '',
      location: json['location'] ?? '',
      type: json['type'] ?? '',
      salary: json['salary'],
      description: json['description'] ?? '',
      requirements: List<String>.from(json['requirements'] ?? []),
      postedBy: json['postedBy'] ?? '',
      postedByName: json['postedByName'] ?? '',
      postedByEmail: json['postedByEmail'] ?? '',
      postedAt: json['postedAt'] ?? '',
      applicationUrl: json['applicationUrl'],
      contactEmail: json['contactEmail'],
      status: json['status'] ?? 'ACTIVE',
    );
  }

  DateTime get postedDate => DateTime.parse(postedAt);
}

class JobPost {
  final String title;
  final String company;
  final String location;
  final String type;
  final String? salary;
  final String description;
  final List<String> requirements;
  final String? applicationUrl;
  final String? contactEmail;

  JobPost({
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    this.salary,
    required this.description,
    required this.requirements,
    this.applicationUrl,
    this.contactEmail,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'company': company,
      'location': location,
      'type': type,
      'salary': salary,
      'description': description,
      'requirements': requirements,
      'applicationUrl': applicationUrl,
      'contactEmail': contactEmail,
    };
  }
}