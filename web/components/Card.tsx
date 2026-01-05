import React, { useRef, useEffect } from "react";
import {
  Users,
  Vote,
  User,
  Building,
  Video,
  GraduationCap,
  Archive,
  LucideProps,
} from "lucide-react";

// Map icon names to components
const icons: { [key: string]: React.FC<LucideProps> } = {
  Users,
  Vote,
  User,
  Building,
  Video,
  GraduationCap,
  Archive,
};

// Map color names to Tailwind classes and raw RGB values for the gradient
const colorClasses: {
  [key: string]: { bg: string; text: string; raw: string };
} = {
  blue: { bg: "bg-blue-500/20", text: "text-blue-400", raw: "96, 165, 250" },
  green: { bg: "bg-green-500/20", text: "text-green-400", raw: "74, 222, 128" },
  indigo: {
    bg: "bg-indigo-500/20",
    text: "text-indigo-400",
    raw: "129, 140, 248",
  },
  purple: {
    bg: "bg-purple-500/20",
    text: "text-purple-400",
    raw: "167, 139, 250",
  },
  yellow: {
    bg: "bg-yellow-500/20",
    text: "text-yellow-400",
    raw: "250, 204, 21",
  },
  orange: {
    bg: "bg-orange-500/20",
    text: "text-orange-400",
    raw: "251, 146, 60",
  },
  teal: { bg: "bg-teal-500/20", text: "text-teal-400", raw: "45, 212, 191" },
  red: { bg: "bg-red-500/20", text: "text-red-400", raw: "248, 113, 113" },
};

interface CardProps {
  value?: string;
  label?: string;
  icon?: string;
  color?: string;
  isLoading?: boolean;
}

function Card({
  value,
  label,
  icon,
  color = "blue",
  isLoading = false,
}: CardProps) {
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
      <div className="w-full h-32 md:h-28 p-0.5 rounded-xl bg-zinc-900/95">
        <div className="w-full h-full rounded-[10px] flex items-center p-4 gap-4 animate-pulse">
          <div className="bg-zinc-800/80 w-16 h-16 p-4 rounded-xl" />
          <div className="text-right flex-1 space-y-2">
            <div className="h-9 bg-zinc-800/80 rounded w-3/4 ml-auto" />
            <div className="h-4 bg-zinc-800/80 rounded w-1/2 ml-auto" />
          </div>
        </div>
      </div>
    );
  }

  const IconComponent = icons[icon!] || Users;

  return (
    <div
      ref={cardRef}
      className="group relative w-full h-32 md:h-28 p-0.5 rounded-xl overflow-hidden"
    >
      <div
        className="absolute inset-0 rounded-xl opacity-0 group-hover:opacity-100 transition-opacity duration-300"
        style={
          {
            background: `radial-gradient(400px circle at var(--mouse-x) var(--mouse-y), rgba(${colorSet.raw}, 0.3), transparent 40%)`,
          } as React.CSSProperties
        }
      />
      <div className="relative w-full h-full bg-zinc-900/95 rounded-[10px] flex items-center p-4 gap-4">
        <div className={`${colorSet.bg} p-4 rounded-xl`}>
          <IconComponent size={32} className={colorSet.text} />
        </div>
        <div className="text-right flex-1">
          <p className="text-4xl font-bold text-white">{value}</p>
          <p className="text-sm text-gray-400">{label}</p>
        </div>
      </div>
    </div>
  );
}

export default Card;
