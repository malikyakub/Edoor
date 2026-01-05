class Candidate {
  final String name;
  final String faculty;
  final String imageUrl;
  final int votes;
  final String? about;
  final String? id;

  Candidate({
    required this.name,
    required this.faculty,
    required this.imageUrl,
    required this.votes,
    this.about,
    this.id,
  });

  factory Candidate.fromJson(Map<String, dynamic> json) {
    return Candidate(
      name: json['name'] ?? '',
      faculty: json['faculty'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image_url'] ?? '',
      votes: json['votes'] ?? 0,
      about: json['about'],
      id: json['id'],
    );
  }
}
