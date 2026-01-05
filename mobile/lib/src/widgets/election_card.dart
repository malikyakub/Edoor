import 'dart:async';
import 'package:edoor/src/screens/election_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ElectionCard extends StatefulWidget {
  final String name;
  final String imageUrl;
  final DateTime electionDate;
  final bool isExplorePage;
  final int? registration_fee;
  final String? about;
  final String? faculty;
  final String? title;
  final String electionId;

  const ElectionCard({
    Key? key,
    required this.name,
    required this.imageUrl,
    required this.electionDate,
    required this.electionId,
    this.isExplorePage = false,
    this.about,
    this.faculty,
    this.title,
    this.registration_fee,
  }) : super(key: key);

  @override
  _ElectionCardState createState() => _ElectionCardState();
}

class _ElectionCardState extends State<ElectionCard> {
  Timer? _timer;
  late Duration _timeUntilElection;

  @override
  void initState() {
    super.initState();
    _timeUntilElection = widget.electionDate.toLocal().difference(
      DateTime.now(),
    );
    if (!widget.isExplorePage) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    }
  }

  void _updateTime() {
    if (!mounted) {
      _timer?.cancel();
      return;
    }

    final duration = widget.electionDate.toLocal().difference(DateTime.now());
    setState(() {
      _timeUntilElection = duration;
    });

    if (duration.isNegative) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration() {
    if (widget.isExplorePage) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final electionDay = DateTime(
        widget.electionDate.year,
        widget.electionDate.month,
        widget.electionDate.day,
      );

      if (electionDay == today) {
        return 'Today ${DateFormat.Hm().format(widget.electionDate.toLocal())}';
      } else {
        return DateFormat('dd.MM.yyyy').format(widget.electionDate.toLocal());
      }
    } else {
      if (_timeUntilElection.isNegative) {
        return 'Election has passed';
      }

      final days = _timeUntilElection.inDays;
      final hours = _timeUntilElection.inHours % 24;
      final minutes = _timeUntilElection.inMinutes % 60;
      final seconds = _timeUntilElection.inSeconds % 60;

      if (days > 0) {
        return '$days days ${hours}hr';
      } else if (hours > 0) {
        return '$hours hours ${minutes}min';
      } else if (minutes > 0) {
        return '$minutes min ${seconds}sec';
      } else {
        return '$seconds seconds';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ElectionPage(
              imageUrl: widget.imageUrl,
              faculty: widget.faculty ?? "",
              name: widget.name,
              about: widget.about ?? '',
              title: widget.title ?? '',
              registration_fee: widget.registration_fee,
              electionDate: widget.electionDate,
              electionId: widget.electionId,
            ),
          ),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: 16 / 7,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(widget.imageUrl, fit: BoxFit.cover),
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
                      _formatDuration(),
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
      ),
    );
  }
}
