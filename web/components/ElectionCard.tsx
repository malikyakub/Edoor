"use client";
import React, { useRef, useEffect } from "react";
import Image from "next/image";
import { Building, DollarSign } from "lucide-react";

interface ElectionCardProps {
  date?: Date;
  name?: string;
  faculty?: string;
  registration_fee?: number;
  imageUrl?: string;
  color?: string;
  isLoading?: boolean;
}

const colorClasses: {
  [key: string]: { bg: string; text: string; raw: string };
} = {
  blue: { bg: "bg-blue-500/20", text: "text-blue-400", raw: "96, 165, 250" },
};

const ElectionCard: React.FC<ElectionCardProps> = ({
  date,
  name,
  faculty,
  registration_fee,
  imageUrl,
  color = "blue",
  isLoading = false,
}) => {
  const cardRef = useRef<HTMLDivElement>(null);
  const colorSet = colorClasses[color] || colorClasses.blue;

  useEffect(() => {
    if (isLoading) return;
    const card = cardRef.current;
    if (!card) return;

    const handleMouseMove = (e: MouseEvent) => {
      const rect = card.getBoundingClientRect();
      const x = e.clientX - rect.left;
      const y = e.clientY - rect.top;

      card.style.setProperty("--mouse-x", `${x}px`);
      card.style.setProperty("--mouse-y", `${y}px`);
    };

    card.addEventListener("mousemove", handleMouseMove);

    return () => {
      card.removeEventListener("mousemove", handleMouseMove);
    };
  }, [isLoading]);

  if (isLoading) {
    return (
      <div className="group relative w-full max-w-4xl mx-auto p-0.5 rounded-xl overflow-hidden">
        <div className="relative w-full bg-zinc-900/95 rounded-[10px] flex animate-pulse">
          {/* Text content area - 3/4 width */}
          <div className="w-3/4 p-4 space-y-3">
            <div className="h-4 bg-zinc-800/80 rounded w-1/3 bg-zinc-800/80" /> {/* Date */}
            <div className="h-6 bg-zinc-800/80 rounded w-2/3 bg-zinc-800/80" /> {/* Name */}
            <div className="space-y-2">
              <div className="h-4 bg-zinc-800/80 rounded w-1/2 bg-zinc-800/80" /> {/* Faculty */}
              <div className="h-4 bg-zinc-800/80 rounded w-1/4 bg-zinc-800/80" /> {/* Fee */}
            </div>
          </div>
          {/* Image area - 1/4 width */}
          <div className="w-1/4 relative bg-zinc-800/80 rounded-r-[10px]" />
        </div>
      </div>
    );
  }


  const isToday = date && new Date().toDateString() === date.toDateString();
  const formattedDate = date
    ? isToday
      ? `Today ${date.getHours()}:${date
          .getMinutes()
          .toString()
          .padStart(2, "0")}`
      : `${date.getDate().toString().padStart(2, "0")}.${(date.getMonth() + 1)
          .toString()
          .padStart(2, "0")}.${date.getFullYear()}`
    : "";

  const displayFaculty = faculty || "General";
  const displayRegistrationFee = registration_fee === 0 || registration_fee === undefined ? "FREE" : `$${registration_fee}`;


  return (
    <div
      ref={cardRef}
      className="group relative w-full max-w-4xl mx-auto p-0.5 rounded-xl overflow-hidden"
    >
      <div
        className="absolute inset-0 rounded-xl opacity-0 group-hover:opacity-100 transition-opacity duration-300"
        style={
          {
            background: `radial-gradient(400px circle at var(--mouse-x) var(--mouse-y), rgba(${colorSet.raw}, 0.3), transparent 40%)`,
          } as React.CSSProperties
        }
      />
      <div className="relative w-full bg-zinc-900/95 rounded-[10px] flex">
        <div className="w-3/4 p-4">
          <div className="text-gray-400 text-sm">{formattedDate}</div>
          <h2 className="text-2xl font-bold text-white my-2">{name}</h2>
          <div className="text-sm text-gray-400 space-y-2">
            <div className="flex items-center">
              <Building size={16} className="mr-2 text-gray-500" />
              <span>{displayFaculty}</span>
            </div>
            <div className="flex items-center">
              <DollarSign size={16} className="mr-2 text-gray-500" />
              <span>{displayRegistrationFee}</span>
            </div>
          </div>
        </div>
        <div className="w-1/4 relative">
          {imageUrl && (
            <Image
              className="object-cover h-full w-full rounded-r-[10px]"
              src={imageUrl}
              alt={name || "Election image"}
              fill
            />
          )}
        </div>
      </div>
    </div>
  );
};

export default ElectionCard;
