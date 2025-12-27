# Custom Hooks

This directory contains custom React hooks that provide a clean interface between the frontend and Supabase database. Each hook returns functions that can be destructured and used throughout the application.

## Pattern

All hooks follow a consistent pattern:

```typescript
const { function1, function2 } = useHookName();

// Each function returns { data, err }
const { data, err } = await function1(params);
```

## Available Hooks

### `useAuth`

Authentication operations.

```typescript
import { useAuth } from "@/lib/hooks";

const { signIn, signOut, getCurrentUser, resetPassword } = useAuth();

// Sign in
const { data, err } = await signIn("email@example.com", "password");
if (err) {
  console.error("Sign in failed:", err);
} else {
  console.log("Signed in:", data);
}

// Get current user
const { data: user, err } = await getCurrentUser();

// Sign out
const { err } = await signOut();
```

**Available functions:**
- `getSession()` - Get current session
- `getCurrentUser()` - Get current user
- `signIn(email, password)` - Sign in with email/password
- `signOut()` - Sign out current user
- `signUp(email, password, metadata?)` - Sign up new user
- `resetPassword(email)` - Send password reset email
- `updatePassword(password)` - Update user password
- `updateUserMetadata(metadata)` - Update user metadata

### `useProfiles`

Profile management operations.

```typescript
import { useProfiles } from "@/lib/hooks";

const { getAllProfiles, getCurrentProfile, updateProfile } = useProfiles();

// Get all profiles
const { data: profiles, err } = await getAllProfiles();

// Get current user's profile
const { data: profile, err } = await getCurrentProfile();

// Update profile
const { data: updatedProfile, err } = await updateProfile(profileId, {
  full_name: "New Name",
  bio: "New bio",
});
```

**Available functions:**
- `getAllProfiles()` - Get all profiles
- `getProfileById(id)` - Get profile by ID
- `getProfileByUserId(userId)` - Get profile by user ID
- `getCurrentProfile()` - Get current user's profile
- `createProfile(profileData)` - Create new profile
- `updateProfile(id, updates)` - Update profile
- `deleteProfile(id)` - Delete profile
- `searchProfiles(searchTerm)` - Search profiles

### `useElections`

Election management operations.

```typescript
import { useElections } from "@/lib/hooks";

const { getAllElections, getUpcomingElections, createElection } = useElections();

// Get upcoming elections
const { data: elections, err } = await getUpcomingElections();

// Create election
const { data: newElection, err } = await createElection({
  title: "Student Council Election",
  date: "2024-12-01",
  description: "Annual student council election",
});
```

**Available functions:**
- `getAllElections()` - Get all elections
- `getElectionById(id)` - Get election by ID
- `getUpcomingElections()` - Get upcoming elections
- `getPastElections()` - Get past elections
- `createElection(electionData)` - Create new election
- `updateElection(id, updates)` - Update election
- `deleteElection(id)` - Delete election

### `useCandidates`

Candidate management operations.

```typescript
import { useCandidates } from "@/lib/hooks";

const { getCandidatesByElectionId, createCandidate } = useCandidates();

// Get candidates for an election
const { data: candidates, err } = await getCandidatesByElectionId(electionId);

// Create candidate
const { data: newCandidate, err } = await createCandidate({
  election_id: electionId,
  name: "John Doe",
  bio: "Candidate bio",
  position: "President",
});
```

**Available functions:**
- `getAllCandidates()` - Get all candidates
- `getCandidateById(id)` - Get candidate by ID
- `getCandidatesByElectionId(electionId)` - Get candidates for an election
- `createCandidate(candidateData)` - Create new candidate
- `updateCandidate(id, updates)` - Update candidate
- `deleteCandidate(id)` - Delete candidate

## Error Handling

All functions return `{ data, err }` format:

```typescript
const { data, err } = await someFunction();

if (err) {
  // Handle error
  console.error("Error:", err.message);
  // Show error to user
} else {
  // Use data
  console.log("Success:", data);
}
```

## React Query Integration

These hooks are designed to work with React Query. You can use them with `useMutation` or `useQuery`:

```typescript
import { useMutation } from "@tanstack/react-query";
import { useAuth } from "@/lib/hooks";

function LoginComponent() {
  const { signIn } = useAuth();
  
  const mutation = useMutation({
    mutationFn: ({ email, password }) => signIn(email, password),
    onSuccess: ({ data }) => {
      console.log("Signed in:", data);
    },
    onError: ({ err }) => {
      console.error("Sign in failed:", err);
    },
  });

  const handleSubmit = (email: string, password: string) => {
    mutation.mutate({ email, password });
  };

  return (
    <button onClick={() => handleSubmit("email@example.com", "password")}>
      Sign In
    </button>
  );
}
```

