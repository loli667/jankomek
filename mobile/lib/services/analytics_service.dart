import '../core/api_client.dart';

class MoodTrendPointModel {
  const MoodTrendPointModel({
    required this.entryDate,
    required this.moodScore,
    required this.sentiment,
  });

  factory MoodTrendPointModel.fromJson(Map<String, dynamic> json) {
    return MoodTrendPointModel(
      entryDate: DateTime.parse(json['entry_date'] as String),
      moodScore: (json['mood_score'] as num).toDouble(),
      sentiment: json['sentiment'] as String,
    );
  }

  final DateTime entryDate;
  final double moodScore;
  final String sentiment;
}

class TriggerInsightModel {
  const TriggerInsightModel({
    required this.name,
    required this.count,
  });

  factory TriggerInsightModel.fromJson(Map<String, dynamic> json) {
    return TriggerInsightModel(
      name: json['name'] as String,
      count: json['count'] as int,
    );
  }

  final String name;
  final int count;
}

class WeeklyInsightCardModel {
  const WeeklyInsightCardModel({
    required this.title,
    required this.description,
    required this.tone,
  });

  factory WeeklyInsightCardModel.fromJson(Map<String, dynamic> json) {
    return WeeklyInsightCardModel(
      title: json['title'] as String,
      description: json['description'] as String,
      tone: json['tone'] as String,
    );
  }

  final String title;
  final String description;
  final String tone;
}

class AnalyticsSummaryModel {
  const AnalyticsSummaryModel({
    required this.averageMood,
    required this.weeklyAverage,
    required this.entriesCount,
    required this.streakDays,
    required this.aiSummary,
    required this.suggestedFocus,
    required this.trend,
    required this.topTriggers,
    required this.weeklyInsights,
  });

  factory AnalyticsSummaryModel.fromJson(Map<String, dynamic> json) {
    final trendItems = json['trend'] as List<dynamic>? ?? [];
    final triggerItems = json['top_triggers'] as List<dynamic>? ?? [];
    final insightItems = json['weekly_insights'] as List<dynamic>? ?? [];
    return AnalyticsSummaryModel(
      averageMood: (json['average_mood'] as num).toDouble(),
      weeklyAverage: (json['weekly_average'] as num).toDouble(),
      entriesCount: json['entries_count'] as int? ?? 0,
      streakDays: json['streak_days'] as int? ?? 0,
      aiSummary: json['ai_summary'] as String,
      suggestedFocus: json['suggested_focus'] as String? ?? '',
      trend: trendItems
          .map((item) =>
              MoodTrendPointModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      topTriggers: triggerItems
          .map((item) =>
              TriggerInsightModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      weeklyInsights: insightItems
          .map((item) =>
              WeeklyInsightCardModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final double averageMood;
  final double weeklyAverage;
  final int entriesCount;
  final int streakDays;
  final String aiSummary;
  final String suggestedFocus;
  final List<MoodTrendPointModel> trend;
  final List<TriggerInsightModel> topTriggers;
  final List<WeeklyInsightCardModel> weeklyInsights;
}

class AnalyticsService {
  Future<AnalyticsSummaryModel> fetchMoodSummary(String token) async {
    final client = ApiClient(token);
    final data = await client.get('/analytics/mood');
    return AnalyticsSummaryModel.fromJson(data as Map<String, dynamic>);
  }
}
