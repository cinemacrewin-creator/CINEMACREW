import 'professional.dart';
export 'professional.dart' show Gender;

enum OpportunityType {
  audition('Audition', 'Auditions'),
  crewCall('Crew call', 'Crew calls'),
  event('Event', 'Events');

  const OpportunityType(this.label, this.plural);
  final String label;
  final String plural;
}

enum PostingStatus { pending, live, rejected, closed }

extension PostingStatusX on PostingStatus {
  String get label => switch (this) {
        PostingStatus.pending => 'In review',
        PostingStatus.live => 'Live',
        PostingStatus.rejected => 'Rejected',
        PostingStatus.closed => 'Closed',
      };
}

/// An audition, crew call or industry event. Requirements are optional —
/// an opportunity with none is open to every member.
class Opportunity {
  const Opportunity({
    required this.id,
    required this.type,
    required this.title,
    required this.organiser,
    required this.postedById,
    required this.poster,
    required this.city,
    required this.venue,
    required this.description,
    required this.eventDate,
    required this.deadline,
    required this.postedAt,
    this.roleName,
    this.crafts = const [],
    this.gender,
    this.ageMin,
    this.ageMax,
    this.languages = const [],
    this.minExperience = 0,
    this.compensation = '',
    this.status = PostingStatus.live,
  });

  final String id;
  final OpportunityType type;
  final String title;
  final String? roleName;
  final String organiser;
  final String postedById; // AppUser.id of the poster
  final String poster; // asset path
  final String city;
  final String venue;
  final String description;
  final DateTime eventDate; // shoot / audition / event date
  final DateTime deadline;
  final DateTime postedAt;

  // Targeting
  final List<String> crafts; // empty = any craft
  final Gender? gender; // null = any
  final int? ageMin;
  final int? ageMax;
  final List<String> languages; // empty = any; otherwise at least one
  final int minExperience;

  final String compensation;
  final PostingStatus status;

  bool get hasRequirements =>
      crafts.isNotEmpty || gender != null || ageMin != null || ageMax != null || languages.isNotEmpty || minExperience > 0;

  bool get isExpired => deadline.isBefore(DateTime.now());
  bool get isOpen => status == PostingStatus.live && !isExpired;

  Opportunity copyWith({PostingStatus? status}) => Opportunity(
        id: id,
        type: type,
        title: title,
        roleName: roleName,
        organiser: organiser,
        postedById: postedById,
        poster: poster,
        city: city,
        venue: venue,
        description: description,
        eventDate: eventDate,
        deadline: deadline,
        postedAt: postedAt,
        crafts: crafts,
        gender: gender,
        ageMin: ageMin,
        ageMax: ageMax,
        languages: languages,
        minExperience: minExperience,
        compensation: compensation,
        status: status ?? this.status,
      );
}

enum ApplicationStatus {
  applied('Applied'),
  shortlisted('Shortlisted'),
  auditionCall('Audition call'),
  selected('Selected'),
  notSelected('Not selected');

  const ApplicationStatus(this.label);
  final String label;

  /// Position on the applicant's progress tracker.
  int get step => switch (this) {
        ApplicationStatus.applied => 0,
        ApplicationStatus.shortlisted => 1,
        ApplicationStatus.auditionCall => 2,
        ApplicationStatus.selected || ApplicationStatus.notSelected => 3,
      };
}

class Application {
  const Application({
    required this.id,
    required this.opportunityId,
    required this.professionalId,
    required this.appliedAt,
    required this.updatedAt,
    this.note = '',
    this.status = ApplicationStatus.applied,
  });

  final String id;
  final String opportunityId;
  final String professionalId;
  final String note;
  final ApplicationStatus status;
  final DateTime appliedAt;
  final DateTime updatedAt;

  Application copyWith({ApplicationStatus? status}) => Application(
        id: id,
        opportunityId: opportunityId,
        professionalId: professionalId,
        note: note,
        status: status ?? this.status,
        appliedAt: appliedAt,
        updatedAt: DateTime.now(),
      );
}
