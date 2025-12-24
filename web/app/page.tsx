"use client";
import React from "react";
import { Spotlight } from "@/components/ui/spotlight-new";
import { TextGenerateEffect } from "@/components/ui/text-generate-effect";
import Header from "@/components/Header";

export default function Home() {
  return (
    <div className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden">
      <Spotlight />
      <main className="relative z-10 flex min-h-screen w-full max-w-6xl flex-col items-start mx-auto bg-white/50 dark:bg-transparent pt-16 p-4">
        <Header />
        <TextGenerateEffect
          words="Welcome to eCodeey - Your Gateway to Secure and Transparent Online Elections"
          filter={true}
          duration={0.7}
        />
      </main>
    </div>
  );
}
