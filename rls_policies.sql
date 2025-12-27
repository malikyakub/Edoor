-- RLS Policies for edoor
-- Each table has one policy for all operations (SELECT, INSERT, UPDATE, DELETE)
-- Policy names follow the format: tablename@edoor

-- ============================================
-- PROFILES POLICIES
-- ============================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "profiles@edoor" ON public.profiles;

-- Create unified policy for profiles
CREATE POLICY "profiles@edoor"
ON public.profiles
FOR ALL
USING (
  -- SELECT: Authenticated users can view all profiles
  (auth.role() = 'authenticated')
  OR
  -- UPDATE/DELETE: Users can update their own profile, or admins can update any
  (auth.uid() = id OR is_admin(auth.uid()))
)
WITH CHECK (
  -- INSERT: Users can create their own profile
  (auth.uid() = id)
  OR
  -- UPDATE: Users can update their own profile, or admins can update any
  (auth.uid() = id OR is_admin(auth.uid()))
);

-- ============================================
-- FACULTIES POLICIES
-- ============================================

DROP POLICY IF EXISTS "faculties@edoor" ON public.faculties;

CREATE POLICY "faculties@edoor"
ON public.faculties
FOR ALL
USING (
  -- SELECT: All authenticated users can view
  (auth.role() = 'authenticated')
  OR
  -- INSERT/UPDATE/DELETE: Only admins can manage
  (is_admin(auth.uid()))
);

-- ============================================
-- DEPARTMENTS POLICIES
-- ============================================

DROP POLICY IF EXISTS "departments@edoor" ON public.departments;

CREATE POLICY "departments@edoor"
ON public.departments
FOR ALL
USING (
  -- SELECT: All authenticated users can view
  (auth.role() = 'authenticated')
  OR
  -- INSERT/UPDATE/DELETE: Only admins can manage
  (is_admin(auth.uid()))
);

-- ============================================
-- ELECTIONS POLICIES
-- ============================================

DROP POLICY IF EXISTS "elections@edoor" ON public.elections;

CREATE POLICY "elections@edoor"
ON public.elections
FOR ALL
USING (
  -- SELECT: All authenticated users can view elections
  (auth.role() = 'authenticated')
  OR
  -- INSERT/UPDATE/DELETE: Only users with write or admin permission can manage
  (has_write_permission(auth.uid()) OR is_admin(auth.uid()))
);

-- ============================================
-- CANDIDATES POLICIES
-- ============================================

DROP POLICY IF EXISTS "candidates@edoor" ON public.candidates;

CREATE POLICY "candidates@edoor"
ON public.candidates
FOR ALL
USING (
  -- SELECT: All authenticated users can view candidates
  (auth.role() = 'authenticated')
  OR
  -- INSERT/UPDATE/DELETE: Only users with write or admin permission can manage
  (has_write_permission(auth.uid()) OR is_admin(auth.uid()))
);

-- ============================================
-- VOTES POLICIES
-- ============================================

DROP POLICY IF EXISTS "votes@edoor" ON public.votes;

CREATE POLICY "votes@edoor"
ON public.votes
FOR ALL
USING (
  -- SELECT: Users can view their own votes, admins can view all
  (auth.uid() = user_id OR is_admin(auth.uid()))
  OR
  -- UPDATE/DELETE: Votes are immutable (no one can update/delete, not even admins)
  (false)
)
WITH CHECK (
  -- INSERT: Users can create their own vote if eligible and haven't voted
  (
    auth.uid() = user_id
    AND can_user_vote_in_election(auth.uid(), election_id)
    AND NOT EXISTS (
      SELECT 1 FROM public.votes v
      WHERE v.user_id = auth.uid() AND v.election_id = votes.election_id
    )
  )
);

-- ============================================
-- COMMENTS POLICIES
-- ============================================

DROP POLICY IF EXISTS "comments@edoor" ON public.comments;

CREATE POLICY "comments@edoor"
ON public.comments
FOR ALL
USING (
  -- SELECT: Authenticated users can view non-deleted comments
  (auth.role() = 'authenticated' AND is_deleted = false)
  OR
  -- UPDATE/DELETE: Users can update/delete their own comments, or admins can manage any
  (auth.uid() = user_id OR is_admin(auth.uid()))
)
WITH CHECK (
  -- INSERT: Authenticated users can create comments
  (auth.role() = 'authenticated' AND auth.uid() = user_id)
  OR
  -- UPDATE: Users can update their own comments, or admins can update any
  (auth.uid() = user_id OR is_admin(auth.uid()))
);

-- ============================================
-- COMMENT_REACTIONS POLICIES
-- ============================================

DROP POLICY IF EXISTS "comment_reactions@edoor" ON public.comment_reactions;

CREATE POLICY "comment_reactions@edoor"
ON public.comment_reactions
FOR ALL
USING (
  -- SELECT: Authenticated users can view reactions
  (auth.role() = 'authenticated')
  OR
  -- UPDATE/DELETE: Users can update/delete their own reactions, or admins can manage any
  (auth.uid() = user_id OR is_admin(auth.uid()))
)
WITH CHECK (
  -- INSERT: Authenticated users can create their own reactions
  (auth.role() = 'authenticated' AND auth.uid() = user_id)
  OR
  -- UPDATE: Users can update their own reactions, or admins can manage any
  (auth.uid() = user_id OR is_admin(auth.uid()))
);

-- ============================================
-- ELECTION_PARTICIPANTS POLICIES
-- ============================================

DROP POLICY IF EXISTS "election_participants@edoor" ON public.election_participants;

CREATE POLICY "election_participants@edoor"
ON public.election_participants
FOR ALL
USING (
  -- SELECT: Users can view their own participation, admins can view all
  (auth.uid() = user_id OR is_admin(auth.uid()))
  OR
  -- UPDATE/DELETE: Users can update/delete their own registration, or admins can manage any
  (auth.uid() = user_id OR is_admin(auth.uid()))
)
WITH CHECK (
  -- INSERT: Users can register themselves, or admins can register anyone
  (auth.uid() = user_id OR is_admin(auth.uid()))
  OR
  -- UPDATE: Users can update their own registration, or admins can manage any
  (auth.uid() = user_id OR is_admin(auth.uid()))
);

-- ============================================
-- ELECTION_ALLOWED_FACULTIES POLICIES
-- ============================================

DROP POLICY IF EXISTS "election_allowed_faculties@edoor" ON public.election_allowed_faculties;

CREATE POLICY "election_allowed_faculties@edoor"
ON public.election_allowed_faculties
FOR ALL
USING (
  -- SELECT: Authenticated users can view allowed faculties
  (auth.role() = 'authenticated')
  OR
  -- INSERT/UPDATE/DELETE: Only users with write or admin permission can manage
  (has_write_permission(auth.uid()) OR is_admin(auth.uid()))
);

-- ============================================
-- ELECTION_ALLOWED_DEPARTMENTS POLICIES
-- ============================================

DROP POLICY IF EXISTS "election_allowed_departments@edoor" ON public.election_allowed_departments;

CREATE POLICY "election_allowed_departments@edoor"
ON public.election_allowed_departments
FOR ALL
USING (
  -- SELECT: Authenticated users can view allowed departments
  (auth.role() = 'authenticated')
  OR
  -- INSERT/UPDATE/DELETE: Only users with write or admin permission can manage
  (has_write_permission(auth.uid()) OR is_admin(auth.uid()))
);

