class Doctor {
  final String id;
  final String? userId;
  final String name;
  final String? specialization;
  final int experienceYears;
  final String description;
  final List<String> availableDays;
  final List<String> timeSlots;

  Doctor({
    required this.id,
    this.userId,
    required this.name,
    this.specialization,
    this.experienceYears = 0,
    this.description = '',
    this.availableDays = const [],
    this.timeSlots = const [],
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId']?.toString() ?? json['user']?.toString(),
      name: json['name'] ?? json['fullName'] ?? 'Unknown Doctor',
      specialization: json['specialization'] ?? json['speciality'],
      experienceYears: (json['experienceYears'] ?? 0) is int
          ? (json['experienceYears'] ?? 0)
          : int.tryParse('${json['experienceYears']}') ?? 0,
      description: json['description'] ?? '',
      availableDays: (json['availableDays'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      timeSlots: (json['timeSlots'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}
