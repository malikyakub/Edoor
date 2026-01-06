import { supabase } from "@/lib/supabase/client";
import type { Election, Candidate } from "@/lib/types";

export async function getElectionById(id: string): Promise<{ election: Election | null; candidates: Candidate[] }> {

    console.log("getElectionById called with id:", id);

    try {
        const { data: electionData, error: electionError } = await supabase
            .from('elections')
            .select(`
                *,
                election_allowed_faculties (
                    faculties (
                        name
                    )
                ),
                election_allowed_departments (
                    departments (
                        name
                    )
                )
            `)
            .eq('id', id)
            .single();

        if (electionError || !electionData) {
            console.error('Error fetching election:', electionError?.message);
            return { election: null, candidates: [] };
        }
        
        // The type from supabase call might not match our Election type exactly because of the joins.
        // So we cast it to any and then construct our Election object.
        const anyElectionData = electionData as any;

        const election: Election = {
             id: anyElectionData.id,
             name: anyElectionData.name,
             title: anyElectionData.title,
             image_url: anyElectionData.image_url,
             start_date: anyElectionData.start_date,
             end_date: anyElectionData.end_date,
             description: anyElectionData.description,
             registration_fee: anyElectionData.registration_fee,
             status: anyElectionData.status,
             is_public: anyElectionData.is_public,
             created_by: anyElectionData.created_by,
             total_votes: anyElectionData.total_votes,
             eligible_voters: anyElectionData.eligible_voters,
             created_at: anyElectionData.created_at,
             updated_at: anyElectionData.updated_at,
        };

        // Extract all allowed faculties and departments for private elections
        if (!election.is_public) {
            const allowedFaculties = anyElectionData.election_allowed_faculties || [];
            election.allowed_faculties = allowedFaculties
                .map((item: any) => item?.faculties?.name)
                .filter((name: string | undefined): name is string => Boolean(name));

            const allowedDepartments = anyElectionData.election_allowed_departments || [];
            election.allowed_departments = allowedDepartments
                .map((item: any) => item?.departments?.name)
                .filter((name: string | undefined): name is string => Boolean(name));

            // Keep backward compatibility with single values
            if (election.allowed_faculties && election.allowed_faculties.length === 1) {
                election.faculty_name = election.allowed_faculties[0];
            }
            if (election.allowed_departments && election.allowed_departments.length === 1) {
                election.department_name = election.allowed_departments[0];
            }
        }

        const { data: candidates, error: candidatesError } = await supabase
            .from('candidates')
            .select('*')
            .eq('election_id', id);

        if (candidatesError) {
            console.error('Error fetching candidates:', candidatesError?.message);
            // We can still return the election even if candidates fail
            return { election, candidates: [] };
        }

        return { election, candidates: candidates || [] };

    } catch (error) {
        const err = error as Error;
        console.error('Unexpected error in getElectionById:', err.message);
        return { election: null, candidates: [] };
    }
}

// This function seems to be legacy, reading from JSON files.
// The rest of the app seems to be using Supabase.
// I'm leaving it here to avoid breaking anything that might still be using it,
// but it should probably be removed or updated to use Supabase as well.
export async function getElectionData() {
  // This is a placeholder and likely not what you want to use in a Supabase-powered app.
  // Consider fetching from Supabase instead.
  const { data } = await supabase.from('elections').select('*').limit(1);
  const election = data ? data[0] : null;
  const { data: candidates } = await supabase.from('candidates').select('*');
  
  return { election, candidates: candidates || [] };
}
