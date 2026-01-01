"use client";
import React from "react";
import Link from "next/link";
import Image from "next/image";
import {
  LayoutDashboard,
  Vote,
  Users,
  Twitter,
  Facebook,
  Instagram,
} from "lucide-react";

function Footer() {
  const navLinks = [
    { name: "Home", href: "/", icon: LayoutDashboard },
    { name: "Elections", href: "/elections", icon: Vote },
    { name: "Candidates", href: "/candidates", icon: Users },
  ];

  const socialLinks = [
    { name: "Twitter", icon: Twitter, href: "#" },
    { name: "Facebook", icon: Facebook, href: "#" },
    { name: "Instagram", icon: Instagram, href: "#" },
  ];

  return (
    <footer className="border-t mt-12 mb-8">
      <div className="mx-auto flex max-w-5xl items-center justify-between px-4 pt-6">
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

        <div className="text-sm text-neutral-500 dark:text-neutral-400">
          © {new Date().getFullYear()} Edoor. All rights reserved.
        </div>

        <div className="flex items-center gap-4">
          {socialLinks.map((link) => (
            <Link key={link.name} href={link.href} passHref>
              <button className="p-2 rounded-full transition-colors">
                <link.icon className="h-5 w-5 text-neutral-600 dark:text-neutral-300 hover:text-black dark:hover:text-white" />
              </button>
            </Link>
          ))}
        </div>
      </div>
    </footer>
  );
}

export default Footer;
