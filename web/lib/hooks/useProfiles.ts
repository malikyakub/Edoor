"use client";

import { useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";

interface Profile {
  id: string;
  email?: string;
  full_name?: string;
  faculty_id?: string;
  department_id?: string;
  student_id?: string;
  batch?: string;
  profile_image_url?: string;
  bio?: string;
  created_at?: string;
  updated_at?: string;
  [key: string]: unknown;
}

export interface Faculty {
  id: string;
  name: string;
  created_at?: string;
}

export interface Department {
  id: string;
  name: string;
  faculty_id: string;
  created_at?: string;
}

interface AuthResponse<T = unknown> {
  data: T | null;
  err: Error | null;
}

export function useProfiles() {
  const queryClient = useQueryClient();

  // Get all faculties
  const getAllFaculties = async (): Promise<AuthResponse<Faculty[]>> => {
    try {
      const { data, error } = await supabase
        .from("faculties")
        .select("*")
        .order("name", { ascending: true });

      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get departments by faculty ID
  const getDepartmentsByFacultyId = async (
    facultyId: string
  ): Promise<AuthResponse<Department[]>> => {
    try {
      const { data, error } = await supabase
        .from("departments")
        .select("*")
        .eq("faculty_id", facultyId)
        .order("name", { ascending: true });

      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get all profiles
  const getAllProfiles = async (): Promise<AuthResponse<Profile[]>> => {
    try {
      const { data, error } = await supabase
        .from("profiles")
        .select("*")
        .order("created_at", { ascending: false });
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get profile by ID
  const getProfileById = async (id: string): Promise<AuthResponse<Profile>> => {
    try {
      const { data, error } = await supabase
        .from("profiles")
        .select("*")
        .eq("id", id)
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get profile by user ID
  const getProfileByUserId = async (userId: string): Promise<AuthResponse<Profile>> => {
    try {
      const { data, error } = await supabase
        .from("profiles")
        .select("*")
        .eq("id", userId)
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get current user's profile
  const getCurrentProfile = async (): Promise<AuthResponse<Profile>> => {
    try {
      const { data: { user }, error: userError } = await supabase.auth.getUser();
      
      if (userError || !user) {
        return { data: null, err: userError || new Error("No user found") };
      }

      const { data, error } = await supabase
        .from("profiles")
        .select("*")
        .eq("id", user.id)
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Create profile
  const createProfile = async (
    profileData: Omit<Profile, "id" | "created_at" | "updated_at">
  ): Promise<AuthResponse<Profile>> => {
    try {
      const { data, error } = await supabase
        .from("profiles")
        .insert(profileData)
        .select()
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      // Invalidate profiles queries
      queryClient.invalidateQueries({ queryKey: ["profiles"] });
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Update profile
  const updateProfile = async (
    id: string,
    updates: Partial<Profile>
  ): Promise<AuthResponse<Profile>> => {
    try {
      const { data, error } = await supabase
        .from("profiles")
        .update({ ...updates, updated_at: new Date().toISOString() })
        .eq("id", id)
        .select()
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      // Invalidate profiles queries
      queryClient.invalidateQueries({ queryKey: ["profiles"] });
      queryClient.invalidateQueries({ queryKey: ["profiles", id] });
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Delete profile
  const deleteProfile = async (id: string): Promise<AuthResponse<void>> => {
    try {
      const { error } = await supabase
        .from("profiles")
        .delete()
        .eq("id", id);
      
      if (error) {
        return { data: null, err: error };
      }
      // Invalidate profiles queries
      queryClient.invalidateQueries({ queryKey: ["profiles"] });
      return { data: null, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Search profiles
  const searchProfiles = async (
    searchTerm: string
  ): Promise<AuthResponse<Profile[]>> => {
    try {
      const { data, error } = await supabase
        .from("profiles")
        .select("*")
        .or(`full_name.ilike.%${searchTerm}%,bio.ilike.%${searchTerm}%`)
        .order("created_at", { ascending: false });
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  return {
    getAllProfiles,
    getProfileById,
    getProfileByUserId,
    getCurrentProfile,
    createProfile,
    updateProfile,
    deleteProfile,
    searchProfiles,
    getAllFaculties,
    getDepartmentsByFacultyId,
  };
}

