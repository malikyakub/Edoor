import 'dart:convert';

import 'package:ecodeey/src/models/candidate.dart';
import 'package:ecodeey/src/widgets/voting_result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ecodeey/src/utils/app_colors.dart';

class LiveFeedPage extends StatefulWidget {
  @override
  _LiveFeedPageState createState() => _LiveFeedPageState();
}

class _LiveFeedPageState extends State<LiveFeedPage> {
  late Future<List<Candidate>> _candidatesFuture;
  int _totalVotes = 0;

  @override
  void initState() {
    super.initState();
    _candidatesFuture = _loadCandidates();
  }

  Future<List<Candidate>> _loadCandidates() async {
    final String response =
    await rootBundle.loadString('assets/data/live_feed_data.json');
    final List<dynamic> data = json.decode(response);

    List<Candidate> candidates =
    data.map((json) => Candidate.fromJson(json)).toList();

    candidates.sort((a, b) => b.votes.compareTo(a.votes));
    _totalVotes = candidates.fold(0, (sum, item) => sum + item.votes);

    return candidates;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    final List<Color> listColors = [
      const Color(0xFF2563EB),
      const Color(0xFF1D4ED8),
      const Color(0xFF1E40AF),
      const Color(0xFF0284C7),
      const Color(0xFF0891B2),
      const Color(0xFF0F766E),
      const Color(0xFF64748B),
      const Color(0xFF475569),
      const Color(0xFF334155),
      const Color(0xFF1E293B),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<List<Candidate>>(
        future: _candidatesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No candidates found.'));
          }

          final candidates = snapshot.data!;
          final topTwo = candidates.length >= 2
              ? candidates.sublist(0, 2)
              : candidates;
          final rest =
          candidates.length > 2 ? candidates.sublist(2) : <Candidate>[];

          return Column(
            children: [
              /// Top two candidates
              Container(
                height: screenHeight * 0.4,
                child: Row(
                  children: [
                    _buildTopCandidate(
                      topTwo[0],
                      AppColors.primary,
                      CrossAxisAlignment.start,
                      TextAlign.left,
                    ),
                    if (topTwo.length > 1)
                      _buildTopCandidate(
                        topTwo[1],
                        AppColors.secondary,
                        CrossAxisAlignment.end,
                        TextAlign.right,
                      ),
                  ],
                ),
              ),

              /// Remaining candidates
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 20, 16, 10),
                          child: Text(
                            'Other Candidates',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.only(left: 16, right: 16),
                            itemCount: rest.length,
                            itemBuilder: (context, index) {
                              final candidate = rest[index];
                              final percentage = (candidate.votes / _totalVotes) * 100;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: VotingResultCard(
                                  name: candidate.name,
                                  faculty: candidate.faculty,
                                  votes: candidate.votes,
                                  percentage: percentage,
                                  imageUrl: candidate.imageUrl,
                                  color: listColors[index % listColors.length],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            ],
          );
        },
      ),
    );
  }

  Widget _buildTopCandidate(Candidate candidate, Color color,
      CrossAxisAlignment crossAlignment, TextAlign textAlign) {
    return Expanded(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            candidate.imageUrl,
            fit: BoxFit.cover,
          ),
          Container(
            color: color.withOpacity(0.7),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: crossAlignment,
              children: [
                Text(
                  candidate.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: textAlign,
                ),
                const SizedBox(height: 6),
                Text(
                  candidate.faculty,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                  textAlign: textAlign,
                ),
                const SizedBox(height: 6),
                Text(
                  '${candidate.votes} Votes',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: textAlign,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
