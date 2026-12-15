class ApiConstants {
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p/w500';

  // La clé TMDb n'est pas versionnée : elle est fournie au lancement.
  // flutter run --dart-define=TMDB_API_KEY=votre_cle
  static const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');
}
