"use client";

import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";

interface Candidate {
  id: string;
  election_id: string;
  name: string;
  bio?: string;
  image_url?: string;
  position?: string;
  created_at?: string;
  updated_at?: string;
  [key: string]: any;
}

interface AuthResponse<T = any> {
  data: T | null;
  err: Error | null;
}

export function useCandidates() {
  const queryClient = useQueryClient();

  // Get all candidates
  const getAllCandidates = async (): Promise<AuthResponse<Candidate[]>> => {
    try {
      const { data, error } = await supabase
        .from("candidates")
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

  // Get candidate by ID
  const getCandidateById = async (id: string): Promise<AuthResponse<Candidate>> => {
    try {
      const { data, error } = await supabase
        .from("candidates")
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

  // Get candidates by election ID
  const getCandidatesByElectionId = async (
    electionId: string
  ): Promise<AuthResponse<Candidate[]>> => {
    try {
      const { data, error } = await supabase
        .from("candidates")
        .select("*")
        .eq("election_id", electionId)
        .order("created_at", { ascending: false });
      
      if (error) {
        return { data: null, err: error };
      }
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Create candidate
  const createCandidate = async (
    candidateData: Omit<Candidate, "id" | "created_at" | "updated_at">
  ): Promise<AuthResponse<Candidate>> => {
    try {
      const { data, error } = await supabase
        .from("candidates")
        .insert(candidateData)
        .select()
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      queryClient.invalidateQueries({ queryKey: ["candidates"] });
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Update candidate
  const updateCandidate = async (
    id: string,
    updates: Partial<Candidate>
  ): Promise<AuthResponse<Candidate>> => {
    try {
      const { data, error } = await supabase
        .from("candidates")
        .update({ ...updates, updated_at: new Date().toISOString() })
        .eq("id", id)
        .select()
        .single();
      
      if (error) {
        return { data: null, err: error };
      }
      queryClient.invalidateQueries({ queryKey: ["candidates"] });
      queryClient.invalidateQueries({ queryKey: ["candidates", id] });
      return { data, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Delete candidate
  const deleteCandidate = async (id: string): Promise<AuthResponse<void>> => {
    try {
      const { error } = await supabase
        .from("candidates")
        .delete()
        .eq("id", id);
      
      if (error) {
        return { data: null, err: error };
      }
      queryClient.invalidateQueries({ queryKey: ["candidates"] });
      return { data: null, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  return {
    getAllCandidates,
    getCandidateById,
    getCandidatesByElectionId,
    createCandidate,
    updateCandidate,
    deleteCandidate,
  };
}

