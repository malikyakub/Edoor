"use client";
import React, { useState, useEffect } from "react";
import { stagger, useAnimate } from "motion/react";
import { Spotlight } from "@/components/ui/spotlight-new";
import { TextGenerateEffect } from "@/components/ui/text-generate-effect";
import Header from "@/components/Header";
import Card from "@/components/Card";

interface CardData {
  id: string;
  value: string;
  label: string;
  icon: string;
  color: string;
}

export default function Home() {
  const [stats, setStats] = useState<CardData[]>([]);
  const [scope, animate] = useAnimate();

  useEffect(() => {
    fetch("/data/dashboard_stats.json")
      .then((response) => {
        if (!response.ok) {
          throw new Error("Network response was not ok");
        }
        return response.json();
      })
      .then((data) => setStats(data))
      .catch((error) =>
        console.error("Error fetching dashboard stats:", error)
      );
  }, []);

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

  return (
    <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
      <Spotlight />
      <main className="relative z-10 flex min-h-screen w-full max-w-6xl flex-col items-start mx-auto bg-white/50 dark:bg-transparent pt-16 p-4">
        <Header />
        <TextGenerateEffect
          words="Welcome to eCodeey - Your Gateway to Secure and Transparent Online Elections"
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
