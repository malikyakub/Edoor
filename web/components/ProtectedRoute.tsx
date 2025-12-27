"use client";

import { useAuthState } from "@/lib/providers/AuthProvider";
import { usePathname } from "next/navigation";
import Image from "next/image";

export function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuthState();
  const pathname = usePathname();

  // Don't protect login page
  if (pathname === "/login") {
    return <>{children}</>;
  }

  // Show loading state while checking auth
  if (loading) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-zinc-50 dark:bg-black">
        <div className="text-center">
          <Image
            src="/Asset 3.svg"
            alt="Loading"
            width={120}
            height={146}
            className="animate-blink"
            priority
          />
        </div>
      </div>
    );
  }

  // If no user and not on login page, redirect will happen in AuthProvider
  if (!user && pathname !== "/login") {
    return null;
  }

  return <>{children}</>;
}

