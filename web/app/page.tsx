"use client";
import React, { useEffect, useMemo } from "react";
import { stagger, useAnimate } from "motion/react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";
import { Spotlight } from "@/components/ui/spotlight-new";
import { TextGenerateEffect } from "@/components/ui/text-generate-effect";
import Header from "@/components/Header";
import Card from "@/components/Card";
import ElectionCard from "@/components/ElectionCard";
import { useDashboard, useElections } from "@/lib/hooks";
import type { Election } from "@/lib/types";

interface CardData {
  id: string;
  value: string;
  label: string;
  icon: string;
  color: string;
}

export default function Home() {
  const [scope, animate] = useAnimate();
  const { getDashboardStats } = useDashboard();
  const { getAllElections } = useElections();
  const queryClient = useQueryClient();

  const {
    data: stats = [],
    isLoading: statsLoading,
    error: statsError,
  } = useQuery<CardData[]>({
    queryKey: ["dashboard-stats"],
    queryFn: async () => {
      const { data, err } = await getDashboardStats();
      if (err) throw err;
      return data || [];
    },
  });

  const {
    data: elections = [],
    isLoading: electionsLoading,
    error: electionsError,
  } = useQuery<Election[], Error>({
    queryKey: ["elections-homepage"],
    queryFn: async () => {
      const { data, err } = await getAllElections();
      if (err) throw new Error(err.message);
      return data || [];
    },
  });

  const { upcomingElections, pastElections } = useMemo(() => {
    const now = new Date();
    const upcoming = elections.filter(
      (e) => e.start_date && new Date(e.start_date) >= now
    );
    const past = elections.filter(
      (e) => e.end_date && new Date(e.end_date) < now
    );
    return { upcomingElections: upcoming, pastElections: past };
  }, [elections]);

  useEffect(() => {
    const handleDbChange = () => {
      queryClient.invalidateQueries({ queryKey: ["dashboard-stats"] });
      queryClient.invalidateQueries({ queryKey: ["elections-homepage"] });
    };

    const channel = supabase
      .channel("homepage-updates")
      .on("postgres_changes", { event: "*", schema: "public" }, handleDbChange)
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  }, [queryClient]);

  useEffect(() => {
    if (!statsLoading && !electionsLoading) {
      animate(
        "div.animated-card",
        { opacity: [0, 1], y: [20, 0] },
        { delay: stagger(0.1), duration: 0.5, ease: "easeOut" }
      );
    }
  }, [statsLoading, electionsLoading, animate]);

  if (statsError) return <div>Error loading dashboard stats.</div>;
  if (electionsError) return <div>Error loading elections.</div>;

  return (
    <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
      <Spotlight />
      <main className="relative z-10 w-full max-w-5xl mx-auto pt-16 p-4">
        <Header />
        <TextGenerateEffect words="Welcome to edoor - Your Gateway to Secure and Transparent Online Elections" />
        <div ref={scope}>
          <div className="mt-10 w-full grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
            {statsLoading || electionsLoading
              ? Array.from({ length: 6 }).map((_, i) => (
                  <Card key={i} isLoading={true} />
                ))
              : stats.flatMap((stat) => {
                  if (stat.id === "elections") {
                    return [
                      <div
                        key="upcoming-elections"
                        className="animated-card opacity-0"
                      >
                        <Card
                          value={upcomingElections.length.toString()}
                          label="Upcoming Elections"
                          icon="Vote"
                          color="blue"
                        />
                      </div>,
                      <div
                        key="past-elections"
                        className="animated-card opacity-0"
                      >
                        <Card
                          value={pastElections.length.toString()}
                          label="Past Elections"
                          icon="Archive"
                          color="purple"
                        />
                      </div>,
                    ];
                  }
                  return (
                    <div key={stat.id} className="animated-card opacity-0">
                      <Card {...stat} />
                    </div>
                  );
                })}
          </div>
        </div>
      </main>
    </div>
  );
}
