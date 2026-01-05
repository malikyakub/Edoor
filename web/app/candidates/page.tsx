"use client";
import { stagger, useAnimate } from "motion/react";
import CandidateCard from "@/components/CandidateCard";
import Header from "@/components/Header";
import { Spotlight } from "@/components/ui/spotlight-new";
import { useEffect, useRef } from "react";
import { useQuery } from "@tanstack/react-query";
import { useElections } from "@/lib/hooks/useElections";
import { useCandidates } from "@/lib/hooks/useCandidates";
import type { Election, Candidate } from "@/lib/types";


export default function CandidatesPage() {
  const mainContentRef = useRef<HTMLElement>(null);
  const [scope, animate] = useAnimate();

  const { getAllElections } = useElections();
  const { getAllCandidates } = useCandidates();

  const {
    data: elections = [],
    isLoading: electionsLoading,
    error: electionsError,
  } = useQuery<Election[], Error>({
    queryKey: ["all-elections-for-candidates-page"],
    queryFn: async () => {
      const { data, err } = await getAllElections();
      if (err) throw new Error(err.message);
      return data || [];
    },
  });

  const {
    data: candidates = [],
    isLoading: candidatesLoading,
    error: candidatesError,
  } = useQuery<Candidate[], Error>({
    queryKey: ["all-candidates-for-candidates-page"],
    queryFn: async () => {
      const { data, err } = await getAllCandidates();
      if (err) throw new Error(err.message);
      return data || [];
    },
  });

  const isLoading = electionsLoading || candidatesLoading;

  useEffect(() => {
    if (!isLoading && candidates.length > 0) {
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
  }, [isLoading, candidates, animate]);

  if (electionsError) return <div>Error loading elections: {electionsError.message}</div>;
  if (candidatesError) return <div>Error loading candidates: {candidatesError.message}</div>;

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
          {isLoading ? (
            <p>Loading candidates...</p>
          ) : elections.length === 0 ? (
            <p className="text-center text-gray-500 py-10">No elections found to display candidates for.</p>
          ) : (
            elections.map((election) => {
              const electionCandidates = candidates.filter(
                (candidate) => candidate.election_id === election.id
              );
              if (electionCandidates.length === 0) {
                return null;
              }
              return (
                <div key={election.id}>
                  <h2 className="text-2xl font-bold mb-4">{election.name}</h2>
                  <div className="flex overflow-x-auto main-content-scroll gap-4 pb-4 scrollbar-hide">
                    {electionCandidates.map((candidate) => (
                      <div
                        key={candidate.id}
                        className="shrink-0 w-64 animated-card opacity-0"
                      >
                        <CandidateCard candidate={candidate} />
                      </div>
                    ))}
                  </div>
                </div>
              );
            })
          )}
        </div>
      </main>
    </div>
  );
}