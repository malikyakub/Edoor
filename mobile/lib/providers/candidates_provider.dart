import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class AuthResponse<T> {
  final T? data;
  final String? err;

  AuthResponse({this.data, this.err});

  bool get hasError => err != null;
  bool get isSuccess => !hasError && data != null;
}

class CandidatesProvider {
  final SupabaseClient _client = SupabaseService.client;

  // Get all candidates
  Future<AuthResponse<List<Map<String, dynamic>>>> getAllCandidates() async {
    try {
      final response = await _client
          .from('candidates')
          .select()
          .order('created_at', ascending: false);
      return AuthResponse<List<Map<String, dynamic>>>(
        data: List<Map<String, dynamic>>.from(response),
      );
    } catch (e) {
      return AuthResponse<List<Map<String, dynamic>>>(err: e.toString());
    }
  }

  // Get candidate by ID
  Future<AuthResponse<Map<String, dynamic>>> getCandidateById(String id) async {
    try {
      final response = await _client
          .from('candidates')
          .select()
          .eq('id', id)
          .single();
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e) {
      return AuthResponse<Map<String, dynamic>>(err: e.toString());
    }
  }

  // Get candidates by election ID
  Future<AuthResponse<List<Map<String, dynamic>>>> getCandidatesByElectionId(
      String electionId) async {
    try {
      final response = await _client
          .from('candidates')
          .select()
          .eq('election_id', electionId)
          .order('votes', ascending: false);
      return AuthResponse<List<Map<String, dynamic>>>(
        data: List<Map<String, dynamic>>.from(response),
      );
    } catch (e) {
      return AuthResponse<List<Map<String, dynamic>>>(err: e.toString());
    }
  }

  // Create candidate
  Future<AuthResponse<Map<String, dynamic>>> createCandidate(
      Map<String, dynamic> candidateData) async {
    try {
      final response = await _client
          .from('candidates')
          .insert(candidateData)
          .select()
          .single();
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e) {
      return AuthResponse<Map<String, dynamic>>(err: e.toString());
    }
  }

  // Update candidate
  Future<AuthResponse<Map<String, dynamic>>> updateCandidate(
      String id, Map<String, dynamic> updates) async {
    try {
      final response = await _client
          .from('candidates')
          .update({
            ...updates,
            'updated_at': DateTime.now().toIso8601String()
          })
          .eq('id', id)
          .select()
          .single();
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e) {
      return AuthResponse<Map<String, dynamic>>(err: e.toString());
    }
  }

  // Delete candidate
  Future<AuthResponse<void>> deleteCandidate(String id) async {
    try {
      await _client.from('candidates').delete().eq('id', id);
      return AuthResponse<void>(data: null);
    } catch (e) {
      return AuthResponse<void>(err: e.toString());
    }
  }
}

