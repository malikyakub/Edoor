import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class AuthResponse<T> {
  final T? data;
  final String? err;

  AuthResponse({this.data, this.err});

  bool get hasError => err != null;
  bool get isSuccess => !hasError && data != null;
}

class ElectionsProvider {
  final SupabaseClient _client = SupabaseService.client;

  // Get all elections
  Future<AuthResponse<List<Map<String, dynamic>>>> getAllElections() async {
    try {
      final response = await _client
          .from('elections')
          .select()
          .order('start_date', ascending: false);
      return AuthResponse<List<Map<String, dynamic>>>(
        data: List<Map<String, dynamic>>.from(response),
      );
    } catch (e) {
      return AuthResponse<List<Map<String, dynamic>>>(err: e.toString());
    }
  }

  // Get election by ID
  Future<AuthResponse<Map<String, dynamic>>> getElectionById(String id) async {
    try {
      final response = await _client
          .from('elections')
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

  // Get upcoming elections
  Future<AuthResponse<List<Map<String, dynamic>>>> getUpcomingElections() async {
    try {
      final now = DateTime.now().toIso8601String();
      final response = await _client
          .from('elections')
          .select()
          .gte('start_date', now)
          .order('start_date', ascending: true);
      return AuthResponse<List<Map<String, dynamic>>>(
        data: List<Map<String, dynamic>>.from(response),
      );
    } catch (e) {
      return AuthResponse<List<Map<String, dynamic>>>(err: e.toString());
    }
  }

  // Get past elections
  Future<AuthResponse<List<Map<String, dynamic>>>> getPastElections() async {
    try {
      final now = DateTime.now().toIso8601String();
      final response = await _client
          .from('elections')
          .select()
          .lt('start_date', now)
          .order('start_date', ascending: false);
      return AuthResponse<List<Map<String, dynamic>>>(
        data: List<Map<String, dynamic>>.from(response),
      );
    } catch (e) {
      return AuthResponse<List<Map<String, dynamic>>>(err: e.toString());
    }
  }

  // Create election
  Future<AuthResponse<Map<String, dynamic>>> createElection(
      Map<String, dynamic> electionData) async {
    try {
      final response = await _client
          .from('elections')
          .insert(electionData)
          .select()
          .single();
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e) {
      return AuthResponse<Map<String, dynamic>>(err: e.toString());
    }
  }

  // Update election
  Future<AuthResponse<Map<String, dynamic>>> updateElection(
      String id, Map<String, dynamic> updates) async {
    try {
      final response = await _client
          .from('elections')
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

  // Delete election
  Future<AuthResponse<void>> deleteElection(String id) async {
    try {
      await _client.from('elections').delete().eq('id', id);
      return AuthResponse<void>(data: null);
    } catch (e) {
      return AuthResponse<void>(err: e.toString());
    }
  }
}

