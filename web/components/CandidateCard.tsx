import React from "react";
import Image from "next/image";
import { GraduationCap } from "lucide-react";
import type { Candidate } from "@/lib/types";

interface CandidateCardProps {
  candidate: Candidate;
}

const CandidateCard: React.FC<CandidateCardProps> = ({
  candidate,
}) => {
  const { name, faculty, image_url, bio } = candidate;
  return (
    <div className="relative group rounded-xl overflow-hidden h-80 shadow-lg">
      <Image
        src={image_url || "/transparent-bg-colored-logo.png"}
        alt={name}
        fill
        className="object-cover w-full h-full transition-transform duration-300 group-hover:scale-105"
      />
      <div className="absolute inset-0 bg-black/20 group-hover:bg-black/40 transition-colors duration-300" />
      <div className="absolute inset-0 flex flex-col justify-between p-4 text-white">
        <div className="flex items-center gap-2 bg-white/20 backdrop-blur-sm px-3 py-1 rounded-full self-start">
          <GraduationCap className="w-4 h-4" />
          <span className="font-semibold text-xs">{faculty}</span>
        </div>
        <div>
          <h3 className="text-2xl font-bold">{name}</h3>
        </div>
      </div>
    </div>
  );
};

export default CandidateCard;
