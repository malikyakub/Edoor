"use client";
import React, { useState, useRef } from "react";
import Image from "next/image";
import SimpleSheet from "@/components/ui/SimpleSheet";
import InlineEdit from "@/components/ui/InlineEdit";
import { Button } from "@/components/ui/button";
import { useCandidates } from "@/lib/hooks/useCandidates";
import { useMutation } from "@tanstack/react-query";
import { supabase } from "@/lib/supabase/client";
import type { Candidate } from "@/lib/types";

interface CreateCandidateSheetProps {
  open: boolean;
  onClose: () => void;
  electionId: string;
  electionName: string;
  onCandidateCreated: (candidate: Candidate) => void;
}

const CreateCandidateSheet: React.FC<CreateCandidateSheetProps> = ({
  open,
  onClose,
  electionId,
  electionName,
  onCandidateCreated,
}) => {
  const [candidateName, setCandidateName] = useState("Candidate Name");
  const [candidateFaculty, setCandidateFaculty] = useState("Faculty");
  const [candidateAbout, setCandidateAbout] = useState("A short bio about the candidate.");
  const [imageUrl, setImageUrl] = useState(
    "https://i.pinimg.com/1200x/67/cb/45/67cb45e135b3a9accb27cacc1f2e6595.jpg"
  );
  const [imageFile, setImageFile] = useState<File | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const { createCandidate } = useCandidates();

  const createCandidateMutation = useMutation({
    mutationFn: createCandidate,
    onSuccess: (data) => {
      if (data.data) {
        onCandidateCreated(data.data);
      }
      onClose();
    },
    onError: (err) => {
      console.error("Error creating candidate:", err);
    },
  });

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

  const handleSubmit = async () => {
    console.log("handleSubmit called");
    let finalImageUrl = imageUrl;
    if (imageFile) {
      console.log("imageFile exists, uploading...");
      const { data, error: authError } = await supabase.auth.getUser();
      if (authError || !data.user) {
        console.error("User not authenticated to upload image.", authError);
        return;
      }
      const user = data.user;
      console.log("User authenticated:", user.id);

      // Ensure we always have a safe string before calling replace, in case electionName is undefined
      const safeElectionName = electionName ?? "election";
      const sanitizedElectionName = safeElectionName.replace(/[^a-zA-Z0-9]/g, "_");
      const sanitizedCandidateName = candidateName.replace(/[^a-zA-Z0-9]/g, '_');
      const fileExtension = imageFile.name.split('.').pop();
      const filePath = `${sanitizedElectionName}/${sanitizedCandidateName}/${Date.now()}.${fileExtension}`;
      
      console.log("Uploading to path:", filePath);

      const { error: uploadError } = await supabase.storage
        .from("candidates")
        .upload(filePath, imageFile);

      if (uploadError) {
        console.error("Error uploading image:", uploadError);
        return;
      }

      console.log("Upload successful");

      const { data: publicUrlData } = supabase.storage
        .from("candidates")
        .getPublicUrl(filePath);

      finalImageUrl = publicUrlData.publicUrl;
      console.log("Public URL:", finalImageUrl);
    }

    const candidatePayload = {
      election_id: electionId,
      name: candidateName,
      faculty: candidateFaculty,
      about: candidateAbout,
      image_url: finalImageUrl,
    };

    console.log("Calling createCandidate mutation with payload:", candidatePayload);
    createCandidateMutation.mutate(candidatePayload);
  };

  return (
    <SimpleSheet open={open} onClose={onClose}>
      <div className="p-8 text-white flex flex-col gap-10 h-full bg-zinc-900 overflow-y-auto main-content-scroll">
        <div className="flex flex-col md:flex-row gap-8 items-end">
          {/* Left side: Image */}
          <div
            className="w-full md:w-1/3 aspect-3/4 relative rounded-lg overflow-hidden cursor-pointer group"
            onClick={handleImageClick}
          >
            <Image
              src={imageUrl}
              alt="Candidate Image"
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

          {/* Right side: Name and Faculty */}
          <div className="w-full md:w-2/3 flex flex-col gap-4">
            <div>
              <h3 className="text-xl font-bold text-white mb-2">Candidate Name</h3>
              <InlineEdit
                value={candidateName}
                onValueChange={setCandidateName}
                className="text-3xl font-bold text-white"
              />
            </div>
            <div>
              <h3 className="text-xl font-bold text-white mb-2">Faculty</h3>
              <InlineEdit
                value={candidateFaculty}
                onValueChange={setCandidateFaculty}
                className="text-xl text-gray-300"
              />
            </div>
          </div>
        </div>

        {/* Bottom: Bio */}
        <div className="mt-8">
          <h3 className="text-xl font-bold text-white mb-2">About</h3>
          <InlineEdit
            value={candidateAbout}
            onValueChange={setCandidateAbout}
            className="text-base text-gray-400 leading-relaxed"
            isTextarea={true}
          />
        </div>

        <div className="mt-auto flex justify-end gap-4">
          <Button
            onClick={handleSubmit}
            className="w-full sm:w-auto"
            disabled={createCandidateMutation.isPending}
          >
            {createCandidateMutation.isPending
              ? "Creating..."
              : "Create Candidate"}
          </Button>
        </div>
      </div>
    </SimpleSheet>
  );
};

export default CreateCandidateSheet;
