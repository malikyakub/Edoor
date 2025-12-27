import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../utils/logger.dart';

class AuthResponse<T> {
  final T? data;
  final String? err;

  AuthResponse({this.data, this.err});

  bool get hasError => err != null;
  bool get isSuccess => !hasError && data != null;
}

class ProfilesProvider {
  final SupabaseClient _client = SupabaseService.client;
  static String? _batchColumnName; // Cache the correct column name

  // Get all profiles
  Future<AuthResponse<List<Map<String, dynamic>>>> getAllProfiles() async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      return AuthResponse<List<Map<String, dynamic>>>(
        data: List<Map<String, dynamic>>.from(response),
      );
    } catch (e) {
      return AuthResponse<List<Map<String, dynamic>>>(err: e.toString());
    }
  }

  // Get profile by ID
  Future<AuthResponse<Map<String, dynamic>>> getProfileById(String id) async {
    try {
      final response = await _client
          .from('profiles')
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

  // Get profile by user ID
  Future<AuthResponse<Map<String, dynamic>>> getProfileByUserId(
      String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e) {
      return AuthResponse<Map<String, dynamic>>(err: e.toString());
    }
  }

  // Get current user's profile
  Future<AuthResponse<Map<String, dynamic>>> getCurrentProfile() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        Logger.warning('getCurrentProfile: No user found', tag: 'ProfilesProvider');
        return AuthResponse<Map<String, dynamic>>(err: 'No user found');
      }

      Logger.info('Fetching profile for user: ${user.id}', tag: 'ProfilesProvider');
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      Logger.success('Profile fetched successfully for user: ${user.id}', tag: 'ProfilesProvider');
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e, stackTrace) {
      Logger.error('Error fetching current profile', tag: 'ProfilesProvider', error: e, stackTrace: stackTrace);
      return AuthResponse<Map<String, dynamic>>(err: e.toString());
    }
  }

  // Create profile (uses upsert to handle existing profiles)
  Future<AuthResponse<Map<String, dynamic>>> createProfile(
      Map<String, dynamic> profileData) async {
    Logger.info('Creating profile for user: ${profileData['id']}', tag: 'ProfilesProvider');
    Logger.debug('Profile data: $profileData', tag: 'ProfilesProvider');
    try {
      // Use upsert (insert or update) to handle case where profile might already exist
      final response = await _client
          .from('profiles')
          .upsert(profileData, onConflict: 'id')
          .select()
          .single();
      Logger.success('Profile created/updated successfully for user: ${profileData['id']}', tag: 'ProfilesProvider');
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e, stackTrace) {
      String errorMessage = e.toString();
      // Try to extract more detailed error from Supabase
      if (e is PostgrestException) {
        errorMessage = '${e.message} (Code: ${e.code})';
        Logger.error(
          'Postgrest error creating profile for user: ${profileData['id']} - $errorMessage',
          tag: 'ProfilesProvider',
          error: e,
          stackTrace: stackTrace,
        );
      } else {
        Logger.error(
          'Error creating profile for user: ${profileData['id']} - $errorMessage',
          tag: 'ProfilesProvider',
          error: e,
          stackTrace: stackTrace,
        );
      }
      return AuthResponse<Map<String, dynamic>>(err: errorMessage);
    }
  }

  // Check which column name exists (batch or year)
  Future<String> _getBatchColumnName() async {
    if (_batchColumnName != null) {
      return _batchColumnName!;
    }

    try {
      // Try 'batch' first
      await _client.from('profiles').select('batch').limit(1);
      _batchColumnName = 'batch';
      Logger.info('Using "batch" column for batch/year field', tag: 'ProfilesProvider');
      return 'batch';
    } catch (e) {
      try {
        // Try 'year' as fallback
        await _client.from('profiles').select('year').limit(1);
        _batchColumnName = 'year';
        Logger.warning('Using "year" column instead of "batch" - consider running migration script', tag: 'ProfilesProvider');
        return 'year';
      } catch (e2) {
        // Neither exists, default to 'batch'
        _batchColumnName = 'batch';
        Logger.warning('Neither "batch" nor "year" column exists, defaulting to "batch"', tag: 'ProfilesProvider');
        return 'batch';
      }
    }
  }

  // Normalize updates to use correct column name
  Future<Map<String, dynamic>> _normalizeUpdates(Map<String, dynamic> updates) async {
    final normalized = Map<String, dynamic>.from(updates);
    
    // If 'batch' is in updates, check which column name to use
    if (normalized.containsKey('batch')) {
      final columnName = await _getBatchColumnName();
      if (columnName == 'year') {
        // Move batch value to year
        normalized['year'] = normalized.remove('batch');
        Logger.debug('Mapped "batch" to "year" column', tag: 'ProfilesProvider');
      }
    }
    
    return normalized;
  }

  // Update profile
  Future<AuthResponse<Map<String, dynamic>>> updateProfile(
      String id, Map<String, dynamic> updates) async {
    Logger.info('Updating profile for user: $id', tag: 'ProfilesProvider');
    Logger.debug('Update data: $updates', tag: 'ProfilesProvider');
    try {
      // Normalize updates to handle batch/year column mismatch
      final normalizedUpdates = await _normalizeUpdates(updates);
      
      // Check if profile exists first
      final existingProfile = await _client
          .from('profiles')
          .select('id')
          .eq('id', id)
          .maybeSingle();
      
      if (existingProfile == null) {
        // Profile doesn't exist, create it with the update data
        Logger.warning('Profile does not exist for user: $id, creating new profile', tag: 'ProfilesProvider');
        final createData = {
          'id': id,
          ...normalizedUpdates,
        };
        final response = await _client
            .from('profiles')
            .insert(createData)
            .select()
            .single();
        Logger.success('Profile created during update for user: $id', tag: 'ProfilesProvider');
        return AuthResponse<Map<String, dynamic>>(
          data: response as Map<String, dynamic>,
        );
      }
      
      // Profile exists, update it
      final response = await _client
          .from('profiles')
          .update({...normalizedUpdates, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', id)
          .select()
          .single();
      Logger.success('Profile updated successfully for user: $id', tag: 'ProfilesProvider');
      return AuthResponse<Map<String, dynamic>>(
        data: response as Map<String, dynamic>,
      );
    } catch (e, stackTrace) {
      String errorMessage = e.toString();
      // Try to extract more detailed error from Supabase
      if (e is PostgrestException) {
        errorMessage = '${e.message} (Code: ${e.code})';
        Logger.error(
          'Postgrest error updating profile for user: $id - $errorMessage',
          tag: 'ProfilesProvider',
          error: e,
          stackTrace: stackTrace,
        );
      } else {
        Logger.error(
          'Error updating profile for user: $id - $errorMessage',
          tag: 'ProfilesProvider',
          error: e,
          stackTrace: stackTrace,
        );
      }
      return AuthResponse<Map<String, dynamic>>(err: errorMessage);
    }
  }

  // Delete profile
  Future<AuthResponse<void>> deleteProfile(String id) async {
    try {
      await _client.from('profiles').delete().eq('id', id);
      return AuthResponse<void>(data: null);
    } catch (e) {
      return AuthResponse<void>(err: e.toString());
    }
  }

  // Search profiles
  Future<AuthResponse<List<Map<String, dynamic>>>> searchProfiles(
      String searchTerm) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .or('full_name.ilike.%$searchTerm%,bio.ilike.%$searchTerm%')
          .order('created_at', ascending: false);
      return AuthResponse<List<Map<String, dynamic>>>(
        data: List<Map<String, dynamic>>.from(response),
      );
    } catch (e) {
      return AuthResponse<List<Map<String, dynamic>>>(err: e.toString());
    }
  }
}

