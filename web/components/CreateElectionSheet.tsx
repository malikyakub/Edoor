"use client";
import React, { useState, useRef } from "react";
import Image from "next/image";
import SimpleSheet from "@/components/ui/SimpleSheet";
import InlineEdit from "@/components/ui/InlineEdit";
import { Button } from "@/components/ui/button";
import { Calendar } from "@/components/ui/calendar";
import SimplePopover from "@/components/ui/SimplePopover";
import CustomCalendarIcon from "@/components/CustomCalendarIcon";
import { DollarSign } from "lucide-react";
import TimePicker from "@/components/ui/TimePicker";
import { useProfiles } from "@/lib/hooks/useProfiles";
import { useElections } from "@/lib/hooks/useElections";
import { useMutation, useQuery } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import type { Faculty, Department } from "@/lib/hooks/useProfiles";

interface CreateElectionSheetProps {
  open: boolean;
  onClose: () => void;
}

const CreateElectionSheet: React.FC<CreateElectionSheetProps> = ({
  open,
  onClose,
}) => {
  const [electionName, setElectionName] = useState("New Election");
  const [electionData, setElectionData] = useState({
    position: "Untitled Position",
    description: "A simple description about the election.",
    registration_fee: "Free",
  });
  const [startDate, setStartDate] = useState<Date | undefined>(new Date());
  const [endDate, setEndDate] = useState<Date | undefined>(new Date());
  const [isPublic, setIsPublic] = useState(true);
  const [faculty, setFaculty] = useState("all");
  const [department, setDepartment] = useState("all");
  const [imageUrl, setImageUrl] = useState(
    "https://i.pinimg.com/1200x/67/cb/45/67cb45e135b3a9accb27cacc1f2e6595.jpg"
  );
  const [imageFile, setImageFile] = useState<File | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);
  const [isStartDateTimePopoverOpen, setIsStartDateTimePopoverOpen] =
    useState(false);
  const [startPopoverView, setStartPopoverView] = useState<"calendar" | "time">(
    "calendar"
  );
  const [isEndDateTimePopoverOpen, setIsEndDateTimePopoverOpen] =
    useState(false);
  const [endPopoverView, setEndPopoverView] = useState<"calendar" | "time">(
    "calendar"
  );

  const { getAllFaculties, getDepartmentsByFacultyId } = useProfiles();

  const { data: facultiesData } = useQuery({
    queryKey: ["faculties"],
    queryFn: async () => {
      const { data, err } = await getAllFaculties();
      if (err) {
        console.error("Error fetching faculties:", err);
        return [];
      }
      return data;
    },
  });

  const { data: departmentsData } = useQuery({
    queryKey: ["departments", faculty],
    queryFn: async () => {
      if (faculty === "all") return [];
      const { data, err } = await getDepartmentsByFacultyId(faculty);
      if (err) {
        console.error("Error fetching departments:", err);
        return [];
      }
      return data;
    },
    enabled: faculty !== "all",
  });

  const { createElection } = useElections();

  const createElectionMutation = useMutation({
    mutationFn: createElection,
    onSuccess: () => {
      onClose(); // Close the sheet on success
      // Potentially show a success toast
    },
    onError: (err) => {
      console.error("Error creating election:", err);
      // Potentially show an error toast
    },
  });

  const handleStartPopoverOpenChange = (open: boolean) => {
    if (open) {
      setStartPopoverView("calendar");
    }
    setIsStartDateTimePopoverOpen(open);
  };

  const handleEndPopoverOpenChange = (open: boolean) => {
    if (open) {
      setEndPopoverView("calendar");
    }
    setIsEndDateTimePopoverOpen(open);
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
      setImageFile(file);
      setImageUrl(URL.createObjectURL(file));
    }
  };

  const handleStartDateSelect = (selectedDate: Date | undefined) => {
    if (selectedDate) {
      const newDate = new Date(startDate || new Date());
      newDate.setFullYear(
        selectedDate.getFullYear(),
        selectedDate.getMonth(),
        selectedDate.getDate()
      );
      setStartDate(newDate);
    }
    setStartPopoverView("time");
  };

  const handleStartTimeSelect = (selectedTime: Date) => {
    setStartDate(selectedTime);
  };

  const handleEndDateSelect = (selectedDate: Date | undefined) => {
    if (selectedDate) {
      const newDate = new Date(endDate || new Date());
      newDate.setFullYear(
        selectedDate.getFullYear(),
        selectedDate.getMonth(),
        selectedDate.getDate()
      );
      setEndDate(newDate);
    }
    setEndPopoverView("time");
  };

  const handleEndTimeSelect = (selectedTime: Date) => {
    setEndDate(selectedTime);
  };

  const handleDateTimeDone = () => {
    setIsStartDateTimePopoverOpen(false);
    setIsEndDateTimePopoverOpen(false);
  };

  const handleSubmit = async () => {
    if (!startDate || !endDate) {
      console.error("Start date and end date are required.");
      return;
    }

    let finalImageUrl = imageUrl;
    if (imageFile) {
      const { data: user } = await supabase.auth.getUser();
      if (!user) {
        console.error("User not authenticated to upload image.");
        return;
      }

      const filePath = `${user.user?.id}/${Date.now()}_${imageFile.name}`;
      const { error: uploadError } = await supabase.storage
        .from("elections")
        .upload(filePath, imageFile);

      if (uploadError) {
        console.error("Error uploading image:", uploadError);
        return;
      }

      const { data: publicUrlData } = supabase.storage
        .from("elections")
        .getPublicUrl(filePath);

      finalImageUrl = publicUrlData.publicUrl;
    }

    const registrationFee =
      electionData.registration_fee === "Free"
        ? 0
        : parseFloat(electionData.registration_fee);

    createElectionMutation.mutate({
      name: electionName,
      title: electionData.position,
      description: electionData.description,
      image_url: finalImageUrl,
      start_date: startDate.toISOString(),
      end_date: endDate.toISOString(),
      registration_fee: isNaN(registrationFee) ? 0 : registrationFee,
      is_public: isPublic,
      faculty_id: !isPublic && faculty !== "all" ? faculty : undefined,
      department_id: !isPublic && department !== "all" ? department : undefined,
    });
  };

  return (
    <SimpleSheet open={open} onClose={onClose}>
      <div className="p-8 text-white flex flex-col gap-10 h-full bg-zinc-900 overflow-y-auto main-content-scroll">
        {/* Image Uploader */}
        <div
          className="relative w-full h-[50vh] rounded-lg overflow-hidden cursor-pointer group"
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

        {/* Form Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-x-8 gap-y-10">
          <div className="md:col-span-2">
            <h3 className="text-xl font-bold text-white mb-2">Election Name</h3>
            <InlineEdit
              value={electionName}
              onValueChange={setElectionName}
              className="text-4xl font-bold text-white"
            />
          </div>

          <div className="md:col-span-2">
            <h3 className="text-xl font-bold text-white mb-2">Position</h3>
            <InlineEdit
              value={electionData.position}
              onValueChange={(val) => handleDataChange("position", val)}
              className="text-2xl font-bold text-white"
            />
          </div>

          {/* Start Date Picker */}
          <div className="flex items-center gap-4 text-gray-300">
            <SimplePopover
              open={isStartDateTimePopoverOpen}
              onOpenChange={handleStartPopoverOpenChange}
              trigger={
                <div className="flex items-center gap-4 cursor-pointer">
                  <CustomCalendarIcon date={startDate || new Date()} />
                  <div>
                    <p className="font-semibold text-lg text-gray-200">
                      {startDate
                        ? startDate.toLocaleDateString("en-US", {
                            weekday: "long",
                            month: "long",
                            day: "numeric",
                          })
                        : "Select Start Date"}
                    </p>
                    <p className="text-gray-400">
                      {startDate
                        ? startDate.toLocaleTimeString("en-US", {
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
                  {startPopoverView === "calendar" ? (
                    <Calendar
                      mode="single"
                      selected={startDate}
                      onSelect={handleStartDateSelect}
                      initialFocus
                    />
                  ) : (
                    <TimePicker
                      date={startDate || new Date()}
                      onTimeSelect={handleStartTimeSelect}
                    />
                  )}
                  <div className="p-2 border-t border-gray-700">
                    <Button onClick={handleDateTimeDone} className="w-full">
                      Done
                    </Button>
                  </div>
                </div>
              }
            />
          </div>

          {/* End Date Picker */}
          <div className="flex items-center gap-4 text-gray-300">
            <SimplePopover
              open={isEndDateTimePopoverOpen}
              onOpenChange={handleEndPopoverOpenChange}
              trigger={
                <div className="flex items-center gap-4 cursor-pointer">
                  <CustomCalendarIcon date={endDate || new Date()} />
                  <div>
                    <p className="font-semibold text-lg text-gray-200">
                      {endDate
                        ? endDate.toLocaleDateString("en-US", {
                            weekday: "long",
                            month: "long",
                            day: "numeric",
                          })
                        : "Select End Date"}
                    </p>
                    <p className="text-gray-400">
                      {endDate
                        ? endDate.toLocaleTimeString("en-US", {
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
                  {endPopoverView === "calendar" ? (
                    <Calendar
                      mode="single"
                      selected={endDate}
                      onSelect={handleEndDateSelect}
                      initialFocus
                    />
                  ) : (
                    <TimePicker
                      date={endDate || new Date()}
                      onTimeSelect={handleEndTimeSelect}
                    />
                  )}
                  <div className="p-2 border-t border-gray-700">
                    <Button onClick={handleDateTimeDone} className="w-full">
                      Done
                    </Button>
                  </div>
                </div>
              }
            />
          </div>

          {/* Public/Private Toggle */}
          <div className="flex items-center gap-4 text-gray-300">
            <div className="w-10 h-10 bg-blue-600/20 rounded-lg flex items-center justify-center shrink-0">
              <button
                onClick={() => setIsPublic(!isPublic)}
                className="w-full h-full flex items-center justify-center"
              >
                {isPublic ? "🌐" : "🔒"}
              </button>
            </div>
            <div>
              <p className="font-semibold text-lg text-gray-200">
                {isPublic ? "Public" : "Private"}
              </p>
              <p className="text-gray-400">Election Visibility</p>
            </div>
          </div>

          {/* Fee */}
          <div className="flex items-center gap-4 text-gray-300">
            <div className="w-10 h-10 bg-blue-600/20 rounded-lg flex items-center justify-center shrink-0">
              <DollarSign className="w-5 h-5 text-blue-600" />
            </div>
            <div>
              <InlineEdit
                value={electionData.registration_fee}
                onValueChange={(val) =>
                  handleDataChange("registration_fee", val)
                }
                className="font-semibold text-lg text-gray-200"
                inputClassName="text-lg"
              />
              <p className="text-gray-400">Registration Fee</p>
            </div>
          </div>

          {!isPublic && (
            <>
              {/* Faculty Select */}
              <div className="flex flex-col gap-2 w-full">
                <label htmlFor="faculty-select" className="text-gray-400">
                  Faculty
                </label>
                <Select
                  value={faculty}
                  onValueChange={(value) => {
                    setFaculty(value);
                    setDepartment("all"); // Reset department when faculty changes
                  }}
                >
                  <SelectTrigger
                    id="faculty-select"
                    className="bg-zinc-800 border-gray-700"
                  >
                    <SelectValue placeholder="Select a faculty" />
                  </SelectTrigger>
                  <SelectContent className="bg-zinc-800 border-gray-700 text-white">
                    <SelectGroup>
                      <SelectLabel>Faculties</SelectLabel>
                      <SelectItem value="all">All Faculties</SelectItem>
                      {facultiesData?.map((f: Faculty) => (
                        <SelectItem key={f.id} value={f.id}>
                          {f.name}
                        </SelectItem>
                      ))}
                    </SelectGroup>
                  </SelectContent>
                </Select>
              </div>

              {/* Department Select */}
              <div className="flex flex-col gap-2 w-full">
                <label htmlFor="department-select" className="text-gray-400">
                  Department
                </label>
                <Select
                  value={department}
                  onValueChange={setDepartment}
                  disabled={faculty === "all"}
                >
                  <SelectTrigger
                    id="department-select"
                    className="bg-zinc-800 border-gray-700"
                  >
                    <SelectValue placeholder="Select a department" />
                  </SelectTrigger>
                  <SelectContent className="bg-zinc-800 border-gray-700 text-white">
                    <SelectGroup>
                      <SelectLabel>Departments</SelectLabel>
                      <SelectItem value="all">All Departments</SelectItem>
                      {departmentsData?.map((d: Department) => (
                        <SelectItem key={d.id} value={d.id}>
                          {d.name}
                        </SelectItem>
                      ))}
                    </SelectGroup>
                  </SelectContent>
                </Select>
              </div>
            </>
          )}
          
          <div className="md:col-span-2">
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
          <Button
            onClick={handleSubmit}
            className="w-full sm:w-auto"
            disabled={createElectionMutation.isPending}
          >
            {createElectionMutation.isPending
              ? "Creating..."
              : "Create Election"}
          </Button>
        </div>
      </div>
    </SimpleSheet>
  );
};

export default CreateElectionSheet;
