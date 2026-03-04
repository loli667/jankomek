class AppConstants {
  // For local web development it can stay on localhost.
  // For Android/iPhone pass a real server address with:
  // --dart-define=API_BASE_URL=http://192.168.1.15:8000/api
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api',
  );
  static const disclaimer =
      'JanKomek кәсіби маманның орнын баспайды. Қажет жағдайда психологқа хабарласыңыз.';
  static const geminiTopics = ['стресс', 'мазасыздық', 'жалғыздық'];
}
