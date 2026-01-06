import 'package:edoor/src/models/candidate.dart';
import 'package:edoor/services/supabase_service.dart';
import 'package:edoor/src/widgets/voting_result_card.dart';
import 'package:flutter/material.dart';
import 'package:edoor/src/utils/app_colors.dart';

class LiveFeedPage extends StatefulWidget {
  final String electionId;

  const LiveFeedPage({super.key, required this.electionId});

  @override
  _LiveFeedPageState createState() => _LiveFeedPageState();
}

class _LiveFeedPageState extends State<LiveFeedPage> {
  late Stream<List<Candidate>> _candidatesStream;
  int _totalVotes = 0;
  final SupabaseService _supabaseService = SupabaseService();

  @override
  void initState() {
    super.initState();
    _candidatesStream = _setupCandidatesStream();
  }

  Stream<List<Candidate>> _setupCandidatesStream() {
    return _supabaseService.getCandidates(widget.electionId).map((data) {
      List<Candidate> candidates =
          data.map((json) => Candidate.fromJson(json)).toList();
      candidates.sort((a, b) => b.votes.compareTo(a.votes));
      return candidates;
    });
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
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: StreamBuilder<List<Candidate>>(
        stream: _candidatesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No candidates found.'));
          }

          final candidates = snapshot.data!;
          _totalVotes = candidates.fold(0, (sum, item) => sum + item.votes);
          final topTwo =
              candidates.length >= 2 ? candidates.sublist(0, 2) : candidates;
          final rest =
              candidates.length > 2 ? candidates.sublist(2) : <Candidate>[];

          return Column(
            children: [
              /// Top two candidates
              Container(
                height: screenHeight * 0.4,
                child: Row(
                  children: [
                    if (topTwo.isNotEmpty)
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
                              final percentage = _totalVotes > 0
                                  ? (candidate.votes / _totalVotes) * 100
                                  : 0.0;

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

  Widget _buildTopCandidate(
    Candidate candidate,
    Color color,
    CrossAxisAlignment crossAlignment,
    TextAlign textAlign,
  ) {
    return Expanded(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(candidate.imageUrl, fit: BoxFit.cover),
          Container(color: color.withOpacity(0.7)),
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
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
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
