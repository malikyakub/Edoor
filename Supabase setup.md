# Supabase Backend Setup Guide for edoor

This guide covers all the steps necessary to integrate Supabase as the backend for the edoor e-voting application, including both external Supabase Dashboard setup and internal codebase configuration.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Supabase Dashboard Setup (External Steps)](#supabase-dashboard-setup-external-steps)
3. [Codebase Configuration (Internal Steps)](#codebase-configuration-internal-steps)
4. [Database Schema & Relations](#database-schema--relations)
5. [Row Level Security (RLS) Policies](#row-level-security-rls-policies)
6. [Authentication Setup](#authentication-setup)
7. [Storage Setup](#storage-setup)
8. [Testing & Verification](#testing--verification)

---

## Prerequisites

- A GitHub account (for Supabase sign-up)
- Node.js and npm/yarn installed (for web app)
- Flutter SDK installed (for mobile app)
- PostgreSQL knowledge (helpful but not required)

---

## Supabase Dashboard Setup (External Steps)

### Step 1: Create Supabase Project

1. Go to [Supabase Dashboard](https://supabase.com/dashboard)
2. Sign up or log in with your GitHub account
3. Click **"New Project"**
4. Fill in project details:
   - **Name**: `edoor` (or your preferred name)
   - **Database Password**: Create a strong password (save this securely!)
   - **Region**: Select the region closest to your users (e.g., `US East (North Virginia)`, `EU West (Ireland)`)
   - **Pricing Plan**: Start with **Free** tier (includes 500MB database, 1GB file storage, 2GB bandwidth)
5. Click **"Create new project"**
6. Wait 2-3 minutes for project provisioning

### Step 2: Get API Keys and Configuration

1. Once your project is ready, go to **Project Settings** (gear icon in left sidebar)
2. Navigate to **API** section
3. You'll find:
   - **Project URL**: `https://your-project-ref.supabase.co`
   - **anon/public key**: Public key for client-side access
   - **service_role key**: Secret key for server-side access (keep this secure!)
4. Copy these values - you'll need them for configuration

### Step 3: Enable Authentication Providers

1. Navigate to **Authentication** → **Providers** in the left sidebar
2. Enable the following providers:
   - **Email** (enabled by default)
     - Configure email templates if needed
     - Set up email confirmation (recommended for production)
   - **Google** (optional, recommended)
     - Click "Enable Google provider"
     - Add OAuth credentials from Google Cloud Console
   - **Phone** (optional, for SMS verification)
     - Requires Twilio or similar SMS provider setup

### Step 4: Set Up Storage

1. Navigate to **Storage** in the left sidebar
2. Storage is automatically enabled - no additional setup needed
3. We'll create buckets and set up policies later in the guide

---

## Codebase Configuration (Internal Steps)

### Step 1: Install Supabase Dependencies

#### For Web Application (Next.js)

```bash
cd web
npm install @supabase/supabase-js
# or
yarn add @supabase/supabase-js
```

#### For Mobile Application (Flutter)

```bash
cd mobile
flutter pub add supabase_flutter
```

### Step 2: Configure Supabase in Web App

1. Create Supabase configuration file:

```bash
cd web
mkdir -p lib/supabase
touch lib/supabase/client.ts
```

2. Add Supabase configuration to `web/lib/supabase/client.ts`:

```typescript
import { createClient } from "@supabase/supabase-js";

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!;
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  auth: {
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: true,
  },
});
```

3. Create `.env.local` file in `web/` directory:

```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key_here
```

4. Add `.env.local` to `.gitignore` (if not already present)

### Step 3: Configure Supabase in Mobile App

1. **Initialize Supabase in Flutter:**
   - Update `mobile/lib/main.dart`:

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  runApp(const MyApp());
}
```

2. **For better security, use environment variables:**
   - Create `mobile/lib/config/supabase_config.dart`:

```dart
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project-ref.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your_anon_key_here',
  );
}
```

- Update `main.dart`:

```dart
await Supabase.initialize(
  url: SupabaseConfig.url,
  anonKey: SupabaseConfig.anonKey,
);
```

3. **For production, use secure storage:**
   - Consider using `flutter_dotenv` package for environment variables
   - Never hardcode keys in production builds

### Step 4: Create Supabase Service Files

#### For Web App

Create `web/lib/services/supabaseService.ts`:

```typescript
import { supabase } from "../supabase/client";

// Types
export interface Election {
  id?: string;
  name: string;
  title: string;
  image_url: string;
  start_date: string; // ISO date string
  end_date: string; // ISO date string
  description: string;
  registration_fee?: number;
  status: "upcoming" | "active" | "completed";
  is_public: boolean; // true = all departments/faculties, false = restricted
  created_by: string;
  total_votes?: number;
  eligible_voters?: number;
  created_at?: string;
  updated_at?: string;
}

export interface Candidate {
  id?: string;
  name: string;
  faculty: string;
  image_url: string;
  about: string;
  election_id: string;
  votes: number;
  status?: "active" | "withdrawn";
  created_at?: string;
}

export interface Vote {
  id?: string;
  user_id: string;
  election_id: string;
  candidate_id: string;
  created_at?: string;
}

export interface Comment {
  id?: string;
  candidate_id: string;
  user_id: string;
  user_name: string;
  user_avatar_url: string;
  comment: string;
  likes: number;
  dislikes: number;
  created_at?: string;
  updated_at?: string;
  is_edited?: boolean;
  is_deleted?: boolean;
}

// Service functions
export const electionService = {
  getAll: async () => {
    const { data, error } = await supabase
      .from("elections")
      .select("*")
      .order("start_date", { ascending: false });

    if (error) throw error;
    return data;
  },

  getById: async (id: string) => {
    const { data, error } = await supabase
      .from("elections")
      .select("*")
      .eq("id", id)
      .single();

    if (error) throw error;
    return data;
  },

  getActive: async () => {
    const { data, error } = await supabase
      .from("elections")
      .select("*")
      .eq("status", "active")
      .order("start_date", { ascending: false });

    if (error) throw error;
    return data;
  },

  create: async (
    election: Omit<Election, "id" | "created_at" | "updated_at">
  ) => {
    const { data, error } = await supabase
      .from("elections")
      .insert(election)
      .select()
      .single();

    if (error) throw error;
    return data;
  },

  update: async (id: string, updates: Partial<Election>) => {
    const { data, error } = await supabase
      .from("elections")
      .update({ ...updates, updated_at: new Date().toISOString() })
      .eq("id", id)
      .select()
      .single();

    if (error) throw error;
    return data;
  },

  delete: async (id: string) => {
    const { error } = await supabase.from("elections").delete().eq("id", id);

    if (error) throw error;
  },
};

export const candidateService = {
  getByElection: async (electionId: string) => {
    const { data, error } = await supabase
      .from("candidates")
      .select("*")
      .eq("election_id", electionId)
      .order("votes", { ascending: false });

    if (error) throw error;
    return data;
  },

  create: async (candidate: Omit<Candidate, "id" | "created_at">) => {
    const { data, error } = await supabase
      .from("candidates")
      .insert({ ...candidate, votes: 0 })
      .select()
      .single();

    if (error) throw error;
    return data;
  },

  update: async (id: string, updates: Partial<Candidate>) => {
    const { data, error } = await supabase
      .from("candidates")
      .update(updates)
      .eq("id", id)
      .select()
      .single();

    if (error) throw error;
    return data;
  },
};

export const voteService = {
  castVote: async (vote: Omit<Vote, "id" | "created_at">) => {
    // Check if user already voted (using RLS and database constraints)
    const { data: existingVote, error: checkError } = await supabase
      .from("votes")
      .select("id")
      .eq("user_id", vote.user_id)
      .eq("election_id", vote.election_id)
      .single();

    if (existingVote) {
      throw new Error("User has already voted in this election");
    }

    // Use a transaction-like approach with RPC function (recommended)
    // Or insert vote and update candidate count separately
    const { data, error } = await supabase
      .from("votes")
      .insert(vote)
      .select()
      .single();

    if (error) throw error;

    // Update candidate vote count
    const { error: updateError } = await supabase.rpc(
      "increment_candidate_votes",
      {
        candidate_id: vote.candidate_id,
      }
    );

    if (updateError) throw updateError;

    return data;
  },

  hasUserVoted: async (userId: string, electionId: string) => {
    const { data, error } = await supabase
      .from("votes")
      .select("id")
      .eq("user_id", userId)
      .eq("election_id", electionId)
      .maybeSingle();

    if (error) throw error;
    return data !== null;
  },

  getUserVote: async (userId: string, electionId: string) => {
    const { data, error } = await supabase
      .from("votes")
      .select("*")
      .eq("user_id", userId)
      .eq("election_id", electionId)
      .maybeSingle();

    if (error) throw error;
    return data;
  },
};

export const commentService = {
  getByCandidate: async (candidateId: string) => {
    const { data, error } = await supabase
      .from("comments")
      .select("*")
      .eq("candidate_id", candidateId)
      .eq("is_deleted", false)
      .order("created_at", { ascending: false });

    if (error) throw error;
    return data;
  },

  create: async (
    comment: Omit<
      Comment,
      "id" | "created_at" | "updated_at" | "is_edited" | "is_deleted"
    >
  ) => {
    const { data, error } = await supabase
      .from("comments")
      .insert({
        ...comment,
        likes: 0,
        dislikes: 0,
        is_edited: false,
        is_deleted: false,
      })
      .select()
      .single();

    if (error) throw error;
    return data;
  },

  update: async (id: string, updates: Partial<Comment>) => {
    const { data, error } = await supabase
      .from("comments")
      .update({
        ...updates,
        is_edited: true,
        updated_at: new Date().toISOString(),
      })
      .eq("id", id)
      .select()
      .single();

    if (error) throw error;
    return data;
  },

  delete: async (id: string) => {
    const { error } = await supabase
      .from("comments")
      .update({ is_deleted: true, updated_at: new Date().toISOString() })
      .eq("id", id);

    if (error) throw error;
  },
};

export const storageService = {
  uploadImage: async (
    file: File,
    bucket: string,
    path: string
  ): Promise<string> => {
    const fileExt = file.name.split(".").pop();
    const fileName = `${Date.now()}_${Math.random()
      .toString(36)
      .substring(2)}.${fileExt}`;
    const filePath = `${path}/${fileName}`;

    const { data, error } = await supabase.storage
      .from(bucket)
      .upload(filePath, file, {
        cacheControl: "3600",
        upsert: false,
      });

    if (error) throw error;

    const {
      data: { publicUrl },
    } = supabase.storage.from(bucket).getPublicUrl(filePath);

    return publicUrl;
  },

  deleteImage: async (bucket: string, path: string) => {
    const { error } = await supabase.storage.from(bucket).remove([path]);

    if (error) throw error;
  },
};
```

#### For Mobile App

Create `mobile/lib/src/services/supabase_service.dart`:

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Elections
  Stream<List<Map<String, dynamic>>> getElections() {
    return _client
        .from('elections')
        .stream(primaryKey: ['id'])
        .order('start_date', ascending: false)
        .map((data) => data as List<Map<String, dynamic>>);
  }

  Future<List<Map<String, dynamic>>> getElectionsOnce() async {
    final response = await _client
        .from('elections')
        .select()
        .order('start_date', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>?> getElection(String id) async {
    final response = await _client
        .from('elections')
        .select()
        .eq('id', id)
        .single();
    return response as Map<String, dynamic>?;
  }

  // Candidates
  Stream<List<Map<String, dynamic>>> getCandidates(String electionId) {
    return _client
        .from('candidates')
        .stream(primaryKey: ['id'])
        .eq('election_id', electionId)
        .order('votes', ascending: false)
        .map((data) => data as List<Map<String, dynamic>>);
  }

  Future<List<Map<String, dynamic>>> getCandidatesOnce(String electionId) async {
    final response = await _client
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
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Check if already voted
    final existingVote = await _client
        .from('votes')
        .select()
        .eq('user_id', userId)
        .eq('election_id', electionId)
        .maybeSingle();

    if (existingVote != null) {
      throw Exception('User has already voted in this election');
    }

    // Insert vote
    await _client.from('votes').insert({
      'user_id': userId,
      'election_id': electionId,
      'candidate_id': candidateId,
    });

    // Update candidate vote count using RPC function
    await _client.rpc('increment_candidate_votes', params: {
      'candidate_id': candidateId,
    });
  }

  Future<bool> hasUserVoted(String electionId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await _client
        .from('votes')
        .select()
        .eq('user_id', userId)
        .eq('election_id', electionId)
        .maybeSingle();

    return response != null;
  }

  // Authentication
  Future<AuthResponse> signInWithEmail(String email, String password) {
    return _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUpWithEmail(String email, String password) {
    return _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  User? getCurrentUser() => _client.auth.currentUser;

  Future<void> signOut() => _client.auth.signOut();

  // Storage
  Future<String> uploadImage(String bucket, String path, List<int> fileBytes) async {
    await _client.storage.from(bucket).uploadBinary(
      path,
      fileBytes,
      fileOptions: const FileOptions(
        cacheControl: '3600',
        upsert: false,
      ),
    );

    final publicUrl = _client.storage.from(bucket).getPublicUrl(path);
    return publicUrl;
  }
}
```

---

## Database Schema & Relations

Supabase uses PostgreSQL, a relational database. Here's the recommended schema with proper foreign keys and constraints:

### SQL Migration Script

Run this SQL in Supabase Dashboard → SQL Editor:

```sql
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create custom types
CREATE TYPE election_status AS ENUM ('upcoming', 'active', 'completed');
CREATE TYPE candidate_status AS ENUM ('active', 'withdrawn');
CREATE TYPE user_permission AS ENUM ('read', 'write', 'admin');

-- Faculties table (reference data)
CREATE TABLE public.faculties (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Departments table (reference data)
CREATE TABLE public.departments (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  faculty_id UUID REFERENCES public.faculties(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(name, faculty_id)
);

-- Users table (extends Supabase auth.users)
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  display_name TEXT,
  faculty_id UUID REFERENCES public.faculties(id),
  department_id UUID REFERENCES public.departments(id),
  student_id TEXT UNIQUE,
  year INTEGER,
  permission user_permission DEFAULT 'read',
  profile_image_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  last_login TIMESTAMPTZ
);

-- Elections table
CREATE TABLE public.elections (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  title TEXT NOT NULL,
  image_url TEXT,
  start_date TIMESTAMPTZ NOT NULL,
  end_date TIMESTAMPTZ, -- Will be set to start_date + 6 hours by trigger if not provided
  description TEXT,
  registration_fee DECIMAL(10, 2),
  status election_status DEFAULT 'upcoming',
  is_public BOOLEAN DEFAULT true, -- true = all departments/faculties, false = restricted
  created_by UUID REFERENCES public.profiles(id),
  total_votes INTEGER DEFAULT 0,
  eligible_voters INTEGER,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT end_after_start CHECK (end_date > start_date)
);

-- Election allowed faculties (for private elections)
CREATE TABLE public.election_allowed_faculties (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  election_id UUID REFERENCES public.elections(id) ON DELETE CASCADE,
  faculty_id UUID REFERENCES public.faculties(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(election_id, faculty_id)
);

-- Election allowed departments (for private elections)
CREATE TABLE public.election_allowed_departments (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  election_id UUID REFERENCES public.elections(id) ON DELETE CASCADE,
  department_id UUID REFERENCES public.departments(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(election_id, department_id)
);

-- Candidates table
CREATE TABLE public.candidates (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  faculty TEXT NOT NULL,
  image_url TEXT,
  about TEXT,
  election_id UUID REFERENCES public.elections(id) ON DELETE CASCADE,
  votes INTEGER DEFAULT 0,
  status candidate_status DEFAULT 'active',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Votes table
CREATE TABLE public.votes (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  election_id UUID REFERENCES public.elections(id) ON DELETE CASCADE,
  candidate_id UUID REFERENCES public.candidates(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  -- Ensure one vote per user per election
  UNIQUE(user_id, election_id)
);

-- Comments table
CREATE TABLE public.comments (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  candidate_id UUID REFERENCES public.candidates(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  user_name TEXT NOT NULL,
  user_avatar_url TEXT,
  comment TEXT NOT NULL,
  likes INTEGER DEFAULT 0,
  dislikes INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  is_edited BOOLEAN DEFAULT false,
  is_deleted BOOLEAN DEFAULT false
);

-- Comment reactions table (optional, for tracking who liked/disliked)
CREATE TABLE public.comment_reactions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  comment_id UUID REFERENCES public.comments(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  reaction TEXT CHECK (reaction IN ('like', 'dislike')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(comment_id, user_id)
);

-- Election participants table (optional, for tracking registration)
CREATE TABLE public.election_participants (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  election_id UUID REFERENCES public.elections(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  registered_at TIMESTAMPTZ DEFAULT NOW(),
  registration_fee_paid BOOLEAN DEFAULT false,
  payment_reference TEXT,
  UNIQUE(election_id, user_id)
);

-- Create indexes for performance
CREATE INDEX idx_elections_start_date ON public.elections(start_date DESC);
CREATE INDEX idx_elections_end_date ON public.elections(end_date DESC);
CREATE INDEX idx_elections_status ON public.elections(status);
CREATE INDEX idx_elections_is_public ON public.elections(is_public);
CREATE INDEX idx_candidates_election_id ON public.candidates(election_id);
CREATE INDEX idx_candidates_votes ON public.candidates(votes DESC);
CREATE INDEX idx_votes_user_election ON public.votes(user_id, election_id);
CREATE INDEX idx_votes_election_id ON public.votes(election_id);
CREATE INDEX idx_votes_candidate_id ON public.votes(candidate_id);
CREATE INDEX idx_comments_candidate_id ON public.comments(candidate_id);
CREATE INDEX idx_comments_created_at ON public.comments(created_at DESC);
CREATE INDEX idx_profiles_student_id ON public.profiles(student_id);
CREATE INDEX idx_profiles_faculty_id ON public.profiles(faculty_id);
CREATE INDEX idx_profiles_department_id ON public.profiles(department_id);
CREATE INDEX idx_departments_faculty_id ON public.departments(faculty_id);
CREATE INDEX idx_election_allowed_faculties_election ON public.election_allowed_faculties(election_id);
CREATE INDEX idx_election_allowed_departments_election ON public.election_allowed_departments(election_id);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_elections_updated_at BEFORE UPDATE ON public.elections
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_comments_updated_at BEFORE UPDATE ON public.comments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create function to increment candidate votes
CREATE OR REPLACE FUNCTION increment_candidate_votes(candidate_id UUID)
RETURNS void AS $$
BEGIN
  UPDATE public.candidates
  SET votes = votes + 1
  WHERE id = candidate_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create function to get election results
CREATE OR REPLACE FUNCTION get_election_results(election_id UUID)
RETURNS TABLE (
  candidate_id UUID,
  candidate_name TEXT,
  votes INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    c.id,
    c.name,
    c.votes
  FROM public.candidates c
  WHERE c.election_id = get_election_results.election_id
  ORDER BY c.votes DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create function to set default end_date (6 hours after start_date)
CREATE OR REPLACE FUNCTION set_default_election_end_date()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.end_date IS NULL OR NEW.end_date = NEW.start_date THEN
    NEW.end_date := NEW.start_date + INTERVAL '6 hours';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to set default end_date (runs before constraint check)
-- This ensures end_date is always set to start_date + 6 hours if not provided
CREATE TRIGGER set_election_end_date
  BEFORE INSERT OR UPDATE ON public.elections
  FOR EACH ROW
  WHEN (NEW.end_date IS NULL OR NEW.end_date = NEW.start_date)
  EXECUTE FUNCTION set_default_election_end_date();
```

### Relationships Summary

```
faculties (1) ──< (many) departments
faculties (1) ──< (many) profiles
departments (1) ──< (many) profiles
profiles (1) ──< (many) votes
profiles (1) ──< (many) comments
elections (1) ──< (many) candidates
elections (1) ──< (many) votes
elections (1) ──< (many) election_allowed_faculties
elections (1) ──< (many) election_allowed_departments
candidates (1) ──< (many) votes
candidates (1) ──< (many) comments
faculties (1) ──< (many) election_allowed_faculties
departments (1) ──< (many) election_allowed_departments
```

### Data Access Patterns

1. **Get all active elections:**

   ```sql
   SELECT * FROM elections
   WHERE status = 'active'
   ORDER BY start_date DESC;
   ```

2. **Get candidates for an election:**

   ```sql
   SELECT * FROM candidates
   WHERE election_id = $1
   ORDER BY votes DESC;
   ```

3. **Check if user voted:**

   ```sql
   SELECT EXISTS(
     SELECT 1 FROM votes
     WHERE user_id = $1 AND election_id = $2
   );
   ```

4. **Get vote count for candidate:**

   ```sql
   SELECT votes FROM candidates WHERE id = $1;
   -- Or count from votes table:
   SELECT COUNT(*) FROM votes WHERE candidate_id = $1;
   ```

5. **Get comments for candidate:**

   ```sql
   SELECT * FROM comments
   WHERE candidate_id = $1 AND is_deleted = false
   ORDER BY created_at DESC;
   ```

6. **Get elections user can vote in (considering public/private):**

   ```sql
   SELECT e.*
   FROM public.elections e
   WHERE e.status = 'active'
   AND (
     e.is_public = true
     OR EXISTS (
       SELECT 1 FROM public.election_allowed_faculties eaf
       WHERE eaf.election_id = e.id
       AND eaf.faculty_id = (SELECT faculty_id FROM public.profiles WHERE id = $1)
     )
     OR EXISTS (
       SELECT 1 FROM public.election_allowed_departments ead
       WHERE ead.election_id = e.id
       AND ead.department_id = (SELECT department_id FROM public.profiles WHERE id = $1)
     )
   )
   ORDER BY e.start_date DESC;
   ```

7. **Get all departments for a faculty:**
   ```sql
   SELECT * FROM departments
   WHERE faculty_id = $1
   ORDER BY name;
   ```

---

## Election Public/Private Mode

Elections can be configured as either **public** or **private**:

### Public Elections (`is_public = true`)

- All authenticated users from all departments and faculties can vote
- No restrictions on who can participate
- No entries needed in `election_allowed_faculties` or `election_allowed_departments` tables

### Private Elections (`is_public = false`)

- Only users from specific departments and/or faculties can vote
- Add allowed faculties to `election_allowed_faculties` table
- Add allowed departments to `election_allowed_departments` table
- Users can vote if their faculty OR department is in the allowed list

### Example: Creating a Private Election

```sql
-- Create a private election
INSERT INTO public.elections (
  name, title, description, start_date, end_date, is_public, created_by
) VALUES (
  'Faculty Election',
  'Engineering Faculty Representative',
  'Election for engineering faculty representative',
  '2024-01-15 09:00:00+00',
  '2024-01-15 15:00:00+00',
  false, -- Private election
  'user-uuid-here'
) RETURNING id;

-- Add allowed faculty (e.g., Engineering)
INSERT INTO public.election_allowed_faculties (election_id, faculty_id)
VALUES ('election-uuid', 'engineering-faculty-uuid');

-- Or add specific departments
INSERT INTO public.election_allowed_departments (election_id, department_id)
VALUES ('election-uuid', 'computer-science-dept-uuid');
```

### Default Election Duration

When creating an election, if `end_date` is not provided or equals `start_date`, it will automatically be set to 6 hours after `start_date` via a database trigger.

---

## Row Level Security (RLS) Policies

Supabase uses Row Level Security (RLS) policies instead of security rules. Enable RLS and create policies:

### Enable RLS on All Tables

```sql
-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.elections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.candidates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.comment_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.faculties ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.election_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.election_allowed_faculties ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.election_allowed_departments ENABLE ROW LEVEL SECURITY;
```

### Create RLS Policies

```sql
-- Helper function to check if user has admin permission
CREATE OR REPLACE FUNCTION is_admin(user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS(
    SELECT 1 FROM public.profiles
    WHERE id = user_id AND permission = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to check if user has write permission
CREATE OR REPLACE FUNCTION has_write_permission(user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS(
    SELECT 1 FROM public.profiles
    WHERE id = user_id AND permission IN ('write', 'admin')
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to check if user can vote in election
CREATE OR REPLACE FUNCTION can_user_vote_in_election(user_id UUID, election_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
  election_is_public BOOLEAN;
  user_faculty_id UUID;
  user_department_id UUID;
BEGIN
  -- Get election public status
  SELECT is_public INTO election_is_public
  FROM public.elections
  WHERE id = election_id;

  -- If public, all users can vote
  IF election_is_public THEN
    RETURN true;
  END IF;

  -- Get user's faculty and department
  SELECT faculty_id, department_id INTO user_faculty_id, user_department_id
  FROM public.profiles
  WHERE id = user_id;

  -- Check if user's faculty is allowed
  IF user_faculty_id IS NOT NULL AND EXISTS(
    SELECT 1 FROM public.election_allowed_faculties
    WHERE election_id = can_user_vote_in_election.election_id
    AND faculty_id = user_faculty_id
  ) THEN
    RETURN true;
  END IF;

  -- Check if user's department is allowed
  IF user_department_id IS NOT NULL AND EXISTS(
    SELECT 1 FROM public.election_allowed_departments
    WHERE election_id = can_user_vote_in_election.election_id
    AND department_id = user_department_id
  ) THEN
    RETURN true;
  END IF;

  RETURN false;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Profiles policies
CREATE POLICY "Users can view all profiles"
  ON public.profiles FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Users can create their own profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id OR is_admin(auth.uid()));

CREATE POLICY "Admins can update any profile"
  ON public.profiles FOR UPDATE
  USING (is_admin(auth.uid()));

-- Elections policies
CREATE POLICY "Authenticated users can view elections"
  ON public.elections FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can create elections"
  ON public.elections FOR INSERT
  WITH CHECK (is_admin(auth.uid()));

CREATE POLICY "Admins can update elections"
  ON public.elections FOR UPDATE
  USING (is_admin(auth.uid()));

CREATE POLICY "Admins can delete elections"
  ON public.elections FOR DELETE
  USING (is_admin(auth.uid()));

-- Candidates policies
CREATE POLICY "Authenticated users can view candidates"
  ON public.candidates FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can create candidates"
  ON public.candidates FOR INSERT
  WITH CHECK (is_admin(auth.uid()));

CREATE POLICY "Admins can update candidates"
  ON public.candidates FOR UPDATE
  USING (is_admin(auth.uid()));

CREATE POLICY "Admins can delete candidates"
  ON public.candidates FOR DELETE
  USING (is_admin(auth.uid()));

-- Votes policies
CREATE POLICY "Users can view their own votes"
  ON public.votes FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Eligible users can create votes"
  ON public.votes FOR INSERT
  WITH CHECK (
    auth.uid() = user_id
    AND can_user_vote_in_election(auth.uid(), NEW.election_id)
    AND NOT EXISTS (
      SELECT 1 FROM public.votes
      WHERE user_id = auth.uid() AND election_id = NEW.election_id
    )
  );

-- Votes are immutable (no update/delete policies)

-- Comments policies
CREATE POLICY "Authenticated users can view comments"
  ON public.comments FOR SELECT
  USING (auth.role() = 'authenticated' AND is_deleted = false);

CREATE POLICY "Authenticated users can create comments"
  ON public.comments FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own comments"
  ON public.comments FOR UPDATE
  USING (auth.uid() = user_id OR is_admin(auth.uid()));

CREATE POLICY "Users can delete their own comments"
  ON public.comments FOR UPDATE
  USING (auth.uid() = user_id OR is_admin(auth.uid()));

-- Faculties policies
CREATE POLICY "Authenticated users can view faculties"
  ON public.faculties FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage faculties"
  ON public.faculties FOR ALL
  USING (is_admin(auth.uid()));

-- Departments policies
CREATE POLICY "Authenticated users can view departments"
  ON public.departments FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage departments"
  ON public.departments FOR ALL
  USING (is_admin(auth.uid()));

-- Election allowed faculties policies
CREATE POLICY "Authenticated users can view election allowed faculties"
  ON public.election_allowed_faculties FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage election allowed faculties"
  ON public.election_allowed_faculties FOR ALL
  USING (is_admin(auth.uid()));

-- Election allowed departments policies
CREATE POLICY "Authenticated users can view election allowed departments"
  ON public.election_allowed_departments FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage election allowed departments"
  ON public.election_allowed_departments FOR ALL
  USING (is_admin(auth.uid()));
```

---

## Authentication Setup

### Email/Password Authentication

**Web (TypeScript):**

```typescript
import { supabase } from "./lib/supabase/client";

// Sign up
const signUp = async (email: string, password: string) => {
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
  });

  if (error) throw error;

  // Create profile after signup
  if (data.user) {
    await supabase.from("profiles").insert({
      id: data.user.id,
      email: email,
      permission: "read",
    });
  }

  return data;
};

// Sign in
const signIn = async (email: string, password: string) => {
  const { data, error } = await supabase.auth.signInWithPassword({
    email,
    password,
  });

  if (error) throw error;
  return data;
};

// Sign out
const signOut = async () => {
  const { error } = await supabase.auth.signOut();
  if (error) throw error;
};

// Get current user
const getCurrentUser = () => {
  return supabase.auth.getUser();
};
```

**Mobile (Dart):**

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

// Sign up
Future<AuthResponse> signUp(String email, String password) async {
  final response = await supabase.auth.signUp(
    email: email,
    password: password,
  );

  // Create profile
  if (response.user != null) {
    await supabase.from('profiles').insert({
      'id': response.user!.id,
      'email': email,
      'permission': 'read',
    });
  }

  return response;
}

// Sign in
Future<AuthResponse> signIn(String email, String password) async {
  return await supabase.auth.signInWithPassword(
    email: email,
    password: password,
  );
}

// Sign out
Future<void> signOut() async {
  await supabase.auth.signOut();
}

// Get current user
User? getCurrentUser() => supabase.auth.currentUser;
```

### User Permissions

Users have three permission levels:

- **read**: Default permission for regular users, can view and vote
- **write**: Can create and manage elections and candidates
- **admin**: Full access, can manage all data including user permissions

### User Profile Creation

After authentication, create or update user profile:

```typescript
// web/lib/services/userService.ts
import { supabase } from "../supabase/client";

export const createUserProfile = async (
  userId: string,
  userData: {
    email: string;
    displayName?: string;
    facultyId: string;
    departmentId: string;
    studentId: string;
    year: number;
  }
) => {
  const { data, error } = await supabase.from("profiles").upsert({
    id: userId,
    ...userData,
    display_name: userData.displayName,
    faculty_id: userData.facultyId,
    department_id: userData.departmentId,
    permission: "read",
    updated_at: new Date().toISOString(),
  });

  if (error) throw error;
  return data;
};
```

---

## Storage Setup

### Create Storage Buckets

1. Go to Supabase Dashboard → Storage
2. Create the following buckets:
   - `profiles` - For user profile images
   - `elections` - For election images
   - `candidates` - For candidate images

### Set Storage Policies

Run this SQL in SQL Editor:

```sql
-- Profiles bucket policies
CREATE POLICY "Authenticated users can view profile images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'profiles' AND auth.role() = 'authenticated');

CREATE POLICY "Users can upload their own profile image"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'profiles'
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can update their own profile image"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'profiles'
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- Elections bucket policies
CREATE POLICY "Authenticated users can view election images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'elections' AND auth.role() = 'authenticated');

CREATE POLICY "Admins can upload election images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'elections'
    AND is_admin(auth.uid())
  );

-- Candidates bucket policies
CREATE POLICY "Authenticated users can view candidate images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'candidates' AND auth.role() = 'authenticated');

CREATE POLICY "Admins can upload candidate images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'candidates'
    AND is_admin(auth.uid())
  );
```

### Upload Images

**Web:**

```typescript
import { supabase } from "./lib/supabase/client";

export const uploadImage = async (
  file: File,
  bucket: string,
  path: string
): Promise<string> => {
  const fileExt = file.name.split(".").pop();
  const fileName = `${Date.now()}_${Math.random()
    .toString(36)
    .substring(2)}.${fileExt}`;
  const filePath = `${path}/${fileName}`;

  const { data, error } = await supabase.storage
    .from(bucket)
    .upload(filePath, file, {
      cacheControl: "3600",
      upsert: false,
    });

  if (error) throw error;

  const {
    data: { publicUrl },
  } = supabase.storage.from(bucket).getPublicUrl(filePath);

  return publicUrl;
};

// Usage
const imageUrl = await uploadImage(file, "elections", electionId);
```

**Mobile:**

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

Future<String> uploadImage(File file, String bucket, String path) async {
  final supabase = Supabase.instance.client;
  final fileBytes = await file.readAsBytes();
  final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.split('/').last}';
  final filePath = '$path/$fileName';

  await supabase.storage.from(bucket).uploadBinary(
    filePath,
    fileBytes,
    fileOptions: const FileOptions(
      cacheControl: '3600',
      upsert: false,
    ),
  );

  final publicUrl = supabase.storage.from(bucket).getPublicUrl(filePath);
  return publicUrl;
}
```

---

## Testing & Verification

### 1. Test Authentication

- Sign up a new user
- Sign in with credentials
- Verify profile document is created in `profiles` table
- Check email confirmation (if enabled)

### 2. Test Database Operations

- Create a public election (as admin)
- Create a private election with allowed faculties/departments
- Add candidates to election
- Read elections and candidates
- Verify RLS policies prevent unauthorized access
- Test that users can only vote in elections they're eligible for

### 3. Test Voting

- Cast a vote
- Verify vote record is created in `votes` table
- Verify candidate vote count increases
- Try to vote twice (should fail due to UNIQUE constraint)
- Verify vote is immutable (update/delete should fail)

### 4. Test Storage

- Upload an image to a bucket
- Retrieve public URL
- Verify image is accessible
- Test storage policies

### 5. Verify Database Constraints

- Test foreign key constraints
- Test unique constraints (e.g., one vote per user per election)
- Test check constraints (e.g., reaction type, end_date > start_date)
- Test default end_date trigger (6 hours after start_date)

### 6. Test Public/Private Elections

- Create a public election and verify all users can vote
- Create a private election with specific faculties/departments
- Verify only eligible users can vote in private elections
- Test the `can_user_vote_in_election` function

---

## Additional Recommendations

### 1. Use Database Functions for Vote Aggregation

The `increment_candidate_votes` function ensures atomic vote counting:

```sql
-- Already created in schema, use it like:
SELECT increment_candidate_votes('candidate-uuid-here');
```

### 2. Implement Real-time Subscriptions

Use Supabase real-time for live updates:

**Web:**

```typescript
import { supabase } from "./lib/supabase/client";

const subscription = supabase
  .channel("candidates")
  .on(
    "postgres_changes",
    {
      event: "UPDATE",
      schema: "public",
      table: "candidates",
      filter: `election_id=eq.${electionId}`,
    },
    (payload) => {
      console.log("Candidate updated:", payload.new);
      // Update UI
    }
  )
  .subscribe();
```

**Mobile:**

```dart
final channel = supabase.channel('candidates')
  .onPostgresChanges(
    event: PostgresChangeEvent.update,
    schema: 'public',
    table: 'candidates',
    filter: PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'election_id',
      value: electionId,
    ),
    callback: (payload) {
      print('Candidate updated: ${payload.newRecord}');
      // Update UI
    },
  )
  .subscribe();
```

### 3. Error Handling

Implement comprehensive error handling:

```typescript
try {
  await voteService.castVote({ userId, electionId, candidateId });
} catch (error: any) {
  if (error.code === "23505") {
    // Unique violation
    // Handle duplicate vote
  } else if (error.code === "42501") {
    // Insufficient privilege
    // Handle permission error
  } else {
    // Handle other errors
  }
}
```

### 4. Data Migration

If migrating from existing JSON data:

1. Create a migration script to import JSON data into PostgreSQL
2. Use batch inserts for efficiency
3. Verify data integrity after migration
4. Update foreign key relationships

### 5. Database Backups

- Supabase automatically backs up your database
- For production, consider additional backup strategies
- Use Supabase Dashboard → Database → Backups to manage backups

---

## Next Steps

1. ✅ Complete Supabase Dashboard setup
2. ✅ Install dependencies in both apps
3. ✅ Configure Supabase in codebase
4. ✅ Run database migration SQL
5. ✅ Set up RLS policies
6. ✅ Create storage buckets and policies
7. ✅ Test authentication flow
8. ✅ Test CRUD operations
9. ✅ Implement real-time subscriptions
10. ✅ Deploy and test in production

---

## Support & Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase JavaScript Client](https://supabase.com/docs/reference/javascript/introduction)
- [Supabase Flutter Client](https://supabase.com/docs/reference/dart/introduction)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Row Level Security Guide](https://supabase.com/docs/guides/auth/row-level-security)

---

## Key Differences from Firebase

1. **Database**: PostgreSQL (SQL) vs Firestore (NoSQL)

   - Use SQL queries instead of Firestore queries
   - Foreign keys and constraints are enforced at database level
   - Better for complex relationships

2. **Security**: Row Level Security (RLS) vs Security Rules

   - Policies are written in SQL
   - More powerful and flexible

3. **Storage**: Supabase Storage vs Firebase Storage

   - Similar API but different bucket structure
   - Policies are also SQL-based

4. **Real-time**: Postgres Changes vs Firestore Listeners

   - Subscribe to database changes directly
   - More efficient for relational data

5. **Free Tier**:
   - Supabase free tier includes Storage by default
   - 500MB database, 1GB file storage, 2GB bandwidth
   - No credit card required for free tier

---

**Note:** Remember to keep your Supabase keys secure. The `anon` key is safe for client-side use, but the `service_role` key should NEVER be exposed in client-side code. Use it only in server-side environments or Edge Functions.
