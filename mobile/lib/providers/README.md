# Mobile App Providers & Hooks

This directory contains Flutter providers and hooks that manage state and data fetching for the mobile application, following a similar pattern to the web app.

## Architecture

- **Providers**: State management using the `provider` package
- **Hooks**: Convenience functions to access providers
- **AuthResponse**: Consistent response format `{data, err}` for all operations

## Available Providers

### AuthProvider (ChangeNotifier)

Manages authentication state and provides auth operations.

```dart
import 'package:edoor/hooks/hooks.dart';

// In a widget
final authProvider = useAuth(context);

// Sign in
final response = await authProvider.signIn('email@example.com', 'password');
if (response.hasError) {
  print('Error: ${response.err}');
} else {
  print('Success: ${response.data}');
}

// Check auth state
if (authProvider.isAuthenticated) {
  // User is logged in
}

// Sign out
await authProvider.signOut();
```

**Available methods:**
- `signIn(email, password)` - Sign in with email/password
- `signUp(email, password, {metadata})` - Sign up new user
- `signOut()` - Sign out current user
- `getCurrentUser()` - Get current user
- `getSession()` - Get current session
- `resetPassword(email)` - Send password reset email
- `updatePassword(password)` - Update user password

### ProfilesProvider

Profile management operations.

```dart
final profilesProvider = useProfiles(context);

// Get all profiles
final response = await profilesProvider.getAllProfiles();
if (response.isSuccess) {
  final profiles = response.data;
}

// Get current user's profile
final profileResponse = await profilesProvider.getCurrentProfile();

// Update profile
final updateResponse = await profilesProvider.updateProfile(
  profileId,
  {'full_name': 'New Name'},
);
```

**Available methods:**
- `getAllProfiles()` - Get all profiles
- `getProfileById(id)` - Get profile by ID
- `getProfileByUserId(userId)` - Get profile by user ID
- `getCurrentProfile()` - Get current user's profile
- `createProfile(profileData)` - Create new profile
- `updateProfile(id, updates)` - Update profile
- `deleteProfile(id)` - Delete profile
- `searchProfiles(searchTerm)` - Search profiles

### ElectionsProvider

Election management operations.

```dart
final electionsProvider = useElections(context);

// Get upcoming elections
final response = await electionsProvider.getUpcomingElections();

// Get election by ID
final election = await electionsProvider.getElectionById(electionId);

// Create election
final createResponse = await electionsProvider.createElection({
  'title': 'Student Council Election',
  'start_date': DateTime.now().toIso8601String(),
  'description': 'Annual election',
});
```

**Available methods:**
- `getAllElections()` - Get all elections
- `getElectionById(id)` - Get election by ID
- `getUpcomingElections()` - Get upcoming elections
- `getPastElections()` - Get past elections
- `createElection(electionData)` - Create new election
- `updateElection(id, updates)` - Update election
- `deleteElection(id)` - Delete election

### CandidatesProvider

Candidate management operations.

```dart
final candidatesProvider = useCandidates(context);

// Get candidates for an election
final response = await candidatesProvider.getCandidatesByElectionId(electionId);

// Create candidate
final createResponse = await candidatesProvider.createCandidate({
  'election_id': electionId,
  'name': 'John Doe',
  'bio': 'Candidate bio',
});
```

**Available methods:**
- `getAllCandidates()` - Get all candidates
- `getCandidateById(id)` - Get candidate by ID
- `getCandidatesByElectionId(electionId)` - Get candidates for an election
- `createCandidate(candidateData)` - Create new candidate
- `updateCandidate(id, updates)` - Update candidate
- `deleteCandidate(id)` - Delete candidate

### DashboardProvider

Dashboard statistics operations.

```dart
final dashboardProvider = useDashboard(context);

// Get dashboard stats
final response = await dashboardProvider.getDashboardStats();
if (response.isSuccess) {
  final stats = response.data;
  // stats is a List<DashboardStats>
}
```

**Available methods:**
- `getDashboardStats()` - Get all dashboard statistics
- `getStatById(id)` - Get specific stat by ID

## Authentication & Auto-Redirect

The app automatically redirects to the login page (`/welcoming`) if no authentication token is found. This is handled by:

1. **AuthProvider**: Checks for existing session on initialization
2. **AuthWrapper**: Wraps protected routes and redirects if not authenticated

Protected routes are automatically wrapped:
```dart
'/': (context) => const AuthWrapper(child: HomePage()),
'/explore': (context) => const AuthWrapper(child: ExplorePage()),
// etc.
```

## Usage Example

```dart
import 'package:edoor/hooks/hooks.dart';
import 'package:flutter/material.dart';

class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = useAuth(context);
    final electionsProvider = useElections(context);

    return FutureBuilder(
      future: electionsProvider.getUpcomingElections(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }

        final response = snapshot.data;
        if (response?.hasError ?? false) {
          return Text('Error: ${response!.err}');
        }

        final elections = response?.data ?? [];
        return ListView.builder(
          itemCount: elections.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(elections[index]['title']),
            );
          },
        );
      },
    );
  }
}
```

## Response Format

All provider methods return `AuthResponse<T>`:

```dart
class AuthResponse<T> {
  final T? data;
  final String? err;
  
  bool get hasError => err != null;
  bool get isSuccess => !hasError && data != null;
}
```

Always check `hasError` or `isSuccess` before using `data`.

