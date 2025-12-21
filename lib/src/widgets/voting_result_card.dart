import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;

class VotingResultCard extends StatelessWidget {
  final String name;
  final String faculty;
  final String imageUrl;
  final int votes;
  final double percentage;
  final Color? color;

  const VotingResultCard({
    Key? key,
    required this.name,
    required this.faculty,
    required this.imageUrl,
    required this.votes,
    required this.percentage,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final formattedVotes = NumberFormat.decimalPattern().format(votes);
    final barColor = color ?? const Color(0xFF4F6D7A);

    final showTextInsideBar = percentage >= 25;
    final imageInsideBar = percentage > 15;

    return Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox(
        height: 56,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            /// Gray background bar
            Container(
              height: 56,
              color: Colors.grey.shade300,
            ),

            /// Foreground animated bar
            AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              widthFactor: percentage / 100,
              alignment: Alignment.centerLeft,
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 2),
                color: barColor,
                child: Row(
                  children: [
                    /// Image INSIDE bar (when percentage > 15)
                    if (imageInsideBar)
                      _CandidateImage(
                        imageUrl: imageUrl,
                        insideBar: true,
                      ),

                    if (showTextInsideBar)
                      Expanded(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 250),
                          opacity: showTextInsideBar ? 1 : 0,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: imageInsideBar ? 4 : 0, // attach image to left
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  faculty,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            /// Candidate image OUTSIDE bar (right side, percentage <= 15)
            if (!imageInsideBar)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Row(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          faculty,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    _CandidateImage(
                      imageUrl: imageUrl,
                      insideBar: false,
                    ),
                  ],
                ),
              ),

            /// Rotated percentage just in front of moving bar
            Positioned(
              left: (percentage / 100) * (MediaQuery.of(context).size.width - 32) + 4,
              top: 0,
              bottom: 0,
              child: Center(
                child: Transform.rotate(
                  angle: -math.pi / 2,
                  child: Text(
                    '${formattedVotes.toString()} V',
                    // '${percentage.toStringAsFixed(1)}%',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: barColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Candidate image widget
class _CandidateImage extends StatelessWidget {
  final String imageUrl;
  final bool insideBar;

  const _CandidateImage({
    required this.imageUrl,
    this.insideBar = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      margin: EdgeInsets.only(right: insideBar ? 0 : 8), //trace this
      decoration: BoxDecoration(
        border: Border.all(
          color: insideBar ? Colors.white : Colors.grey.shade400,
          width: 0.1,
        ),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
