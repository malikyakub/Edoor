"use client";

import { supabase } from "@/lib/supabase/client";

interface DashboardStats {
  id: string;
  value: string;
  label: string;
  icon: string;
  color: string;
}

interface AuthResponse<T = unknown> {
  data: T | null;
  err: Error | null;
}

export function useDashboard() {
  // Get dashboard statistics
  // This aggregates data from various tables to create dashboard stats
  const getDashboardStats = async (): Promise<
    AuthResponse<DashboardStats[]>
  > => {
    try {
      // Get total users count
      const { count: usersCount, error: usersError } = await supabase
        .from("profiles")
        .select("*", { count: "exact", head: true });

      if (usersError) {
        return { data: null, err: usersError };
      }

      // Get faculties count
      const { count: facultiesCount, error: facultiesError } = await supabase
        .from("faculties")
        .select("*", { count: "exact", head: true });

      if (facultiesError) {
        return { data: null, err: facultiesError };
      }

      // Get departments count
      const { data: departmentsData, error: departmentsError } = await supabase
        .from("departments")
        .select("id");

      if (departmentsError) {
        return { data: null, err: departmentsError };
      }

      // Get candidates count
      const { count: candidatesCount, error: candidatesError } = await supabase
        .from("candidates")
        .select("*", { count: "exact", head: true });

      if (candidatesError) {
        return { data: null, err: candidatesError };
      }

      // Get elections count
      const { count: electionsCount, error: electionsError } = await supabase
        .from("elections")
        .select("*", { count: "exact", head: true });

      if (electionsError) {
        return { data: null, err: electionsError };
      }

      // Get active live feeds count (assuming there's a live_feeds table with status)
      // Handle case where table might not exist
      let liveFeedsCount = 0;
      const { count, error: liveFeedsError } = await supabase
        .from("elections")
        .select("*", { count: "exact", head: true })
        .eq("status", "active");

      // If table doesn't exist, just use 0 instead of failing
      if (!liveFeedsError) {
        liveFeedsCount = count || 0;
      }

      // Format numbers
      const formatNumber = (num: number | null | undefined): string => {
        if (!num) return "0";
        if (num >= 1000) {
          return `${(num / 1000).toFixed(1)}k`;
        }
        return num.toString();
      };

      // Build dashboard stats array
      const stats: DashboardStats[] = [
        {
          id: "users",
          value: formatNumber(usersCount || 0),
          label: "Total Users",
          icon: "Users",
          color: "blue",
        },
        {
          id: "faculties",
          value: (facultiesCount || 0).toString(),
          label: "Faculties Registered",
          icon: "Building",
          color: "purple",
        },
        {
          id: "departments",
          value: (departmentsData?.length || 0).toString(),
          label: "Total Departments",
          icon: "GraduationCap",
          color: "teal",
        },
        {
          id: "total_candidates",
          value: (candidatesCount || 0).toString(),
          label: "Total Candidates",
          icon: "User",
          color: "indigo",
        },
        {
          id: "elections",
          value: (electionsCount || 0).toString(),
          label: "Elections Held",
          icon: "Vote",
          color: "green",
        },
        {
          id: "active_live_feeds",
          value: (liveFeedsCount || 0).toString(),
          label: "Active Live Feeds",
          icon: "Video",
          color: "red",
        },
      ];

      return { data: stats, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  // Get individual stat by ID
  const getStatById = async (
    id: string
  ): Promise<AuthResponse<DashboardStats>> => {
    try {
      const { data, err } = await getDashboardStats();
      if (err) {
        return { data: null, err };
      }
      const stat = data?.find((s) => s.id === id);
      if (!stat) {
        return { data: null, err: new Error(`Stat with id ${id} not found`) };
      }
      return { data: stat, err: null };
    } catch (error) {
      return { data: null, err: error as Error };
    }
  };

  return {
    getDashboardStats,
    getStatById,
  };
}
