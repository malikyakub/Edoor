"use client";
import React, { useState, useEffect } from "react";
import Link from "next/link";
import Image from "next/image";
import { LayoutDashboard, Vote, Users, Search, Bell } from "lucide-react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";

const Clock = () => {
  const [time, setTime] = useState("");

  useEffect(() => {
    const updateClock = () => {
      const now = new Date();
      const options: Intl.DateTimeFormatOptions = {
        hour: "numeric",
        minute: "numeric",
        hour12: true,
      };
      const timeString = new Intl.DateTimeFormat("en-US", options).format(now);
      setTime(timeString);
    };

    updateClock();
    const timerId = setInterval(updateClock, 60000); // Update every minute

    return () => clearInterval(timerId);
  }, []);

  return (
    <div className="hidden sm:block text-sm text-neutral-500 dark:text-neutral-400">{time}</div>
  );
};

interface HeaderProps {
  scrollContainerRef?: React.RefObject<HTMLElement | null>;
}

function Header({ scrollContainerRef }: HeaderProps) {
  const [scrolled, setScrolled] = useState(false);
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();

  useEffect(() => {
    const handleScroll = () => {
      if (scrollContainerRef?.current) {
        setScrolled(scrollContainerRef.current.scrollTop > 10);
      } else {
        // Fallback for window scroll if no specific container is provided
        setScrolled(window.scrollY > 10);
      }
    };

    const container = scrollContainerRef?.current || window;

    container.addEventListener("scroll", handleScroll);
    handleScroll(); 

    return () => container.removeEventListener("scroll", handleScroll);
  }, [scrollContainerRef]);

  const handleCreateElectionClick = () => {
    const newParams = new URLSearchParams(searchParams.toString());
    newParams.set('new_election', 'true');
    router.push(`${pathname}?${newParams.toString()}`);
  };

  const navLinks = [
    { name: "Home", href: "/", icon: LayoutDashboard },
    { name: "Elections", href: "/elections", icon: Vote },
    { name: "Candidates", href: "/candidates", icon: Users },
  ];

  return (
    <header className={`fixed top-0 left-0 right-0 z-50 transition-all duration-200 border-b ${
      scrolled
        ? 'border-gray-800/50 bg-white/60 backdrop-blur-sm dark:bg-black/60'
        : 'border-transparent'
    }`}>
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4">
        <div className="flex items-center gap-6">
          <Link href="/" className="flex items-center">
            <Image
              src="/Asset 2.svg"
              alt="Edoor Logo"
              width={100}
              height={100}
              className="h-8 w-auto"
              priority
            />
          </Link>
          <nav className="flex items-center gap-6">
            {navLinks.map((link) => (
              <Link
                key={link.name}
                href={link.href}
                className="flex items-center gap-2 text-sm font-medium text-neutral-600 hover:text-black dark:text-neutral-300 dark:hover:text-white transition-colors"
              >
                <link.icon className="h-4 w-4" />
                <span className="hidden sm:block">{link.name}</span>
              </Link>
            ))}
          </nav>
        </div>

        <div className="flex items-center gap-2">
          <Clock />
          <button
            onClick={handleCreateElectionClick}
            className="flex text-sm font-bold text-neutral-600 dark:text-neutral-300 hover:text-black dark:hover:text-white transition-colors cursor-pointer"
          >
            Create Election
          </button>
          <button className="p-2 rounded-full transition-colors">
            <Search className="h-5 w-5 text-neutral-600 dark:text-neutral-300 hover:text-black dark:hover:text-white" />
          </button>
          <button className="p-2 rounded-full transition-colors">
            <Bell className="h-5 w-5 text-neutral-600 dark:text-neutral-300 hover:text-black dark:hover:text-white" />
          </button>
          <Image
            src="https://i.pinimg.com/736x/34/5b/d4/345bd49a51c06d374dc173aa88259720.jpg"
            alt="User Avatar"
            width={32}
            height={32}
            className="rounded-full"
          />
        </div>
      </div>
    </header>
  );
}

export default Header;
