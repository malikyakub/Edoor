import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../src/models/dashboard.dart';
import 'profiles_provider.dart';

class AuthResponse<T> {
  final T? data;
  final String? err;

  AuthResponse({this.data, this.err});

  bool get hasError => err != null;
  bool get isSuccess => !hasError && data != null;
}

class DashboardProvider {
  final SupabaseClient _client = SupabaseService.client;
  final ProfilesProvider _profilesProvider = ProfilesProvider();

  Future<AuthResponse<DashboardData>> getDashboardData() async {
    try {
      // 1. Get current user's profile
      final profileResponse = await _profilesProvider.getCurrentProfile();
      if (profileResponse.hasError || profileResponse.data == null) {
        return AuthResponse(err: 'Failed to get user profile.');
      }
      final userProfile = profileResponse.data!;
      final userFacultyId = userProfile['faculty_id'];
      final userDepartmentId = userProfile['department_id'];

      // 2. Fetch all active and upcoming elections with their allowed faculties and departments
      final now = DateTime.now().toIso8601String();
      var electionsQuery = _client
          .from('elections')
          .select(
            '*, election_allowed_faculties(faculty_id), election_allowed_departments(department_id)',
          )
          .inFilter('status', ['active', 'upcoming']) // Fetch active or upcoming elections
          .order('start_date', ascending: true);

      final electionsResponse = await electionsQuery;

      // 3. Filter elections in code to find eligible ones
      final eligibleElections = electionsResponse.where((election) {
        if (election['is_public'] == true) {
          return true; // Public elections are always eligible
        }

        // For private elections, check if user's faculty and department are in the allowed lists
        final allowedFaculties =
            (election['election_allowed_faculties'] as List)
                .map((e) => e['faculty_id'])
                .toList();
        final allowedDepartments =
            (election['election_allowed_departments'] as List)
                .map((e) => e['department_id'])
                .toList();

        return allowedFaculties.contains(userFacultyId) ||
            allowedDepartments.contains(userDepartmentId);
      }).toList();

      // 4. Fetch candidates for all eligible elections
      List<Map<String, dynamic>> candidates = [];
      if (eligibleElections.isNotEmpty) {
        final electionIds = eligibleElections.map((e) => e['id'] as String).toList();
        final candidatesResponse = await _client
            .from('candidates')
            .select(
              '*, elections!inner(title)',
            ) // Select all candidate fields and the election name
            .inFilter('election_id', electionIds)
            .order('votes', ascending: false);
        candidates = List<Map<String, dynamic>>.from(
          candidatesResponse.map(
            (c) => {
              ...c,
              'election_name':
                  (c['elections'] as Map)['title'], // Extract election name
            },
          ),
        );
      }

      // 5. Fetch all active and upcoming elections
      final allElectionsResponse = await _client
          .from('elections')
          .select()
          .inFilter('status', ['active', 'upcoming']) // Fetch both active and upcoming
          .order('start_date', ascending: true);
      final allElections = List<Map<String, dynamic>>.from(
        allElectionsResponse,
      );

      // 6. Combine data
      final dashboardData = DashboardData(
        candidates: candidates,
        upcomingElections: allElections, // Pass all elections
      );

      return AuthResponse(data: dashboardData);
    } catch (e) {
      return AuthResponse(err: e.toString());
    }
  }
}
