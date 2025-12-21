class Candidate {
  final String name;
  final String faculty;
  final String imageUrl;
  final int votes;

  Candidate({
    required this.name,
    required this.faculty,
    required this.imageUrl,
    required this.votes,
  });

  factory Candidate.fromJson(Map<String, dynamic> json) {
    return Candidate(
      name: json['name'],
      faculty: json['faculty'],
      imageUrl: json['imageUrl'],
      votes: json['votes'],
    );
  }
}
