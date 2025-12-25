import React from "react";
import Image from "next/image";
import Header from "@/components/Header";
import MiniCandidateCard from "@/components/MiniCandidateCard";
import { DollarSign } from "lucide-react";
import { Spotlight } from "@/components/ui/spotlight-new";
import { getElectionData } from "@/lib/server-utils"; // Import the server-side data utility
import CustomCalendarIcon from "@/components/CustomCalendarIcon"; // Import the new custom calendar icon

export default async function ElectionDetailPage() {
  const { election, candidates } = await getElectionData();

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
    <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
      <Spotlight />
      <main className="relative z-10 flex min-h-screen w-full max-w-6xl flex-col items-start mx-auto bg-white/50 dark:bg-transparent pt-16 p-4">
        <Header />
        <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1">
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-12 mt-8">
            {/* Left Column: Image */}
            <div className="lg:col-span-1">
              <div className="rounded-xl overflow-hidden shadow-lg aspect-[4/3] relative">
                <Image
                  src={election.imageUrl}
                  alt={election.name}
                  fill
                  className="object-cover"
                />
              </div>
            </div>

            {/* Right Column: Details */}
            <div className="lg:col-span-2 text-gray-800">
              <h1 className="text-4xl md:text-5xl w-4/5 font-bold text-white mb-6">
                {election.name}
              </h1>

              <div className="space-y-5">
                <div className="flex items-center gap-4">
                  <CustomCalendarIcon date={eventDate} />
                  <div>
                    <p className="font-semibold text-lg text-gray-800">
                      {dateStr}
                    </p>
                    <p className="text-gray-500">{timeStr}</p>
                  </div>
                </div>
                <div className="flex items-center gap-4">
                  <div className="w-10 h-10 bg-blue-600/20 rounded-lg flex items-center justify-center shrink-0">
                    <DollarSign className="w-5 h-5 text-blue-600" />
                  </div>
                  <div>
                    <p className="font-semibold text-lg text-gray-800">
                      {registrationFee}
                    </p>
                    <p className="text-gray-500">Registration Fee</p>
                  </div>
                </div>
              </div>

              <div className="mt-10">
                <h2 className="text-2xl font-bold text-white mb-4">
                  About This Election
                </h2>
                <p className="text-gray-600 text-lg leading-relaxed">
                  {election.description}
                </p>
              </div>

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
            </div>
          </div>
        </div>
      </main>
    </div>
  );
}
