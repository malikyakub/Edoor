import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/profiles_provider.dart';
import '../providers/elections_provider.dart';
import '../providers/candidates_provider.dart';
import '../providers/dashboard_provider.dart';

// Auth hook
AuthProvider useAuth(BuildContext context) {
  return Provider.of<AuthProvider>(context, listen: true);
}

// Profiles hook
ProfilesProvider useProfiles(BuildContext context) {
  return Provider.of<ProfilesProvider>(context, listen: false);
}

// Elections hook
ElectionsProvider useElections(BuildContext context) {
  return Provider.of<ElectionsProvider>(context, listen: false);
}

// Candidates hook
CandidatesProvider useCandidates(BuildContext context) {
  return Provider.of<CandidatesProvider>(context, listen: false);
}

// Dashboard hook
DashboardProvider useDashboard(BuildContext context) {
  return Provider.of<DashboardProvider>(context, listen: false);
}

