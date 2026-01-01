export interface Election {
  id: string;
  name: string;
  title: string;
  image_url?: string;
  start_date: string;
  end_date?: string;
  description?: string;
  registration_fee?: number;
  status?: "upcoming" | "active" | "completed";
  is_public?: boolean;
  created_by?: string; // uuid
  total_votes?: number;
  eligible_voters?: number;
  created_at?: string;
  updated_at?: string;
  [key: string]: unknown;
}

export interface Candidate {
  id: string;
  election_id: string;
  name: string;
  faculty?: string;
  bio?: string;
  image_url?: string;
  position?: string;
  created_at?: string;
  updated_at?: string;
  [key: string]: unknown;
}
