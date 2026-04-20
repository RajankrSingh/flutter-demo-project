enum AuthMode { guest, signedIn }

class AppUser {
  const AppUser({
    required this.displayName,
    required this.mode,
  });

  final String displayName;
  final AuthMode mode;

  bool get isGuest => mode == AuthMode.guest;

  static const AppUser guest = AppUser(
    displayName: 'Guest job seeker',
    mode: AuthMode.guest,
  );
}
