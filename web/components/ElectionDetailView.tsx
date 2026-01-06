"use client";
import React, { useState } from "react";
import Image from "next/image";
import MiniCandidateCard from "@/components/MiniCandidateCard";
import { DollarSign, Globe, GlobeLock, ArrowUpRight, Plus } from "lucide-react";
import Link from "next/link";
import CustomCalendarIcon from "@/components/CustomCalendarIcon";
import type { Election, Candidate } from "@/lib/types";
import { useAuthState } from "@/lib/providers/AuthProvider";
import CreateCandidateSheet from "@/app/elections/[id]/CreateCandidateSheet";

interface ElectionDetailViewProps {
  election: Election;
  candidates: Candidate[];
}

const RegisterCandidateCard = ({ onClick }: { onClick: () => void }) => (
  <div
    onClick={onClick}
    className="flex items-center gap-4 p-2 rounded-lg hover:bg-gray-800 transition-colors cursor-pointer border-2 border-dashed border-gray-600"
  >
    <div className="relative w-12 h-12 rounded-full overflow-hidden flex items-center justify-center bg-gray-700">
      <Plus className="w-6 h-6 text-gray-400" />
    </div>
    <div>
      <h4 className="font-bold text-white">Register Candidate</h4>
      <p className="text-sm text-gray-400">Add a new candidate to this election</p>
    </div>
  </div>
);

export default function ElectionDetailView({
  election,
  candidates,
}: ElectionDetailViewProps) {
  const { user } = useAuthState();
  const [isSheetOpen, setIsSheetOpen] = useState(false);
  const [localCandidates, setLocalCandidates] = useState(candidates);

  const eventDate = new Date(election.start_date);
  const dateStr = eventDate.toLocaleDateString("en-US", {
    weekday: "long",
    month: "long",
    day: "numeric",
  });
  const timeStr = eventDate.toLocaleTimeString("en-US", {
    hour: "numeric",
    minute: "numeric",
    hour12: true,
  });
  const registrationFee =
    election.registration_fee === 0 || election.registration_fee === undefined
      ? "FREE"
      : `$${election.registration_fee}`;

  const onCandidateCreated = (newCandidate: Candidate) => {
    setLocalCandidates((prev) => [...prev, newCandidate]);
  };
  
  const isCreator = user?.id === election.created_by;

  return (
    <div className="w-full max-w-7xl mx-auto px-2 sm:px-4 lg:px-6 py-8 flex-1">
      {/* Image at the top with full column span */}
      <div className="w-full mb-8">
        <div className="rounded-xl overflow-hidden shadow-lg aspect-video relative">
          <Image
            src={election.image_url || "/transparent-bg-colored-logo.png"}
            alt={election.title}
            fill
            className="object-cover"
          />
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-x-8 gap-y-10 mt-8">
        {/* Election Title */}
        <div className="md:col-span-2">
          <Link href={`/elections/${election.id}`} className="flex items-center group">
            <h1 className="text-4xl md:text-5xl font-bold text-white mb-6 group-hover:underline">
              <ArrowUpRight className="inline-block h-8 w-8 mr-2 transition-transform group-hover:translate-x-1 group-hover:-translate-y-1 text-blue-500" />
              {election.title}
            </h1>
          </Link>
        </div>

        {/* Start Date Display */}
        <div className="flex items-center gap-4 text-gray-300">
          <CustomCalendarIcon date={eventDate} />
          <div>
            <p className="font-semibold text-lg text-gray-200">{dateStr}</p>
            <p className="text-gray-400">{timeStr}</p>
          </div>
        </div>

        {/* End Date Display */}
        <div className="flex items-center gap-4 text-gray-300">
          <CustomCalendarIcon date={new Date(election.end_date || election.start_date)} />
          <div>
            <p className="font-semibold text-lg text-gray-200">
              {new Date(election.end_date || election.start_date).toLocaleDateString("en-US", { weekday: "long", month: "long", day: "numeric" })}
            </p>
            <p className="text-gray-400">
              {new Date(election.end_date || election.start_date).toLocaleTimeString("en-US", { hour: "numeric", minute: "numeric", hour12: true })}
            </p>
          </div>
        </div>

        {/* Public/Private Display */}
        <div className="flex items-center gap-4 text-gray-300">
          <div className="w-10 h-10 bg-blue-600/20 rounded-lg flex items-center justify-center shrink-0">
            {election.is_public ? (
              <Globe className="w-5 h-5 text-blue-600" />
            ) : (
              <GlobeLock className="w-5 h-5 text-blue-600" />
            )}
          </div>
          <div>
            <p className="font-semibold text-lg text-gray-200">
              {election.is_public ? "Public" : "Private"}
            </p>
            <p className="text-gray-400">Visibility</p>
          </div>
        </div>

        {/* Fee Display */}
        <div className="flex items-center gap-4 text-gray-300">
          <div className="w-10 h-10 bg-blue-600/20 rounded-lg flex items-center justify-center shrink-0">
            <DollarSign className="w-5 h-5 text-blue-600" />
          </div>
          <div>
            <p className="font-semibold text-lg text-gray-200">{registrationFee}</p>
            <p className="text-gray-400">Registration Fee</p>
          </div>
        </div>

        {/* About Section */}
        <div className="md:col-span-2 mt-2">
          <h2 className="text-2xl font-bold text-white mb-4">
            About This Election
          </h2>
          <p className="text-gray-400 text-lg leading-relaxed">
            {election.description}
          </p>
        </div>

        {/* Candidates Section */}
        <div className="md:col-span-2 mt-2">
          <h2 className="text-2xl font-bold text-white mb-4">Candidates</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {localCandidates.map((candidate) => (
              <MiniCandidateCard
                key={candidate.id}
                name={candidate.name}
                faculty={candidate.faculty}
                imageUrl={
                  candidate.image_url || "/transparent-bg-colored-logo.png"
                }
              />
            ))}
            {isCreator && election.status === 'upcoming' && (
              <RegisterCandidateCard onClick={() => setIsSheetOpen(true)} />
            )}
          </div>
        </div>
      </div>
      
      <CreateCandidateSheet
        open={isSheetOpen}
        onClose={() => setIsSheetOpen(false)}
        electionId={election.id}
        electionName={election.title}
        onCandidateCreated={onCandidateCreated}
      />
    </div>
  );
}