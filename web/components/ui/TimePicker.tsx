"use client";
import React, { useState, useEffect } from "react";
import { cn } from "@/lib/utils";

interface TimePickerProps {
  date: Date;
  onTimeSelect: (date: Date) => void;
  className?: string;
}

export default function TimePicker({
  date,
  onTimeSelect,
  className,
}: TimePickerProps) {
  const [hour, setHour] = useState(date.getHours().toString().padStart(2, "0"));
  const [minute, setMinute] = useState(
    date.getMinutes().toString().padStart(2, "0")
  );

  useEffect(() => {
    const newDate = new Date(date);
    let numHour = parseInt(hour, 10);
    if (isNaN(numHour)) numHour = 0;
    newDate.setHours(numHour);

    let numMinute = parseInt(minute, 10);
    if (isNaN(numMinute)) numMinute = 0;
    newDate.setMinutes(numMinute);

    if (newDate.getTime() !== date.getTime()) {
      onTimeSelect(newDate);
    }
  }, [hour, minute, date, onTimeSelect]);

  const handleHourChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const val = e.target.value;
    if (val === "") {
      setHour("");
      return;
    }
    const numVal = parseInt(val, 10);
    if (!isNaN(numVal) && numVal >= 0 && numVal <= 23) {
      setHour(val);
    }
  };

  const handleMinuteChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const val = e.target.value;
    if (val === "") {
      setMinute("");
      return;
    }
    const numVal = parseInt(val, 10);
    if (!isNaN(numVal) && numVal >= 0 && numVal <= 59) {
      setMinute(val);
    }
  };

  return (
    <div className={cn("p-4", className)}>
      <div className="flex items-center justify-center gap-1">
        <input
          type="text"
          maxLength={2}
          value={hour}
          onChange={handleHourChange}
          onFocus={(e) => e.target.select()}
          className="w-16 text-3xl text-center bg-zinc-800 rounded p-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
          placeholder="HH"
        />
        <span className="text-3xl font-bold pb-1">:</span>
        <input
          type="text"
          maxLength={2}
          value={minute}
          onChange={handleMinuteChange}
          onFocus={(e) => e.target.select()}
          className="w-16 text-3xl text-center bg-zinc-800 rounded p-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
          placeholder="MM"
        />
      </div>
    </div>
  );
}
