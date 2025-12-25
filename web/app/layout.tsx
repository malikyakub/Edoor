import type { Metadata } from "next";
import "./globals.css";
import RootLayoutClient from "@/components/RootLayoutClient";
import React from "react";

export const metadata: Metadata = {
  title: "Admin Panel",
  description: "Admin panel for eCodeey",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>
        <React.Suspense fallback={null}>
          <RootLayoutClient>{children}</RootLayoutClient>
        </React.Suspense>
      </body>
    </html>
  );
}
