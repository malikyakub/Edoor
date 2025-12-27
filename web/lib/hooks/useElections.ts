"use client";

import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";

interface Election {
  id: string;
  title: string;
  description?: string;
  date: string;
  registration_fee?: number;
  status?: string;
  created_at?: string;
  updated_at?: string;
  [key: string]: any;
}

interface AuthResponse<T = any> {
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
        .select("*")
        .order("date", { ascending: false });
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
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
        .gte("date", now)
        .order("date", { ascending: true });
      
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
        .lt("date", now)
        .order("date", { ascending: false });
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Create election
  const createElection = async (
    electionData: Omit<Election, "id" | "created_at" | "updated_at">
  ): Promise<AuthResponse<Election>> => {
    try {
      const { data, error } = await supabase
        .from("elections")
        .insert(electionData)
        .select()
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      queryClient.invalidateQueries({ queryKey: ["elections"] });
      return { data, err: null };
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

