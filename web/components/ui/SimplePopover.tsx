"use client";
import React, { useState, useRef, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';

interface SimplePopoverProps {
  trigger: React.ReactNode;
  content: React.ReactNode;
  onOpenChange?: (open: boolean) => void;
  open?: boolean;
  contentClassName?: string;
}

export default function SimplePopover({ 
  trigger, 
  content, 
  open: controlledOpen, 
  onOpenChange,
  contentClassName 
}: SimplePopoverProps) {
  const [isInternalOpen, setInternalOpen] = useState(false);
  const popoverRef = useRef<HTMLDivElement>(null);

  const isOpen = controlledOpen !== undefined ? controlledOpen : isInternalOpen;
  const setOpen = onOpenChange || setInternalOpen;

  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (popoverRef.current && !popoverRef.current.contains(event.target as Node)) {
        setOpen(false);
      }
    };
    if (isOpen) {
      document.addEventListener('mousedown', handleClickOutside);
    }
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
    };
  }, [isOpen, setOpen]);

  return (
    <div ref={popoverRef} className="relative">
      <div onClick={() => setOpen(!isOpen)} className="cursor-pointer">
        {trigger}
      </div>
      <AnimatePresence>
        {isOpen && (
          <motion.div
            initial={{ opacity: 0, y: 10, scale: 0.95 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 10, scale: 0.95 }}
            transition={{ duration: 0.15, ease: "easeInOut" }}
            className={`absolute z-50 mt-2 w-auto bg-zinc-900 border border-gray-700 rounded-lg shadow-xl ${contentClassName}`}
          >
            {content}
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
