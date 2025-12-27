"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";
import { useRouter } from "next/navigation";
import type { User, Session, AuthError } from "@supabase/supabase-js";

interface AuthResponse<T = any> {
  data: T | null;
  err: Error | null;
}

export function useAuth() {
  const router = useRouter();
  const queryClient = useQueryClient();

  // Get current session
  const getSession = async (): Promise<AuthResponse<Session>> => {
    try {
      const { data, error } = await supabase.auth.getSession();
      if (error) {
        return { data: null, err: error };
      }
      return { data: data.session, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get current user
  const getCurrentUser = async (): Promise<AuthResponse<User>> => {
    try {
      const { data, error } = await supabase.auth.getUser();
      if (error) {
        return { data: null, err: error };
      }
      return { data: data.user, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Sign in with email and password
  const signIn = async (
    email: string,
    password: string
  ): Promise<AuthResponse<Session>> => {
    try {
      const { data, error } = await supabase.auth.signInWithPassword({
        email,
        password,
      });
      if (error) {
        return { data: null, err: error };
      }
      // Invalidate queries to refresh data
      queryClient.invalidateQueries();
      router.push("/");
      return { data: data.session, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Sign out
  const signOut = async (): Promise<AuthResponse<void>> => {
    try {
      const { error } = await supabase.auth.signOut();
      if (error) {
        return { data: null, err: error };
      }
      // Clear all queries
      queryClient.clear();
      router.push("/login");
      return { data: null, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Sign up with email and password
  const signUp = async (
    email: string,
    password: string,
    metadata?: Record<string, any>
  ): Promise<AuthResponse<Session>> => {
    try {
      const { data, error } = await supabase.auth.signUp({
        email,
        password,
        options: {
          data: metadata,
        },
      });
      if (error) {
        return { data: null, err: error };
      }
      return { data: data.session, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Reset password
  const resetPassword = async (
    email: string
  ): Promise<AuthResponse<void>> => {
    try {
      const redirectTo =
        typeof window !== "undefined"
          ? `${window.location.origin}/reset-password`
          : undefined;
      const { error } = await supabase.auth.resetPasswordForEmail(email, {
        redirectTo,
      });
      if (error) {
        return { data: null, err: error };
      }
      return { data: null, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Update password
  const updatePassword = async (password: string): Promise<AuthResponse<void>> => {
    try {
      const { error } = await supabase.auth.updateUser({
        password,
      });
      if (error) {
        return { data: null, err: error };
      }
      return { data: null, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Update user metadata
  const updateUserMetadata = async (
    metadata: Record<string, any>
  ): Promise<AuthResponse<User>> => {
    try {
      const { data, error } = await supabase.auth.updateUser({
        data: metadata,
      });
      if (error) {
        return { data: null, err: error };
      }
      queryClient.invalidateQueries({ queryKey: ["auth", "user"] });
      return { data: data.user, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  return {
    getSession,
    getCurrentUser,
    signIn,
    signOut,
    signUp,
    resetPassword,
    updatePassword,
    updateUserMetadata,
  };
}

