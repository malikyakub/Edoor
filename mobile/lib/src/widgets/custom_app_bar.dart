import '../utils/app_colors.dart';
import 'package:edoor/src/widgets/popover_menu.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:edoor/providers/auth_provider.dart';
import 'package:edoor/providers/profiles_provider.dart';
import 'package:edoor/services/supabase_service.dart';
import 'package:edoor/utils/logger.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppBar({Key? key}) : super(key: key);

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(80.0);
}

class _CustomAppBarState extends State<CustomAppBar> {
  Map<String, dynamic>? _profile;
  bool _isLoading = true;
  String? _facultyName;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profilesProvider = Provider.of<ProfilesProvider>(context, listen: false);
    
    final user = authProvider.user;
    if (user != null) {
      final response = await profilesProvider.getCurrentProfile();
      if (response.isSuccess && response.data != null) {
        _profile = response.data;
        
        // Set loading to false first to show profile data
        setState(() {
          _isLoading = false;
        });
        
        // Load faculty name if faculty_id exists (this will update UI when loaded)
        if (_profile!['faculty_id'] != null) {
          await _loadFacultyName(_profile!['faculty_id']);
        }
      } else {
        // If profile doesn't exist, use user email as fallback
        setState(() {
          _profile = {
            'full_name': user.email?.split('@')[0] ?? 'User',
            'email': user.email ?? '',
          };
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFacultyName(String facultyId) async {
    try {
      Logger.info('Loading faculty name for ID: $facultyId', tag: 'CustomAppBar');
      
      // Query faculty directly by ID for better performance
      final response = await SupabaseService.client
          .from('faculties')
          .select('name')
          .eq('id', facultyId)
          .maybeSingle();
      
      Logger.debug('Faculty query response: $response', tag: 'CustomAppBar');
      
      if (response != null && response['name'] != null) {
        final name = response['name'] as String;
        Logger.success('Faculty name loaded: $name', tag: 'CustomAppBar');
        if (mounted) {
          setState(() {
            _facultyName = name;
          });
        }
      } else {
        Logger.warning('Faculty not found for ID: $facultyId', tag: 'CustomAppBar');
        // Try fallback method
        await _loadFacultyNameFallback(facultyId);
      }
    } catch (e, stackTrace) {
      Logger.error(
        'Error loading faculty name directly: $e',
        tag: 'CustomAppBar',
        error: e,
        stackTrace: stackTrace,
      );
      // If direct query fails, try loading all faculties as fallback
      await _loadFacultyNameFallback(facultyId);
    }
  }

  Future<void> _loadFacultyNameFallback(String facultyId) async {
    try {
      Logger.info('Trying fallback method to load faculty name', tag: 'CustomAppBar');
      final supabaseService = SupabaseService();
      final faculties = await supabaseService.getFaculties();
      Logger.debug('Loaded ${faculties.length} faculties', tag: 'CustomAppBar');
      
      final faculty = faculties.firstWhere(
        (f) => f['id'] == facultyId,
        orElse: () => <String, dynamic>{},
      );
      
      if (faculty.isNotEmpty && faculty['name'] != null && mounted) {
        final name = faculty['name'] as String;
        Logger.success('Faculty name loaded via fallback: $name', tag: 'CustomAppBar');
        setState(() {
          _facultyName = name;
        });
      } else {
        Logger.warning('Faculty not found in fallback method for ID: $facultyId', tag: 'CustomAppBar');
      }
    } catch (e, stackTrace) {
      Logger.error(
        'Error in fallback method to load faculty name: $e',
        tag: 'CustomAppBar',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    
    String displayName = 'User';
    String subtitle = 'Welcome';
    
    if (!_isLoading && _profile != null) {
      displayName = _profile!['full_name'] ?? user?.email?.split('@')[0] ?? 'User';
      
      // Use faculty name if available
      if (_facultyName != null && _facultyName!.isNotEmpty) {
        subtitle = _facultyName!;
      } else if (_profile!['faculty_id'] != null) {
        // Faculty ID exists but name not loaded yet - show email as temporary
        subtitle = user?.email ?? 'Welcome';
      } else {
        subtitle = user?.email ?? 'Welcome';
      }
    } else if (user != null) {
      displayName = user.email?.split('@')[0] ?? 'User';
      subtitle = user.email ?? 'Welcome';
    }

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      centerTitle: false,
      title: Row(
        children: [
          Image.asset(
            'assets/images/transparent-bg-colored-logo.png',
            width: 40,
            height: 40,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                displayName,
                style: GoogleFonts.lato(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.lato(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.black),
          onPressed: () {
            // TODO: Implement search functionality
          },
        ),
        const SizedBox(width: 8),
        // Profile image or default avatar on the right
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: PopoverMenu(
            onSelected: (value) {
              if (value == 'logout') {
                // Handle logout
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                authProvider.signOut();
                // Navigate to the welcoming page
                Navigator.pushReplacementNamed(context, '/welcoming');
              }
            },
            items: [
              const PopupMenuItem(
                value: 'notifications',
                child: Row(
                  children: [
                    Icon(Icons.notifications_outlined),
                    SizedBox(width: 10),
                    Text('Notifications'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.secondary),
                    const SizedBox(width: 10),
                    Text(
                      'Logout',
                      style: TextStyle(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
            ],
            child: _profile != null && _profile!['profile_image_url'] != null
                ? CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(_profile!['profile_image_url']),
                  )
                : CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[300],
                    child: Icon(Icons.person, color: Colors.grey[600], size: 24),
                  ),
          ),
        ),
      ],
    );
  }
}
