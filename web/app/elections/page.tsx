"use client";
import React, { useState, useEffect, useRef } from "react";
import ElectionCard from "@/components/ElectionCard";
import Header from "@/components/Header";
import { Spotlight } from "@/components/ui/spotlight-new";

interface Election {
  name: string;
  title: string;
  imageUrl: string;
  date: string;
  description: string;
  faculty?: string;
  registration_fee?: number;
}

const groupElectionsByDate = (elections: Election[]): Record<string, Election[]> => {
  return elections.reduce((acc: Record<string, Election[]>, election) => {
    const date = new Date(election.date).toDateString();
    if (!acc[date]) {
      acc[date] = [];
    }
    acc[date].push(election);
    return acc;
  }, {});
};

export default function ElectionsPage() {
  const [elections, setElections] = useState<Election[]>([]);
  const [activeTab, setActiveTab] = useState("Upcoming");
  const mainContentRef = useRef<HTMLElement>(null);

  useEffect(() => {
    fetch("/data/elections.json")
      .then((response) => response.json())
      .then((data) => setElections(data))
      .catch((error) => console.error("Error fetching elections:", error));
  }, []);

  const now = new Date();
  const upcomingElections = elections.filter((e) => new Date(e.date) >= now);
  const pastElections = elections.filter((e) => new Date(e.date) < now);

  const displayedElections =
    activeTab === "Upcoming" ? upcomingElections : pastElections;
  const groupedElections = groupElectionsByDate(displayedElections);

  return (
    <div className="bg-black text-white h-screen relative flex flex-col overflow-hidden">
      <Spotlight />
      <Header scrollContainerRef={mainContentRef} />
      <main ref={mainContentRef} className="max-w-4xl w-full mx-auto px-4 flex-1 overflow-y-auto main-content-scroll">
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
        <div className="space-y-12">
          {Object.entries(groupedElections).map(([date, electionsOnDate]) => (
            <div
              key={date}
              className="grid grid-cols-1 md:grid-cols-4 gap-8 relative"
            >
              <div className="md:col-span-1 text-right pr-12">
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
              <div className="md:col-span-3 space-y-4">
                {(electionsOnDate as Election[]).map((election) => (
                  <ElectionCard
                    key={election.name}
                    date={new Date(election.date)}
                    name={election.name}
                    faculty={election.faculty}
                    registration_fee={election.registration_fee}
                    imageUrl={election.imageUrl}
                  />
                ))}
              </div>
            </div>
          ))}
        </div>
      </main>
    </div>
  );
}
