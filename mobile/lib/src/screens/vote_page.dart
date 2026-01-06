import 'package:edoor/src/screens/home_page.dart';
import 'package:flutter/material.dart';
import 'package:edoor/services/supabase_service.dart';
import 'package:edoor/src/utils/app_colors.dart';
import 'package:edoor/src/widgets/custom_app_bar.dart'; // Import CustomAppBar
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // Import FontAwesome

class VotePage extends StatefulWidget {
  @override
  _VotePageState createState() => _VotePageState();
}

class _VotePageState extends State<VotePage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _elections = [];
  Map<String, List<Map<String, dynamic>>> _candidates = {};
  Map<String, String> _selectedCandidates = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final elections = ModalRoute.of(context)?.settings.arguments as List<Map<String, dynamic>>?;
    if (elections != null) {
      _elections = elections;
      _loadCandidates();
    }
  }

  Future<void> _loadCandidates() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      Map<String, List<Map<String, dynamic>>> candidatesMap = {};
      for (var election in _elections) {
        final electionId = election['id'] as String;
        final candidates = await SupabaseService().getCandidatesOnce(electionId);
        candidatesMap[electionId] = candidates;
      }
      if (mounted) {
        setState(() {
          _candidates = candidatesMap;
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onCandidateSelected(String electionId, String candidateId) {
    setState(() {
      _selectedCandidates[electionId] = candidateId;
    });
  }

    void _submitVotes() {

      _showConfirmationDialog();

    }

  

      void _showConfirmationDialog() {

  

        List<Widget> candidateWidgets = [];

  

        _selectedCandidates.forEach((electionId, candidateId) {

  

          final candidate = _candidates[electionId]?.firstWhere((c) => c['id'] == candidateId);

  

          if (candidate != null) {

  

            candidateWidgets.add(

  

              Padding(

  

                padding: const EdgeInsets.symmetric(vertical: 8.0),

  

                child: Row(

  

                  children: [

  

                    Container(

  

                      width: 40,

  

                      height: 40,

  

                      color: Colors.grey[300],

  

                      child: candidate['image_url'] != null

  

                          ? Image.network(candidate['image_url'], fit: BoxFit.cover)

  

                          : Icon(Icons.person, size: 30, color: Colors.grey[600]),

  

                    ),

  

                    SizedBox(width: 16),

  

                    Expanded(child: Text(candidate['name'])),

  

                  ],

  

                ),

  

              ),

  

            );

  

          }

  

        });

  

    

  

        showDialog(

  

          context: context,

  

          builder: (BuildContext context) {

  

            return Dialog(

  

              shape: RoundedRectangleBorder(

  

                borderRadius: BorderRadius.circular(12.0),

  

              ),

  

              child: Container(

  

                width: MediaQuery.of(context).size.width * 0.8, // Wider dialog

  

                padding: const EdgeInsets.all(20.0),

  

                child: Column(

  

                  mainAxisSize: MainAxisSize.min,

  

                  children: [

  

                    Text(

  

                      'Please confirm that you voted for',

  

                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),

  

                    ),

  

                    SizedBox(height: 16),

  

                    ...candidateWidgets,

  

                    SizedBox(height: 24),

  

                    Row(

  

                      mainAxisAlignment: MainAxisAlignment.end,

  

                      children: [

  

                        TextButton(

  

                          child: Text('Cancel'),

  

                          onPressed: () {

  

                            Navigator.of(context).pop();

  

                          },

  

                        ),

  

                        SizedBox(width: 8),

  

                        ElevatedButton(

  

                          child: Text('Confirm'),

  

                                                    onPressed: () async {

  

                                                      try {

  

                                                        for (var entry in _selectedCandidates.entries) {

  

                                                          await SupabaseService().castVote(

  

                                                            electionId: entry.key,

  

                                                            candidateId: entry.value,

  

                                                          );

  

                                                        }

  

                                                        Navigator.of(context).pop(); // Close the dialog

                                                        final firstElectionId = _elections.isNotEmpty ? _elections.first['id'] as String? : null;


                                                        Navigator.pushAndRemoveUntil(

                                                          context,

                                                          MaterialPageRoute(builder: (context) => HomePage(initialIndex: 2, liveFeedElectionId: firstElectionId)),

                                                          (Route<dynamic> route) => false,

                                                        );

  

                                                        ScaffoldMessenger.of(context).showSnackBar(

  

                                                          SnackBar(

  

                                                            content: Text('Votes submitted successfully!'),

  

                                                            backgroundColor: Colors.green,

  

                                                          ),

  

                                                        );

  

                                                      } catch (e) {

  

                                                        Navigator.of(context).pop(); // Close the dialog

  

                                                        ScaffoldMessenger.of(context).showSnackBar(

  

                                                          SnackBar(

  

                                                            content: Text('Error submitting votes: $e'),

  

                                                            backgroundColor: Colors.red,

  

                                                          ),

  

                                                        );

  

                                                      }

  

                                                    },

  

                          style: ElevatedButton.styleFrom(

  

                            backgroundColor: AppColors.primary,

  

                            foregroundColor: Colors.white,

  

                          ),

  

                        ),

  

                      ],

  

                    ),

  

                  ],

  

                ),

  

              ),

  

            );

  

          },

  

        );

  

      }

  

    @override

    Widget build(BuildContext context) {

      return Scaffold(

        appBar: CustomAppBar(), // Using CustomAppBar

        body: _isLoading

            ? Center(child: CircularProgressIndicator())

            : ListView.builder(

                itemCount: _elections.length + 1, // +1 for the submit button

                itemBuilder: (context, index) {

                  if (index == _elections.length) {

                    return Padding(

                      padding: const EdgeInsets.all(16.0),

                      child: ElevatedButton(

                        onPressed: _submitVotes,

                        child: Text('Submit'),

                        style: ElevatedButton.styleFrom(

                          backgroundColor: AppColors.primary,

                          foregroundColor: Colors.white, // White text color

                          padding: EdgeInsets.symmetric(vertical: 16),

                          shape: RoundedRectangleBorder(

                            borderRadius: BorderRadius.circular(8), // Less corner radius

                          ),

                        ),

                      ),

                    );

                  }

  

                  final election = _elections[index];

                  final electionId = election['id'] as String;

                  final electionCandidates = _candidates[electionId] ?? [];

  

                  return Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Padding(

                        padding: const EdgeInsets.all(16.0),

                        child: Text(

                          election['name'],

                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),

                        ),

                      ),

                      ListView.builder(

                        shrinkWrap: true,

                        physics: NeverScrollableScrollPhysics(),

                        itemCount: electionCandidates.length,

                        itemBuilder: (context, candidateIndex) {

                          final candidate = electionCandidates[candidateIndex];

                          final candidateId = candidate['id'] as String;

                          final isSelected = _selectedCandidates[electionId] == candidateId;

  

                          return GestureDetector(

                            onTap: () => _onCandidateSelected(electionId, candidateId),

                            child: Card(

                              color: Colors.white, // Card color is now white for outlined effect

                              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),

                              shape: RoundedRectangleBorder(

                                borderRadius: BorderRadius.circular(8.0), // Less corner radius

                                side: isSelected

                                    ? BorderSide(color: Color(0xFF26CCC2), width: 2) // Selected border

                                    : BorderSide(color: Colors.grey[300]!, width: 1), // Default outline

                              ),

                              child: Padding(

                                padding: const EdgeInsets.all(12.0),

                                child: Row(

                                  children: [

                                    Container(

                                      width: 60,

                                      height: 60,

                                      color: Colors.grey[300],

                                      child: candidate['image_url'] != null

                                          ? Image.network(candidate['image_url'], fit: BoxFit.cover)

                                          : Icon(Icons.person, size: 40, color: Colors.grey[600]),

                                    ),

                                    SizedBox(width: 16),

                                    Expanded(

                                      child: Column(

                                        crossAxisAlignment: CrossAxisAlignment.start,

                                        children: [

                                          Text(candidate['name'], style: TextStyle(fontWeight: FontWeight.bold)),

                                          Text(candidate['faculty'] ?? '', style: TextStyle(color: Colors.grey[600])),

                                        ],

                                      ),

                                    ),

                                    SizedBox(width: 16),

                                    Icon(

                                      isSelected

                                          ? FontAwesomeIcons.solidSquareCheck

                                          : FontAwesomeIcons.square,

                                      color: Color(0xFF26CCC2), // Icons color

                                      size: 24,

                                    ),

                                  ],

                                ),

                              ),

                            ),

                          );

                        },

                      ),

                    ],

                  );

                },

              ),

      );

    }

  }

  