
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ElectionCard extends StatefulWidget {
  final String name;
  final String imageUrl;
  final DateTime electionDate;

  const ElectionCard({
    Key? key,
    required this.name,
    required this.imageUrl,
    required this.electionDate,
  }) : super(key: key);

  @override
  _ElectionCardState createState() => _ElectionCardState();
}

class _ElectionCardState extends State<ElectionCard> {
  late Timer _timer;
  late Duration _timeUntilElection;

  @override
  void initState() {
    super.initState();
    _update_time();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update_time());
  }

  void _update_time() {
    if (mounted) {
      setState(() {
        _timeUntilElection = widget.electionDate.difference(DateTime.now());
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) {
      return "Election has passed";
    }
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    return '$days days $hours hr';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 16 / 6, // smaller height
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              widget.imageUrl,
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDuration(_timeUntilElection),
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

    );
  }
}

