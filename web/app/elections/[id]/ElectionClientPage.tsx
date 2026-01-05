"use client";
import React, { useState } from "react";
import Image from "next/image";
import {
  Calendar,
  Globe,
  GlobeLock,
  DollarSign,
  Vote,
  Plus,
} from "lucide-react";
import type { Election, Candidate } from "@/lib/types";
import CandidateCard from "@/components/CandidateCard";
import CreateCandidateSheet from "./CreateCandidateSheet"; // To be created

interface ElectionClientPageProps {
  election: Election;
  initialCandidates: Candidate[];
}

const AddCandidateCard = ({ onClick }: { onClick: () => void }) => {
  return (
    <div
      onClick={onClick}
      className="relative group rounded-xl h-80 shadow-lg border-2 border-dashed border-gray-500 flex items-center justify-center cursor-pointer hover:border-gray-400 transition-colors duration-300"
    >
      <div className="absolute top-0 -mt-8">
        <div className="w-16 h-16 rounded-full border-2 border-dashed border-gray-500 group-hover:border-gray-400 flex items-center justify-center bg-black">
          <Plus className="w-8 h-8 text-gray-500 group-hover:text-gray-400" />
        </div>
      </div>
      <div className="text-gray-500 group-hover:text-gray-400">
        Add Candidate
      </div>
    </div>
  );
};

export default function ElectionClientPage({
  election,
  initialCandidates,
}: ElectionClientPageProps) {
  const [candidates, setCandidates] = useState(initialCandidates);
  const [isSheetOpen, setIsSheetOpen] = useState(false);

  const registrationFee =
    election.registration_fee === 0 || election.registration_fee === undefined
      ? "FREE"
      : `$${election.registration_fee}`;

  const onCandidateCreated = (newCandidate: Candidate) => {
    setCandidates((prev) => [...prev, newCandidate]);
  };

  return (
    <div className="w-full">
      {/* Top Section */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-8 w-full mt-8 items-end">
        {/* Left: Image */}
        <div className="md:col-span-1">
          <Image
            src={election.image_url || "/transparent-bg-colored-logo.png"}
            alt={election.title}
            width={400}
            height={400}
            className="w-full rounded-lg object-cover aspect-square"
          />
        </div>
        {/* Right: Texts */}
        <div className="md:col-span-2 text-white">
          <h1 className="text-3xl sm:text-4xl font-bold">{election.name}</h1>
          <h2 className="text-xl sm:text-2xl text-gray-400 mt-2">
            {election.title}
          </h2>
          <p className="text-gray-300 mt-4">{election.description}</p>
        </div>
      </div>

      {/* Details Section */}
      <div className="flex flex-row flex-wrap gap-4 md:gap-8 mt-8 w-full justify-center rounded-lg bg-gray-800/50 p-4 text-white">
        <div className="flex items-center gap-2">
          <div className="w-8 h-8 rounded flex items-center justify-center bg-indigo-400/20">
            <Calendar className="w-5 h-5 text-indigo-400" />
          </div>
          <span>
            {new Date(election.start_date).toLocaleDateString("en-US", {
              weekday: "short",
              month: "short",
              day: "numeric",
              hour: "numeric",
              minute: "numeric",
            })}
          </span>
        </div>
        {election.end_date && (
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded flex items-center justify-center bg-indigo-400/20">
              <Calendar className="w-5 h-5 text-indigo-400" />
            </div>
            <span>
              {new Date(election.end_date).toLocaleDateString("en-US", {
                weekday: "short",
                month: "short",
                day: "numeric",
                hour: "numeric",
                minute: "numeric",
              })}
            </span>
          </div>
        )}
        <div className="flex items-center gap-2">
          <div
            className={`w-8 h-8 rounded flex items-center justify-center ${
              election.is_public ? "bg-green-400/20" : "bg-orange-400/20"
            }`}
          >
            {election.is_public ? (
              <Globe className="w-5 h-5 text-green-400" />
            ) : (
              <GlobeLock className="w-5 h-5 text-orange-400" />
            )}
          </div>
          <span>
            {election.is_public
              ? "Public"
              : election.allowed_departments &&
                election.allowed_departments.length === 1
              ? election.allowed_departments[0]
              : election.allowed_faculties &&
                election.allowed_faculties.length > 0
              ? election.allowed_faculties.join(", ")
              : "Private"}
          </span>
        </div>
        <div className="flex items-center gap-2">
          <div className="w-8 h-8 rounded flex items-center justify-center bg-yellow-400/20">
            <DollarSign className="w-5 h-5 text-yellow-400" />
          </div>
          <span>{registrationFee}</span>
        </div>
        {election.status === "active" && (
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded flex items-center justify-center bg-red-400/20">
              <Vote className="w-5 h-5 text-red-400" />
            </div>
            <span>{election.total_votes || 0} votes</span>
          </div>
        )}
      </div>

      {/* Candidates Section */}
      <div className="mt-8 w-full">
        <h2 className="text-3xl font-bold text-white mb-4">Candidates</h2>
        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
          {candidates.map((candidate) => (
            <CandidateCard key={candidate.id} candidate={candidate} />
          ))}
          {election.status === "upcoming" && (
            <AddCandidateCard onClick={() => setIsSheetOpen(true)} />
          )}
        </div>
      </div>

      <CreateCandidateSheet
        open={isSheetOpen}
        onClose={() => setIsSheetOpen(false)}
        electionId={election.id}
        electionName={election.name}
        onCandidateCreated={onCandidateCreated}
      />
    </div>
  );
}
