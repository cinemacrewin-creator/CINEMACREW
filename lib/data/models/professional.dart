enum ProfileStatus { pending, approved, rejected }

enum Gender {
  female('Female'),
  male('Male'),
  nonBinary('Non-binary');

  const Gender(this.label);
  final String label;
}

extension ProfileStatusX on ProfileStatus {
  String get label => switch (this) {
        ProfileStatus.pending => 'Pending review',
        ProfileStatus.approved => 'Approved',
        ProfileStatus.rejected => 'Rejected',
      };
}

class FeaturedProject {
  const FeaturedProject({
    required this.title,
    required this.role,
    required this.year,
    required this.format,
    required this.image,
  });

  final String title;
  final String role;
  final int year;
  final String format; // Feature Film, Web Series, Ad Film...
  final String image;
}

class Showreel {
  const Showreel({
    required this.title,
    required this.durationSeconds,
    required this.poster,
    this.resolution = '4K',
    this.fps = 24,
    this.aspect = '2.39:1',
  });

  final String title;
  final int durationSeconds;
  final String poster;
  final String resolution;
  final int fps;
  final String aspect;
}

class Professional {
  const Professional({
    required this.id,
    required this.name,
    required this.craftId,
    required this.city,
    required this.experienceYears,
    required this.headline,
    required this.about,
    required this.skills,
    required this.languages,
    required this.email,
    required this.phone,
    required this.photo,
    required this.portfolio,
    required this.joinedAt,
    this.projects = const [],
    this.showreel,
    this.status = ProfileStatus.approved,
    this.isFeatured = false,
    this.isVerified = false,
    this.isUserCreated = false,
    this.gender,
    this.playingAgeMin,
    this.playingAgeMax,
    this.heightCm,
  });

  static const maxPortfolio = 10;

  // Casting details (optional) — used to match auditions.
  final Gender? gender;
  final int? playingAgeMin;
  final int? playingAgeMax;
  final int? heightCm;

  /// Child artist: plays under-18 roles only.
  bool get isChild => playingAgeMax != null && playingAgeMax! < 18;

  String? get playingAgeLabel =>
      playingAgeMin == null || playingAgeMax == null ? null : 'Plays $playingAgeMin–$playingAgeMax';

  final String id;
  final String name;
  final String craftId;
  final String city;
  final int experienceYears;
  final String headline; // short introduction
  final String about;
  final List<String> skills;
  final List<String> languages;
  final String email;
  final String phone;
  final String photo; // asset path ('' = no photo)
  final List<String> portfolio; // asset paths, max 10
  final DateTime joinedAt;
  final List<FeaturedProject> projects;
  final Showreel? showreel;
  final ProfileStatus status;
  final bool isFeatured;
  final bool isVerified;
  final bool isUserCreated;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }

  bool get isApproved => status == ProfileStatus.approved;

  Professional copyWith({
    String? name,
    String? craftId,
    String? city,
    int? experienceYears,
    String? headline,
    String? about,
    List<String>? skills,
    List<String>? languages,
    String? email,
    String? phone,
    String? photo,
    List<String>? portfolio,
    List<FeaturedProject>? projects,
    ProfileStatus? status,
    bool? isFeatured,
    bool? isVerified,
    Gender? gender,
    int? playingAgeMin,
    int? playingAgeMax,
    int? heightCm,
  }) =>
      Professional(
        gender: gender ?? this.gender,
        playingAgeMin: playingAgeMin ?? this.playingAgeMin,
        playingAgeMax: playingAgeMax ?? this.playingAgeMax,
        heightCm: heightCm ?? this.heightCm,
        id: id,
        name: name ?? this.name,
        craftId: craftId ?? this.craftId,
        city: city ?? this.city,
        experienceYears: experienceYears ?? this.experienceYears,
        headline: headline ?? this.headline,
        about: about ?? this.about,
        skills: skills ?? this.skills,
        languages: languages ?? this.languages,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        photo: photo ?? this.photo,
        portfolio: portfolio ?? this.portfolio,
        joinedAt: joinedAt,
        projects: projects ?? this.projects,
        showreel: showreel,
        status: status ?? this.status,
        isFeatured: isFeatured ?? this.isFeatured,
        isVerified: isVerified ?? this.isVerified,
        isUserCreated: isUserCreated,
      );
}

/// Quick "who" filter used in craft listings and the Reels feed.
enum PeopleFilter {
  all('All'),
  male('Male'),
  female('Female'),
  children('Children');

  const PeopleFilter(this.label);
  final String label;

  bool matches(Professional p) => switch (this) {
        PeopleFilter.all => true,
        PeopleFilter.male => p.gender == Gender.male && !p.isChild,
        PeopleFilter.female => p.gender == Gender.female && !p.isChild,
        PeopleFilter.children => p.isChild,
      };
}

/// Experience filter bands used by listing filters.
enum ExperienceBand {
  any('Any', 0, 999),
  emerging('0–3 yrs', 0, 3),
  established('4–7 yrs', 4, 7),
  senior('8–12 yrs', 8, 12),
  veteran('13+ yrs', 13, 999);

  const ExperienceBand(this.label, this.min, this.max);
  final String label;
  final int min;
  final int max;

  bool matches(int years) => years >= min && years <= max;
}
