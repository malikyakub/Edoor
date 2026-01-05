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
  faculty_name?: string;
  department_name?: string;
  allowed_faculties?: string[]; // Array of faculty names for private elections
  allowed_departments?: string[]; // Array of department names for private elections
  allowed_faculty_ids?: string[]; // Array of faculty IDs for private elections
  allowed_department_ids?: string[]; // Array of department IDs for private elections
  [key: string]: unknown;
}

export interface Candidate {
  id: string;
  election_id: string;
  name: string;
  faculty?: string;
  about?: string;
  image_url?: string;
  position?: string;
  created_at?: string;
  updated_at?: string;
  [key: string]: unknown;
}
