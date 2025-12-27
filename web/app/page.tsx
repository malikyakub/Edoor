"use client";
import React, { useEffect } from "react";
import { stagger, useAnimate } from "motion/react";
import { useQuery } from "@tanstack/react-query";
import { Spotlight } from "@/components/ui/spotlight-new";
import { TextGenerateEffect } from "@/components/ui/text-generate-effect";
import Header from "@/components/Header";
import Card from "@/components/Card";
import { useDashboard } from "@/lib/hooks";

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

  const { data: stats = [], isLoading, error } = useQuery<CardData[]>({
    queryKey: ["dashboard-stats"],
    queryFn: async () => {
      const { data, err } = await getDashboardStats();
      if (err) {
        throw err;
      }
      return data || [];
    },
  });

  useEffect(() => {
    if (stats.length > 0) {
      animate(
        "div.animated-card",
        {
          opacity: [0, 1],
          y: [20, 0],
        },
        {
          delay: stagger(0.1),
          duration: 0.5,
          ease: "easeOut",
        }
      );
    }
  }, [stats, animate]);

  if (isLoading) {
    return (
      <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
        <Spotlight />
        <main className="relative z-10 flex min-h-screen w-full max-w-6xl flex-col items-center justify-center mx-auto bg-white/50 dark:bg-transparent pt-16 p-4">
          <div className="text-center">
            <div className="inline-block h-8 w-8 animate-spin rounded-full border-4 border-solid border-current border-r-transparent align-[-0.125em] motion-reduce:animate-[spin_1.5s_linear_infinite]"></div>
            <p className="mt-4 text-neutral-600 dark:text-neutral-400">
              Loading dashboard stats...
            </p>
          </div>
        </main>
      </div>
    );
  }

  if (error) {
    return (
      <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
        <Spotlight />
        <main className="relative z-10 flex min-h-screen w-full max-w-6xl flex-col items-center justify-center mx-auto bg-white/50 dark:bg-transparent pt-16 p-4">
          <div className="text-center">
            <p className="text-red-500 dark:text-red-400">
              Error loading dashboard stats. Please try again.
            </p>
          </div>
        </main>
      </div>
    );
  }

  return (
    <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
      <Spotlight />
      <main className="relative z-10 flex min-h-screen w-full max-w-6xl flex-col items-start mx-auto bg-white/50 dark:bg-transparent pt-16 p-4">
        <Header />
        <TextGenerateEffect
          words="Welcome to edoor - Your Gateway to Secure and Transparent Online Elections"
          // filter={true}
          // duration={0.9}
        />
        <div
          ref={scope}
          className="mt-10 w-full grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6"
        >
          {stats.map((stat) => (
            <div key={stat.id} className="animated-card opacity-0">
              <Card
                value={stat.value}
                label={stat.label}
                icon={stat.icon}
                color={stat.color}
              />
            </div>
          ))}
        </div>
      </main>
    </div>
  );
}
