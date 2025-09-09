class Event {
  final String id;
  final String title;
  final String description;
  final String startDateTime;
  final String? endDateTime;
  final String location;
  final String type;
  final String organizer;
  final String organizerName;
  final String? organizerEmail;
  final int? maxAttendees;
  final List<String> attendees;
  final String? specialRequirements;
  final String? status;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.startDateTime,
    this.endDateTime,
    required this.location,
    required this.type,
    required this.organizer,
    required this.organizerName,
    this.organizerEmail,
    this.maxAttendees,
    required this.attendees,
    this.specialRequirements,
    this.status,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      startDateTime: json['startDateTime'] ?? '',
      endDateTime: json['endDateTime'],
      location: json['location'] ?? '',
      type: json['type'] ?? '',
      organizer: json['organizer'] ?? '',
      organizerName: json['organizerName'] ?? '',
      organizerEmail: json['organizerEmail'],
      maxAttendees: json['maxAttendees'],
      attendees: List<String>.from(json['attendees'] ?? []),
      specialRequirements: json['specialRequirements'],
      status: json['status'],
    );
  }

  DateTime get startDate => DateTime.parse(startDateTime);
  DateTime? get endDate => endDateTime != null ? DateTime.parse(endDateTime!) : null;
  
  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isOngoing {
    final now = DateTime.now();
    final end = endDate ?? startDate.add(const Duration(hours: 2));
    return now.isAfter(startDate) && now.isBefore(end);
  }
  bool get isCompleted {
    final end = endDate ?? startDate.add(const Duration(hours: 2));
    return DateTime.now().isAfter(end);
  }
}

class EventRequest {
  final String title;
  final String description;
  final String location;
  final String startDateTime;
  final String? endDateTime;
  final int maxAttendees;
  final String? specialRequirements;
  final String targetAudience;
  final String eventType;

  EventRequest({
    required this.title,
    required this.description,
    required this.location,
    required this.startDateTime,
    this.endDateTime,
    required this.maxAttendees,
    this.specialRequirements,
    required this.targetAudience,
    required this.eventType,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
      'maxAttendees': maxAttendees,
      'specialRequirements': specialRequirements,
      'targetAudience': targetAudience,
      'eventType': eventType,
    };
  }
}