"use client";

import { usePathname, useRouter, useSearchParams } from 'next/navigation';
import { useEffect, useState } from 'react';
import CreateElectionSheet from './CreateElectionSheet';
import { QueryProvider } from '@/lib/providers/QueryProvider';
import { AuthProvider } from '@/lib/providers/AuthProvider';
import { ProtectedRoute } from './ProtectedRoute';

export default function RootLayoutClient({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const [isSheetOpen, setSheetOpen] = useState(false);

  useEffect(() => {
    setSheetOpen(searchParams.get('new_election') === 'true');
  }, [searchParams]);

  const handleClose = () => {
    const newParams = new URLSearchParams(searchParams.toString());
    newParams.delete('new_election');
    const newQueryString = newParams.toString();
    router.push(`${pathname}${newQueryString ? `?${newQueryString}` : ''}`);
  };
  
  return (
    <QueryProvider>
      <AuthProvider>
        <ProtectedRoute>
          {children}
          <CreateElectionSheet open={isSheetOpen} onClose={handleClose} />
        </ProtectedRoute>
      </AuthProvider>
    </QueryProvider>
  );
}
