import fs from "fs";
import path from "path";

interface Election {
  name: string;
  title: string;
  imageUrl: string;
  date: string;
  description: string;
  faculty?: string;
  registration_fee?: number;
}

interface Candidate {
  name: string;
  faculty: string;
  imageUrl: string;
  about: string;
}

export async function getElectionData() {
  const electionsFilePath = path.join(process.cwd(), "public/data/elections.json");
  const electionsJsonData = fs.readFileSync(electionsFilePath, "utf-8");
  const elections: Election[] = JSON.parse(electionsJsonData);

  const candidatesFilePath = path.join(process.cwd(), "public/data/candidates.json");
  const candidatesJsonData = fs.readFileSync(candidatesFilePath, "utf-8");
  const candidates: Candidate[] = JSON.parse(candidatesJsonData);

  // For now, using the first election as sample data as before
  const election = elections[0];

  return { election, candidates };
}
