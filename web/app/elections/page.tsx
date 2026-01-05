"use client";
import { stagger, useAnimate } from "motion/react";
import ElectionCard from "@/components/ElectionCard";
import Header from "@/components/Header";
import { Spotlight } from "@/components/ui/spotlight-new";
import { useEffect, useMemo, useRef, useState } from "react";
import SimpleSheet from "@/components/ui/SimpleSheet";
import ElectionDetailView from "@/components/ElectionDetailView";
import { useElections } from "@/lib/hooks/useElections";
import { useCandidates } from "@/lib/hooks/useCandidates";
import { useProfiles } from "@/lib/hooks/useProfiles";
import { useQuery } from "@tanstack/react-query";
import { useAuthState } from "@/lib/providers/AuthProvider";
import type { Election, Candidate } from "@/lib/types";
import { usePathname, useRouter, useSearchParams } from "next/navigation";

const groupElectionsByDate = (
  elections: Election[]
): Record<string, Election[]> => {
  return elections.reduce((acc: Record<string, Election[]>, election) => {
    const date = new Date(election.start_date).toDateString();
    if (!acc[date]) {
      acc[date] = [];
    }
    acc[date].push(election);
    return acc;
  }, {});
};

export default function ElectionsPage() {
  const [activeTab, setActiveTab] = useState("Upcoming");
  const [selectedElection, setSelectedElection] = useState<Election | null>(
    null
  );
  const mainContentRef = useRef<HTMLElement>(null);
  const [scope, animate] = useAnimate();
  const { user } = useAuthState();
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();

  const { getAllElections } = useElections();
  const { getAllCandidates } = useCandidates();
  const { getCurrentProfile } = useProfiles();

  const {
    data: elections = [],
    error: electionsError,
    isLoading: electionsLoading,
  } = useQuery<Election[], Error>({
    queryKey: ["elections"],
    queryFn: async () => {
      const { data, err } = await getAllElections();
      if (err) throw new Error(err.message);
      return data || [];
    },
  });

  const { data: candidates = [], error: candidatesError } = useQuery<
    Candidate[],
    Error
  >({
    queryKey: ["candidates"],
    queryFn: async () => {
      const { data, err } = await getAllCandidates();
      if (err) throw new Error(err.message);
      return data || [];
    },
  });

  const { data: userProfile } = useQuery({
    queryKey: ["profile", user?.id],
    queryFn: async () => {
      if (!user?.id) return null;
      const { data, err } = await getCurrentProfile();
      if (err) return null;
      return data;
    },
    enabled: !!user?.id,
  });

  useEffect(() => {
    const electionTitle = searchParams.get("election");
    if (electionTitle && elections.length > 0) {
      const electionFromUrl = elections.find((e) => e.title === electionTitle);
      if (electionFromUrl) {
        setSelectedElection(electionFromUrl);
      }
    }
  }, [searchParams, elections]);

  const displayedElections = useMemo(() => {
    const now = new Date();
    const upcomingElections = elections
      .filter((e: Election) => new Date(e.start_date) >= now)
      .sort(
        (a, b) =>
          new Date(a.start_date).getTime() - new Date(b.start_date).getTime()
      ); // Nearest first
    const pastElections = elections
      .filter((e: Election) => new Date(e.start_date) < now)
      .sort(
        (a, b) =>
          new Date(b.start_date).getTime() - new Date(a.start_date).getTime()
      ); // Most recent first

    const filteredElections =
      activeTab === "Upcoming" ? upcomingElections : pastElections;

    return filteredElections;
  }, [elections, activeTab]);

  const groupedElections = useMemo(
    () => groupElectionsByDate(displayedElections),
    [displayedElections]
  );

  useEffect(() => {
    if (displayedElections.length > 0) {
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
  }, [displayedElections, animate]);

  const handleElectionClick = (election: Election) => {
    setSelectedElection(election);
    const params = new URLSearchParams(searchParams.toString());
    params.set("election", election.title);
    router.push(`${pathname}?${params.toString()}`);
  };

  const handleCloseSheet = () => {
    setSelectedElection(null);
    const params = new URLSearchParams(searchParams.toString());
    params.delete("election");
    router.push(`${pathname}?${params.toString()}`);
  };

  if (electionsError) return <div>Error loading elections...</div>;
  if (candidatesError) return <div>Error loading candidates...</div>;

  return (
    <div className="bg-black text-white h-screen relative flex flex-col overflow-hidden">
      <Spotlight />
      <Header scrollContainerRef={mainContentRef} />
      <main
        ref={mainContentRef}
        className="max-w-4xl w-full mx-auto px-4 flex-1 overflow-y-auto main-content-scroll"
      >
        <div className="flex justify-between items-center mb-8 pt-24">
          <h1 className="text-4xl font-bold">Elections</h1>
          <div className="flex gap-2 p-1 bg-gray-800 rounded-lg">
            <button
              onClick={() => setActiveTab("Upcoming")}
              className={`font-bold py-1 px-3 rounded-md text-sm ${
                activeTab === "Upcoming" ? "bg-gray-700" : "bg-transparent"
              }`}
            >
              Upcoming
            </button>
            <button
              onClick={() => setActiveTab("Past")}
              className={`font-bold py-1 px-3 rounded-md text-sm ${
                activeTab === "Past" ? "bg-gray-700" : "bg-transparent"
              }`}
            >
              Past
            </button>
          </div>
        </div>
        <div className="space-y-12" ref={scope}>
          {electionsLoading ? (
            Array.from({ length: 3 }).map((_, i) => (
              <div key={i} className="animated-card opacity-0">
                <ElectionCard isLoading={true} />
              </div>
            ))
          ) : Object.keys(groupedElections).length === 0 ? (
            <p className="text-center text-gray-500 py-10">
              No {activeTab.toLowerCase()} elections found.
            </p>
          ) : (
            Object.entries(groupedElections).map(([date, electionsOnDate]) => (
              <div
                key={date}
                className="grid grid-cols-1 md:grid-cols-4 gap-8 relative"
              >
                <div className="hidden sm:block md:col-span-1 text-right pr-12">
                  <p className="font-bold text-lg">
                    {new Date(date).toLocaleDateString("en-US", {
                      month: "short",
                      day: "numeric",
                    })}
                  </p>
                  <p className="text-gray-400">
                    {new Date(date).toLocaleDateString("en-US", {
                      weekday: "long",
                    })}
                  </p>
                </div>
                <div className="col-span-full sm:col-span-3 space-y-4">
                  {(electionsOnDate as Election[]).map((election) => (
                    <div
                      key={election.id}
                      className="animated-card opacity-0"
                      onClick={() => handleElectionClick(election)}
                    >
                      <ElectionCard
                        date={new Date(election.start_date)}
                        name={election.title}
                        registration_fee={election.registration_fee}
                        imageUrl={
                          election.image_url ||
                          "/transparent-bg-colored-logo.png"
                        }
                        isLoading={false}
                      />
                    </div>
                  ))}
                </div>
              </div>
            ))
          )}
        </div>
      </main>
      <SimpleSheet
        open={selectedElection !== null}
        onClose={handleCloseSheet}
      >
        {selectedElection && (
          <div className="overflow-y-auto h-full main-content-scroll">
            <ElectionDetailView
              election={selectedElection}
              candidates={candidates.filter(
                (c) => c.election_id === selectedElection.id
              )}
            />
          </div>
        )}
      </SimpleSheet>
    </div>
  );
}
