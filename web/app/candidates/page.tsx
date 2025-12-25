"use client";
import { stagger, useAnimate } from "motion/react";
import CandidateCard from "@/components/CandidateCard";
import Header from "@/components/Header";
import { Spotlight } from "@/components/ui/spotlight-new";
import { useEffect, useRef, useState } from "react";

interface Election {
  name: string;
  title: string;
  imageUrl: string;
  date: string;
  description: string;
  faculty?: string;
  registration_fee?: number;
}

interface Candidate {
  name: string;
  faculty: string;
  imageUrl: string;
  about: string;
}

export default function CandidatesPage() {
  const [elections, setElections] = useState<Election[]>([]);
  const [candidates, setCandidates] = useState<Candidate[]>([]);
  const mainContentRef = useRef<HTMLElement>(null);
  const [scope, animate] = useAnimate();

  useEffect(() => {
    fetch("/data/elections.json")
      .then((response) => response.json())
      .then((data) => setElections(data))
      .catch((error) => console.error("Error fetching elections:", error));

    fetch("/data/candidates.json")
      .then((response) => response.json())
      .then((data) => setCandidates(data))
      .catch((error) => console.error("Error fetching candidates:", error));
  }, []);

  useEffect(() => {
    if (candidates.length > 0) {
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
  }, [candidates, animate]);

  return (
    <div className="bg-black text-white h-screen relative flex flex-col overflow-hidden">
      <Spotlight />
      <Header scrollContainerRef={mainContentRef} />
      <main
        ref={mainContentRef}
        className="max-w-4xl w-full mx-auto px-4 flex-1 overflow-y-auto main-content-scroll"
      >
        <div className="flex justify-between items-center mb-8 pt-24">
          <h1 className="text-4xl font-bold">Candidates</h1>
        </div>
        <div className="space-y-12" ref={scope}>
          {elections.map((election) => (
            <div key={election.name}>
              <h2 className="text-2xl font-bold mb-4">{election.name}</h2>
              <div className="flex overflow-x-auto main-content-scroll gap-4 pb-4 scrollbar-hide">
                {candidates.map((candidate) => (
                  <div key={candidate.name} className="shrink-0 w-64 animated-card opacity-0">
                    <CandidateCard
                      name={candidate.name}
                      faculty={candidate.faculty}
                      imageUrl={candidate.imageUrl}
                      about={candidate.about}
                    />
                  </div>
                ))}
              </div>
            </div>
          ))}
        </div>
      </main>
    </div>
  );
}
