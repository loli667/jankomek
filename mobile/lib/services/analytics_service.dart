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
      moodScore: json['mood_score'] as int,
      sentiment: json['sentiment'] as String,
    );
  }

  final DateTime entryDate;
  final int moodScore;
  final String sentiment;
}

class AnalyticsSummaryModel {
  const AnalyticsSummaryModel({
    required this.averageMood,
    required this.aiSummary,
    required this.trend,
  });

  factory AnalyticsSummaryModel.fromJson(Map<String, dynamic> json) {
    final trendItems = json['trend'] as List<dynamic>? ?? [];
    return AnalyticsSummaryModel(
      averageMood: (json['average_mood'] as num).toDouble(),
      aiSummary: json['ai_summary'] as String,
      trend: trendItems
          .map((item) =>
              MoodTrendPointModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final double averageMood;
  final String aiSummary;
  final List<MoodTrendPointModel> trend;
}

class AnalyticsService {
  Future<AnalyticsSummaryModel> fetchMoodSummary(String token) async {
    final client = ApiClient(token);
    final data = await client.get('/analytics/mood');
    return AnalyticsSummaryModel.fromJson(data as Map<String, dynamic>);
  }
}
