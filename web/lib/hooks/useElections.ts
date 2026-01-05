"use client";

import { useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";

import type { Election } from "@/lib/types";

interface AuthResponse<T = unknown> {
  data: T | null;
  err: Error | null;
}

export function useElections() {
  const queryClient = useQueryClient();

  // Get all elections
  const getAllElections = async (): Promise<AuthResponse<Election[]>> => {
    try {
      const { data, error } = await supabase
        .from("elections")
        .select(`
          *,
          election_allowed_faculties (
            faculty_id,
            faculties (
              id,
              name
            )
          ),
          election_allowed_departments (
            department_id,
            departments (
              id,
              name
            )
          )
        `)
        .order("start_date", { ascending: false });
      
      if (error) {
        return { data: null, err: error };
      }

      // Transform the data to match Election type with allowed_faculties and allowed_departments
      const transformedData = (data || []).map((election: any) => {
        const allowedFaculties = (election.election_allowed_faculties || [])
          .map((item: any) => item?.faculties?.name)
          .filter((name: string | undefined): name is string => Boolean(name));
        
        const allowedDepartments = (election.election_allowed_departments || [])
          .map((item: any) => item?.departments?.name)
          .filter((name: string | undefined): name is string => Boolean(name));

        const allowedFacultyIds = (election.election_allowed_faculties || [])
          .map((item: any) => item?.faculty_id)
          .filter((id: string | undefined): id is string => Boolean(id));

        const allowedDepartmentIds = (election.election_allowed_departments || [])
          .map((item: any) => item?.department_id)
          .filter((id: string | undefined): id is string => Boolean(id));

        return {
          ...election,
          allowed_faculties: allowedFaculties,
          allowed_departments: allowedDepartments,
          allowed_faculty_ids: allowedFacultyIds,
          allowed_department_ids: allowedDepartmentIds,
        };
      });

      return { data: transformedData, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get election by ID
  const getElectionById = async (id: string): Promise<AuthResponse<Election>> => {
    try {
      const { data, error } = await supabase
        .from("elections")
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

  // Get upcoming elections
  const getUpcomingElections = async (): Promise<AuthResponse<Election[]>> => {
    try {
      const now = new Date().toISOString();
      const { data, error } = await supabase
        .from("elections")
        .select("*")
        .gte("start_date", now)
        .order("start_date", { ascending: true });
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get past elections
  const getPastElections = async (): Promise<AuthResponse<Election[]>> => {
    try {
      const now = new Date().toISOString();
      const { data, error } = await supabase
        .from("elections")
        .select("*")
        .lt("start_date", now)
        .order("start_date", { ascending: false });
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

interface CreateElectionArgs {
  name: string;
  title: string;
  image_url?: string;
  start_date: string;
  end_date?: string;
  description?: string;
  registration_fee?: number;
  is_public: boolean;
  faculty_id?: string;
  department_id?: string;
}

  // Create election
  const createElection = async (
    args: CreateElectionArgs
  ): Promise<AuthResponse<Election>> => {
    try {
      const { data: userData, error: userError } = await supabase.auth.getUser();
      if (userError || !userData?.user) {
        return { data: null, err: userError || new Error("User not authenticated.") };
      }
      const created_by = userData.user.id;

      const { data: newElection, error: electionError } = await supabase
        .from("elections")
        .insert({
          name: args.name,
          title: args.title,
          image_url: args.image_url,
          start_date: args.start_date,
          end_date: args.end_date,
          description: args.description,
          registration_fee: args.registration_fee,
          is_public: args.is_public,
          created_by: created_by,
        })
        .select()
        .single();
      
      if (electionError) {
        return { data: null, err: electionError };
      }

      // Handle private election restrictions
      if (!args.is_public && newElection) {
        if (args.faculty_id && args.faculty_id !== "all") {
          const { error: facultyError } = await supabase
            .from("election_allowed_faculties")
            .insert({
              election_id: newElection.id,
              faculty_id: args.faculty_id,
            });
          if (facultyError) console.error("Error inserting allowed faculty:", facultyError);
        }

        if (args.department_id && args.department_id !== "all") {
          const { error: departmentError } = await supabase
            .from("election_allowed_departments")
            .insert({
              election_id: newElection.id,
              department_id: args.department_id,
            });
          if (departmentError) console.error("Error inserting allowed department:", departmentError);
        }
      }

      queryClient.invalidateQueries({ queryKey: ["elections"] });
      return { data: newElection, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Update election
  const updateElection = async (
    id: string,
    updates: Partial<Election>
  ): Promise<AuthResponse<Election>> => {
    try {
      const { data, error } = await supabase
        .from("elections")
        .update({ ...updates, updated_at: new Date().toISOString() })
        .eq("id", id)
        .select()
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      queryClient.invalidateQueries({ queryKey: ["elections"] });
      queryClient.invalidateQueries({ queryKey: ["elections", id] });
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Delete election
  const deleteElection = async (id: string): Promise<AuthResponse<void>> => {
    try {
      const { error } = await supabase
        .from("elections")
        .delete()
        .eq("id", id);
      
      if (error) {
        return { data: null, err: error };
      }
      queryClient.invalidateQueries({ queryKey: ["elections"] });
      return { data: null, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  return {
    getAllElections,
    getElectionById,
    getUpcomingElections,
    getPastElections,
    createElection,
    updateElection,
    deleteElection,
  };
}

