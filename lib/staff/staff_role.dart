/// Chosen on the start screen this sprint. It only decides what is shown; real
/// permissions need login and a server.
enum StaffRole {
  staff,
  coordinator;

  bool get canEditProfiles => this == coordinator;
}
