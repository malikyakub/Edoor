import React from "react";
import Header from "@/components/Header";
import { Spotlight } from "@/components/ui/spotlight-new";
import { getElectionById } from "@/lib/server-utils";
import { notFound } from "next/navigation";
import ElectionClientPage from "./ElectionClientPage";

export default async function ElectionDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const { election, candidates } = await getElectionById(id);

  if (!election) {
    notFound();
  }

  return (
    <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
      <Spotlight />
      <main className="relative z-10 flex min-h-screen w-full max-w-5xl flex-col items-start mx-auto bg-white/50 dark:bg-transparent pt-16 p-4">
        <Header />
        <ElectionClientPage
          election={election}
          initialCandidates={candidates}
        />
      </main>
    </div>
  );
}
