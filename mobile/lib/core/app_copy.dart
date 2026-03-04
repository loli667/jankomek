class AppCopy {
  AppCopy._();

  static const Map<String, String> focusAreas = {
    'anxiety': 'Мазасыздық',
    'sleep': 'Ұйқы',
    'stress': 'Күйзеліс',
    'loneliness': 'Жалғыздық',
    'motivation': 'Мотивация',
    'self-esteem': 'Өзін бағалау',
  };

  static const Map<String, String> goals = {
    'feel_calmer': 'Сабырлырақ болу',
    'sleep_better': 'Ұйқыны жақсарту',
    'understand_triggers': 'Триггерлерді түсіну',
    'build_routine': 'Тұрақты әдет қалыптастыру',
    'talk_openly': 'Ашық сөйлесуді үйрену',
  };

  static const Map<String, String> checkInTimes = {
    'morning': 'Таңертең',
    'afternoon': 'Түстен кейін',
    'evening': 'Кешке',
  };

  static const Map<String, String> emotions = {
    'calm': 'Сабырлы',
    'anxious': 'Мазасыз',
    'tired': 'Шаршаған',
    'overwhelmed': 'Қысылған',
    'hopeful': 'Үмітті',
    'angry': 'Ашулы',
  };

  static const Map<String, String> triggers = {
    'work': 'Жұмыс',
    'study': 'Оқу',
    'sleep': 'Ұйқы',
    'family': 'Отбасы',
    'health': 'Денсаулық',
    'loneliness': 'Жалғыздық',
    'stress': 'Күйзеліс',
    'anxiety': 'Мазасыздық',
    'burnout': 'Қажу',
    'mindfulness': 'Зейін қою',
  };

  static const Map<String, String> therapyCategories = {
    'breathing': 'Тыныс',
    'grounding': 'Жерлену',
    'sleep': 'Ұйқы',
    'self-support': 'Өзін қолдау',
    'connection': 'Байланыс',
    'focus': 'Зейін',
  };

  static const Map<String, String> sentimentLabels = {
    'positive': 'Жеңілдеу',
    'neutral': 'Тұрақты',
    'negative': 'Қиындау',
  };

  static const Map<int, String> moodLabels = {
    1: 'Өте ауыр',
    2: 'Қиындау',
    3: 'Аралас',
    4: 'Жақсырақ',
    5: 'Өте жақсы',
  };

  static const Map<int, String> moodDescriptions = {
    1: 'Дәл қазір қолдау қажет болып тұр.',
    2: 'Күш аз, өзіңізге жұмсақ болыңыз.',
    3: 'Күйіңіз тұрақсыз болуы мүмкін.',
    4: 'Күніңізді сақтап қалуға болады.',
    5: 'Осы күйді ұсақ қадаммен бекітіңіз.',
  };

  static const Map<int, String> weekdayShort = {
    1: 'Дс',
    2: 'Сс',
    3: 'Ср',
    4: 'Бс',
    5: 'Жм',
    6: 'Сб',
    7: 'Жс',
  };

  static String focusAreaLabel(String value) => focusAreas[value] ?? value;
  static String goalLabel(String value) => goals[value] ?? value;
  static String checkInTimeLabel(String value) => checkInTimes[value] ?? value;
  static String emotionLabel(String value) => emotions[value] ?? value;
  static String triggerLabel(String value) => triggers[value] ?? value;
  static String therapyCategoryLabel(String value) =>
      therapyCategories[value] ?? value;
  static String sentimentLabel(String value) => sentimentLabels[value] ?? value;
  static String moodLabel(int score) => moodLabels[score] ?? '$score/5';
  static String moodDescription(int score) => moodDescriptions[score] ?? '';
  static String weekdayLabel(int weekday) => weekdayShort[weekday] ?? '';
}
