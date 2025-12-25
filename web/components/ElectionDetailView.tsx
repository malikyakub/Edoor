
import React from "react";
import Image from "next/image";
import MiniCandidateCard from "@/components/MiniCandidateCard";
import { DollarSign } from "lucide-react";
import CustomCalendarIcon from "@/components/CustomCalendarIcon";

// Define interfaces for the data types
interface Election {
  name: string;
  date: string;
  description: string;
  imageUrl: string;
  registration_fee?: number;
}

interface Candidate {
  name:string;
  faculty:string;
  imageUrl:string;
}

interface ElectionDetailViewProps {
  election: Election;
  candidates: Candidate[];
}

export default function ElectionDetailView({
  election,
  candidates,
}: ElectionDetailViewProps) {
  const eventDate = new Date(election.date);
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

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1">
      <div className="flex flex-col gap-8 mt-8">
        {/* Full-width Image */}
        <div className="w-full">
          <div className="rounded-xl overflow-hidden shadow-lg aspect-[16/9] relative">
            <Image
              src={election.imageUrl}
              alt={election.name}
              fill
              className="object-cover"
            />
          </div>
        </div>

        {/* Details Section */}
        <div className="text-gray-800">
          <h1 className="text-4xl md:text-5xl font-bold text-white mb-6">
            {election.name}
          </h1>

          {/* Date and Fee Side-by-Side */}
          <div className="flex flex-col sm:flex-row sm:items-center gap-6 mb-8">
            <div className="flex items-center gap-4">
              <CustomCalendarIcon date={eventDate} />
              <div>
                <p className="font-semibold text-lg text-gray-200">{dateStr}</p>
                <p className="text-gray-400">{timeStr}</p>
              </div>
            </div>
            <div className="flex items-center gap-4">
              <div className="w-10 h-10 bg-blue-600/20 rounded-lg flex items-center justify-center shrink-0">
                <DollarSign className="w-5 h-5 text-blue-600" />
              </div>
              <div>
                <p className="font-semibold text-lg text-gray-200">
                  {registrationFee}
                </p>
                <p className="text-gray-400">Registration Fee</p>
              </div>
            </div>
          </div>

          {/* About Section */}
          <div className="mt-10">
            <h2 className="text-2xl font-bold text-white mb-4">
              About This Election
            </h2>
            <p className="text-gray-400 text-lg leading-relaxed">
              {election.description}
            </p>
          </div>

          {/* Candidates Section */}
          {candidates.length > 0 && (
            <div className="mt-10">
              <h2 className="text-2xl font-bold text-white mb-4">
                Candidates
              </h2>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                {candidates.map((candidate) => (
                  <MiniCandidateCard
                    key={candidate.name}
                    name={candidate.name}
                    faculty={candidate.faculty}
                    imageUrl={candidate.imageUrl}
                  />
                ))}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
