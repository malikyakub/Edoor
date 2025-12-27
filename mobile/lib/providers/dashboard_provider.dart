import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class AuthResponse<T> {
  final T? data;
  final String? err;

  AuthResponse({this.data, this.err});

  bool get hasError => err != null;
  bool get isSuccess => !hasError && data != null;
}

class DashboardStats {
  final String id;
  final String value;
  final String label;
  final String icon;
  final String color;

  DashboardStats({
    required this.id,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'value': value,
        'label': label,
        'icon': icon,
        'color': color,
      };
}

class DashboardProvider {
  final SupabaseClient _client = SupabaseService.client;

  // Get dashboard statistics
  Future<AuthResponse<List<DashboardStats>>> getDashboardStats() async {
    try {
      // Get total users count
      final usersData = await _client.from('profiles').select('id');
      final usersCount = usersData.length;

      // Get faculties count
      final facultiesData = await _client.from('faculties').select('id');
      final facultiesCount = facultiesData.length;

      // Get departments count
      final departmentsData = await _client.from('departments').select('id');
      final departmentsCount = departmentsData.length;

      // Get candidates count
      final candidatesData = await _client.from('candidates').select('id');
      final candidatesCount = candidatesData.length;

      // Get elections count
      final electionsData = await _client.from('elections').select('id');
      final electionsCount = electionsData.length;

      // Get active live feeds count (handle missing table gracefully)
      int liveFeedsCount = 0;
      try {
        final liveFeedsData = await _client
            .from('live_feeds')
            .select('id')
            .eq('status', 'active');
        liveFeedsCount = liveFeedsData.length;
      } catch (e) {
        // Table might not exist, use 0
        liveFeedsCount = 0;
      }

      // Format numbers
      String formatNumber(int? num) {
        if (num == null || num == 0) return '0';
        if (num >= 1000) {
          return '${(num / 1000).toStringAsFixed(1)}k';
        }
        return num.toString();
      }

      // Build dashboard stats array
      final stats = <DashboardStats>[
        DashboardStats(
          id: 'users',
          value: formatNumber(usersCount),
          label: 'Total Users',
          icon: 'Users',
          color: 'blue',
        ),
        DashboardStats(
          id: 'faculties',
          value: facultiesCount.toString(),
          label: 'Faculties Registered',
          icon: 'Building',
          color: 'purple',
        ),
        DashboardStats(
          id: 'departments',
          value: departmentsCount.toString(),
          label: 'Total Departments',
          icon: 'GraduationCap',
          color: 'teal',
        ),
        DashboardStats(
          id: 'total_candidates',
          value: candidatesCount.toString(),
          label: 'Total Candidates',
          icon: 'User',
          color: 'indigo',
        ),
        DashboardStats(
          id: 'elections',
          value: electionsCount.toString(),
          label: 'Elections Held',
          icon: 'Vote',
          color: 'green',
        ),
        DashboardStats(
          id: 'active_live_feeds',
          value: liveFeedsCount.toString(),
          label: 'Active Live Feeds',
          icon: 'Video',
          color: 'red',
        ),
      ];

      return AuthResponse<List<DashboardStats>>(data: stats);
    } catch (e) {
      return AuthResponse<List<DashboardStats>>(err: e.toString());
    }
  }

  // Get individual stat by ID
  Future<AuthResponse<DashboardStats>> getStatById(String id) async {
    try {
      final response = await getDashboardStats();
      if (response.hasError) {
        return AuthResponse<DashboardStats>(err: response.err);
      }

      final stat = response.data?.firstWhere(
        (s) => s.id == id,
        orElse: () => throw Exception('Stat with id $id not found'),
      );

      return AuthResponse<DashboardStats>(data: stat);
    } catch (e) {
      return AuthResponse<DashboardStats>(err: e.toString());
    }
  }
}

