"use client";
import React, { useState, useRef, useEffect } from "react";
import Image from "next/image";
import SimpleSheet from "@/components/ui/SimpleSheet";
import InlineEdit from "@/components/ui/InlineEdit";
import { Button } from "@/components/ui/button";
import { Calendar } from "@/components/ui/calendar";
import SimplePopover from "@/components/ui/SimplePopover";
import CustomCalendarIcon from "@/components/CustomCalendarIcon";
import { DollarSign } from "lucide-react";
import TimePicker from "@/components/ui/TimePicker";

interface CreateElectionSheetProps {
  open: boolean;
  onClose: () => void;
}

const CreateElectionSheet: React.FC<CreateElectionSheetProps> = ({
  open,
  onClose,
}) => {
  const [electionData, setElectionData] = useState({
    title: "Untitled Election",
    fee: "Free",
    description: "A simple description about the election.",
  });
  const [date, setDate] = useState<Date | undefined>(new Date());
  const [imageUrl, setImageUrl] = useState(
    "https://i.pinimg.com/1200x/67/cb/45/67cb45e135b3a9accb27cacc1f2e6595.jpg"
  );
  const fileInputRef = useRef<HTMLInputElement>(null);
  const [isDateTimePopoverOpen, setIsDateTimePopoverOpen] = useState(false);
  const [popoverView, setPopoverView] = useState<"calendar" | "time">(
    "calendar"
  );

  const handlePopoverOpenChange = (open: boolean) => {
    if (open) {
      setPopoverView("calendar");
    }
    setIsDateTimePopoverOpen(open);
  };

  const handleDataChange = (
    field: keyof typeof electionData,
    value: string
  ) => {
    setElectionData((prev) => ({ ...prev, [field]: value }));
  };

  const handleImageClick = () => {
    fileInputRef.current?.click();
  };

  const handleImageChange = (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    if (file) {
      setImageUrl(URL.createObjectURL(file));
    }
  };

  const handleDateSelect = (selectedDate: Date | undefined) => {
    if (selectedDate) {
      const newDate = new Date(date || new Date());
      newDate.setFullYear(selectedDate.getFullYear(), selectedDate.getMonth(), selectedDate.getDate());
      setDate(newDate);
    }
    setPopoverView("time");
  };

  const handleTimeSelect = (selectedTime: Date) => {
    setDate(selectedTime);
  };
  
  const handleDateTimeDone = () => {
    setIsDateTimePopoverOpen(false);
  }

  return (
    <SimpleSheet open={open} onClose={onClose}>
      <div className="p-8 text-white flex flex-col gap-10 h-full bg-zinc-900 overflow-y-auto main-content-scroll">
        {/* Image Uploader */}
        <div
          className="relative w-full h-64 rounded-lg overflow-hidden cursor-pointer group"
          onClick={handleImageClick}
        >
          <Image
            src={imageUrl}
            alt="Election Image"
            fill
            className="object-cover transition-transform duration-300 group-hover:scale-105"
          />
          <div className="absolute inset-0 bg-black/30 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity">
            <p>Click to change image</p>
          </div>
          <input
            type="file"
            ref={fileInputRef}
            onChange={handleImageChange}
            accept="image/*"
            className="hidden"
          />
        </div>

        <div className="flex flex-col gap-6">
          <InlineEdit
            value={electionData.title}
            onValueChange={(val) => handleDataChange("title", val)}
            className="text-4xl font-bold text-white"
          />

          <div className="flex flex-col sm:flex-row gap-8 text-gray-300">
            {/* Date Picker */}
            <SimplePopover
              open={isDateTimePopoverOpen}
              onOpenChange={handlePopoverOpenChange}
              trigger={
                <div className="flex items-center gap-4 cursor-pointer">
                  <CustomCalendarIcon date={date || new Date()} />
                  <div>
                    <p className="font-semibold text-lg text-gray-200">
                      {date
                        ? date.toLocaleDateString("en-US", {
                            weekday: "long",
                            month: "long",
                            day: "numeric",
                          })
                        : "Select Date"}
                    </p>
                    <p className="text-gray-400">
                      {date
                        ? date.toLocaleTimeString("en-US", {
                            hour: "numeric",
                            minute: "numeric",
                            hour12: true,
                          })
                        : "Select Time"}
                    </p>
                  </div>
                </div>
              }
              contentClassName="w-auto"
              content={
                <div className="bg-zinc-900 rounded-lg">
                  {popoverView === "calendar" ? (
                    <Calendar
                      mode="single"
                      selected={date}
                      onSelect={handleDateSelect}
                      initialFocus
                    />
                  ) : (
                    <TimePicker
                      date={date || new Date()}
                      onTimeSelect={handleTimeSelect}
                    />
                  )}
                  <div className="p-2 border-t border-gray-700">
                    <Button onClick={handleDateTimeDone} className="w-full">Done</Button>
                  </div>
                </div>
              }
            />
            {/* Fee */}
            <div className="flex items-center gap-4">
              <div className="w-10 h-10 bg-blue-600/20 rounded-lg flex items-center justify-center shrink-0">
                <DollarSign className="w-5 h-5 text-blue-600" />
              </div>
              <div>
                <InlineEdit
                  value={electionData.fee}
                  onValueChange={(val) => handleDataChange("fee", val)}
                  className="font-semibold text-lg text-gray-200"
                  inputClassName="text-lg"
                />
                <p className="text-gray-400">Registration Fee</p>
              </div>
            </div>
          </div>

          <div>
            <h3 className="text-xl font-bold text-white mb-2">Description</h3>
            <InlineEdit
              value={electionData.description}
              onValueChange={(val) => handleDataChange("description", val)}
              className="text-base text-gray-400 leading-relaxed"
              inputClassName="text-base"
            />
          </div>
        </div>

        <div className="mt-auto flex justify-end gap-4">
          <Button onClick={onClose} className="w-full sm:w-auto">
            Done
          </Button>
        </div>
      </div>
    </SimpleSheet>
  );
};

export default CreateElectionSheet;
