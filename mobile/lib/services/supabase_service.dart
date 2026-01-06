import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class SupabaseService {
  static SupabaseClient? _client;

  static SupabaseClient get client {
    _client ??= Supabase.instance.client;
    return _client!;
  }

  // Initialize Supabase (call this in main.dart)
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  // Authentication methods
  Future<AuthResponse> signInWithEmail(String email, String password) {
    return client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUpWithEmail(String email, String password) {
    return client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() {
    return client.auth.signOut();
  }

  User? getCurrentUser() {
    return client.auth.currentUser;
  }

  Stream<AuthState> get authStateChanges {
    return client.auth.onAuthStateChange;
  }

  // Check if a user exists in the profiles table
  static Future<bool> doesUserExist(String userId) async {
    try {
      final response = await client
          .from('profiles')
          .select('id')
          .eq('id', userId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      // Log the error or handle it as needed
      print('Error checking if user exists: $e');
      return false;
    }
  }

  // Get email for a student ID
  static Future<String?> getEmailForStudentId(String studentId) async {
    try {
      final response = await client
          .rpc('get_email_for_student_id', params: {'student_id_param': studentId});

      if (response != null) {
        return response as String;
      }
      return null;
    } catch (e) {
      // Log the error or handle it as needed
      print('Error getting email for student ID: $e');
      return null;
    }
  }

  // Elections
  Stream<List<Map<String, dynamic>>> getElections() {
    return client
        .from('elections')
        .stream(primaryKey: ['id'])
        .order('start_date', ascending: false)
        .map((data) => data as List<Map<String, dynamic>>);
  }

  Future<List<Map<String, dynamic>>> getElectionsOnce() async {
    final response = await client
        .from('elections')
        .select()
        .order('start_date', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>?> getElection(String id) async {
    final response = await client
        .from('elections')
        .select()
        .eq('id', id)
        .single();
    return response as Map<String, dynamic>?;
  }

  // Candidates
  Stream<List<Map<String, dynamic>>> getCandidates(String electionId) {
    return client
        .from('candidates')
        .stream(primaryKey: ['id'])
        .eq('election_id', electionId)
        .order('votes', ascending: false)
        .map((data) => data as List<Map<String, dynamic>>);
  }

  Future<List<Map<String, dynamic>>> getCandidatesOnce(String electionId) async {
    final response = await client
        .from('candidates')
        .select()
        .eq('election_id', electionId)
        .order('votes', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  // Votes
  Future<void> castVote({
    required String electionId,
    required String candidateId,
  }) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Check if already voted
    final existingVote = await client
        .from('votes')
        .select()
        .eq('user_id', userId)
        .eq('election_id', electionId)
        .maybeSingle();

    if (existingVote != null) {
      throw Exception('User has already voted in this election');
    }

    // Insert vote
    await client.from('votes').insert({
      'user_id': userId,
      'election_id': electionId,
      'candidate_id': candidateId,
    });

    // Update candidate vote count using RPC function
    await client.rpc('increment_candidate_votes', params: {
      'candidate_id_param': candidateId,
    });
  }

  Future<bool> hasUserVoted(String electionId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await client
        .from('votes')
        .select()
        .eq('user_id', userId)
        .eq('election_id', electionId)
        .maybeSingle();

    return response != null;
  }

  // Comments
  Stream<List<Map<String, dynamic>>> getComments(String candidateId) {
    return client
        .from('comments')
        .stream(primaryKey: ['id'])
        .eq('candidate_id', candidateId)
        .order('created_at', ascending: false)
        .map((data) {
          final comments = data as List<Map<String, dynamic>>;
          return comments.where((comment) => comment['is_deleted'] != true).toList();
        });
  }

  Future<void> createComment({
    required String candidateId,
    required String comment,
  }) async {
    final user = client.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final profile = await client
        .from('profiles')
        .select('display_name, profile_image_url')
        .eq('id', user.id)
        .single();

    await client.from('comments').insert({
      'candidate_id': candidateId,
      'user_id': user.id,
      'user_name': profile['display_name'] ?? user.email ?? 'Anonymous',
      'user_avatar_url': profile['profile_image_url'],
      'comment': comment,
    });
  }

  // Storage
  Future<String> uploadImage(String bucket, String path, List<int> fileBytes) async {
    await client.storage.from(bucket).uploadBinary(
      path,
      Uint8List.fromList(fileBytes),
      fileOptions: const FileOptions(
        cacheControl: '3600',
        upsert: false,
      ),
    );

    final publicUrl = client.storage.from(bucket).getPublicUrl(path);
    return publicUrl;
  }

  // Upload profile image to user_profiles bucket
  // Path format: user_id/profile_uploaded_date.png
  Future<String> uploadProfileImage(String userId, List<int> fileBytes, String fileExtension) async {
    const bucketName = 'user_profiles';
    
    // Generate path: user_id/profile_uploaded_date.png
    final now = DateTime.now();
    final dateStr = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
    final path = '$userId/profile_$dateStr.$fileExtension';
    
    try {
      // Try to upload - this will create the bucket if it doesn't exist (if permissions allow)
      await client.storage.from(bucketName).uploadBinary(
        path,
        Uint8List.fromList(fileBytes),
        fileOptions: const FileOptions(
          cacheControl: '3600',
          upsert: true, // Allow overwriting if same path
        ),
      );

      // Get public URL
      final publicUrl = client.storage.from(bucketName).getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      // If bucket doesn't exist, we'll need to create it via Supabase dashboard
      // For now, throw the error so the caller can handle it
      throw Exception('Failed to upload profile image. Make sure the "user_profiles" bucket exists in Supabase Storage. Error: $e');
    }
  }

  /// Calls the database function to update election statuses.
  static Future<void> updateElectionStatuses() async {
    try {
      await client.rpc('update_election_statuses');
    } catch (e) {
      print('Error calling update_election_statuses RPC: $e');
      // Handle the error as needed, e.g., log it more thoroughly
    }
  }

  /// Gets the active elections a user is allowed to vote in.
  static Future<List<Map<String, dynamic>>> getActiveAllowedElections(String userId) async {
    try {
      final response = await client.rpc(
        'get_active_allowed_elections',
        params: {'p_user_id': userId},
      );
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error calling get_active_allowed_elections RPC: $e');
      return [];
    }
  }

  // Faculties and Departments
  Future<List<Map<String, dynamic>>> getFaculties() async {
    final response = await client
        .from('faculties')
        .select()
        .order('name', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> getDepartments(String? facultyId) async {
    final query = client.from('departments').select();
    if (facultyId != null) {
      query.eq('faculty_id', facultyId);
    }
    final response = await query.order('name', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  /// Seeds the database with faculties and departments from the JSON file
  /// This method should be called once to populate the database
  Future<void> seedFacultiesAndDepartments() async {
    try {
      // Load JSON data
      final String jsonString = await rootBundle.loadString('assets/data/faculties.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> faculties = jsonData['faculties'] as List<dynamic>;

      // Insert each faculty and its departments
      for (final facultyData in faculties) {
        final String facultyName = facultyData['name'] as String;
        final List<dynamic> departments = facultyData['departments'] as List<dynamic>;

        // Check if faculty already exists
        final existingFaculty = await client
            .from('faculties')
            .select()
            .eq('name', facultyName)
            .maybeSingle();

        String facultyId;
        if (existingFaculty != null) {
          facultyId = existingFaculty['id'] as String;
        } else {
          // Insert faculty
          final facultyResponse = await client.from('faculties').insert({
            'name': facultyName,
          }).select().single();
          facultyId = facultyResponse['id'] as String;
        }

        // Insert departments for this faculty
        for (final departmentName in departments) {
          // Check if department already exists for this faculty
          final existingDepartment = await client
              .from('departments')
              .select()
              .eq('faculty_id', facultyId)
              .eq('name', departmentName as String)
              .maybeSingle();

          if (existingDepartment == null) {
            await client.from('departments').insert({
              'name': departmentName,
              'faculty_id': facultyId,
            });
          }
        }
      }
    } catch (e) {
      throw Exception('Failed to seed faculties and departments: $e');
    }
  }
}

