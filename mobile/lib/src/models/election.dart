class Election {
  final String id;
  final String name;
  final String? title;
  final String? description;
  final String imageUrl;
  final String? faculty;
  final DateTime electionDate;
  final int? registrationFee;

  Election({
    required this.id,
    required this.name,
    this.title,
    this.description,
    required this.imageUrl,
    this.faculty,
    required this.electionDate,
    this.registrationFee,
  });

  factory Election.fromJson(Map<String, dynamic> json) {
    return Election(
      id: json['id'] as String,
      name: json['name'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String,
      faculty: json['faculty'] as String?,
      electionDate: DateTime.parse(json['start_date'] as String),
      registrationFee: json['registration_fee'] as int?,
    );
  }
}
