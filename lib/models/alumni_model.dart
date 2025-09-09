class AlumniProfile {
  final String id;
  final String name;
  final String email;
  final String department;
  final String? phoneNumber;
  final String? graduationYear;
  final String? batch;
  final String? placedCompany;
  final String? currentPosition;
  final String? currentCompany;
  final String? location;
  final String? bio;
  final List<String>? skills;
  final int? workExperience;
  final List<String>? achievements;
  final String? linkedinUrl;
  final String? githubUrl;
  final String? portfolioUrl;
  final String? personalWebsite;
  final String? aboutMe;
  final String? industry;
  final String? specialization;
  final List<String>? certifications;
  final List<String>? projects;
  final List<String>? technicalSkills;
  final List<String>? softSkills;
  final List<String>? languages;
  final bool? isAvailableForMentorship;
  final String? profilePicture;
  final bool? mentorshipAvailable;

  AlumniProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    this.phoneNumber,
    this.graduationYear,
    this.batch,
    this.placedCompany,
    this.currentPosition,
    this.currentCompany,
    this.location,
    this.bio,
    this.skills,
    this.workExperience,
    this.achievements,
    this.linkedinUrl,
    this.githubUrl,
    this.portfolioUrl,
    this.personalWebsite,
    this.aboutMe,
    this.industry,
    this.specialization,
    this.certifications,
    this.projects,
    this.technicalSkills,
    this.softSkills,
    this.languages,
    this.isAvailableForMentorship,
    this.profilePicture,
    this.mentorshipAvailable,
  });

  factory AlumniProfile.fromJson(Map<String, dynamic> json) {
    return AlumniProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      department: json['department'] ?? '',
      phoneNumber: json['phoneNumber'],
      graduationYear: json['graduationYear'],
      batch: json['batch'],
      placedCompany: json['placedCompany'],
      currentPosition: json['currentPosition'],
      currentCompany: json['currentCompany'],
      location: json['location'],
      bio: json['bio'],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : null,
      workExperience: json['workExperience'],
      achievements: json['achievements'] != null ? List<String>.from(json['achievements']) : null,
      linkedinUrl: json['linkedinUrl'],
      githubUrl: json['githubUrl'],
      portfolioUrl: json['portfolioUrl'],
      personalWebsite: json['personalWebsite'],
      aboutMe: json['aboutMe'],
      industry: json['industry'],
      specialization: json['specialization'],
      certifications: json['certifications'] != null ? List<String>.from(json['certifications']) : null,
      projects: json['projects'] != null ? List<String>.from(json['projects']) : null,
      technicalSkills: json['technicalSkills'] != null ? List<String>.from(json['technicalSkills']) : null,
      softSkills: json['softSkills'] != null ? List<String>.from(json['softSkills']) : null,
      languages: json['languages'] != null ? List<String>.from(json['languages']) : null,
      isAvailableForMentorship: json['isAvailableForMentorship'],
      profilePicture: json['profilePicture'],
      mentorshipAvailable: json['mentorshipAvailable'],
    );
  }
}

class AlumniStats {
  final int networkConnections;
  final int eventsCount;
  final int jobsPosted;

  AlumniStats({
    required this.networkConnections,
    required this.eventsCount,
    required this.jobsPosted,
  });

  factory AlumniStats.fromJson(Map<String, dynamic> json) {
    return AlumniStats(
      networkConnections: json['networkConnections'] ?? 0,
      eventsCount: json['eventsCount'] ?? 0,
      jobsPosted: json['jobsPosted'] ?? 0,
    );
  }
}