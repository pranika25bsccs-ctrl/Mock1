import 'dart:convert';
import 'dart:io';

import '../data/seed_activities.dart';
import '../models/activity.dart';

class AiRecommendationResult {
  const AiRecommendationResult({
    required this.activities,
    required this.poweredByGemini,
  });

  final List<ActivityModel> activities;
  final bool poweredByGemini;
}

abstract final class AiRecommendationService {
  static const String _envApiKey = String.fromEnvironment('GEMINI_API_KEY');

  static Future<AiRecommendationResult> recommend({
    required Set<String> interests,
    required List<String> hobbies,
    required int availableMinutes,
    String? apiKey,
  }) async {
    final key = (apiKey != null && apiKey.trim().isNotEmpty)
        ? apiKey.trim()
        : _envApiKey.trim();

    if (key.isNotEmpty) {
      try {
        final geminiPicks = await _fetchFromGemini(
          apiKey: key,
          interests: interests,
          hobbies: hobbies,
          availableMinutes: availableMinutes,
        );
        if (geminiPicks.isNotEmpty) {
          return AiRecommendationResult(
            activities: geminiPicks,
            poweredByGemini: true,
          );
        }
      } catch (_) {
        // Fall back to on-device scoring if network/API fails.
      }
    }

    return AiRecommendationResult(
      activities: _localRecommend(
        interests: interests,
        hobbies: hobbies,
        availableMinutes: availableMinutes,
      ),
      poweredByGemini: false,
    );
  }

  static Future<List<ActivityModel>> _fetchFromGemini({
    required String apiKey,
    required Set<String> interests,
    required List<String> hobbies,
    required int availableMinutes,
  }) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 10);
    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
      );
      final req = await client.postUrl(uri);
      req.headers.contentType = ContentType.json;
      final prompt =
          'Suggest 3 weekend activities for someone with interests: ${interests.join(', ')}; '
          'hobbies: ${hobbies.join(', ')}; available time: $availableMinutes minutes. '
          'Return ONLY a JSON array of objects with keys: title, subtitle, category (one of cozy, outdoor, foodie, creative, social, wellness), durationMinutes (int), estimatedCost (int).';

      req.write(
        jsonEncode(<String, dynamic>{
          'contents': <Map<String, dynamic>>[
            <String, dynamic>{
              'parts': <Map<String, String>>[
                <String, String>{'text': prompt},
              ],
            },
          ],
        }),
      );

      final res = await req.close();
      if (res.statusCode != 200) return <ActivityModel>[];
      final body = await utf8.decodeStream(res);
      final decoded = jsonDecode(body);
      final text = decoded['candidates']?[0]?['content']?['parts']?[0]?['text']
          as String?;
      if (text == null) return <ActivityModel>[];

      final cleaned = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final list = jsonDecode(cleaned);
      if (list is! List) return <ActivityModel>[];

      return list.whereType<Map>().take(3).map((item) {
        final title = item['title']?.toString() ?? 'Weekend Idea';
        return ActivityModel(
          id: 'ai-${title.hashCode}',
          title: title,
          subtitle: item['subtitle']?.toString() ?? 'Tailored by Gemini AI',
          description: item['subtitle']?.toString() ??
              'Personalized recommendation from Gemini AI.',
          category: ActivityCategory.fromName(
            item['category']?.toString() ?? 'cozy',
          ),
          durationMinutes: (item['durationMinutes'] as num?)?.toInt() ?? 60,
          estimatedCost: (item['estimatedCost'] as num?)?.toInt() ?? 0,
          energyLevel: 2,
          isIndoor: true,
          groupFriendly: true,
        );
      }).toList();
    } finally {
      client.close();
    }
  }

  static List<ActivityModel> _localRecommend({
    required Set<String> interests,
    required List<String> hobbies,
    required int availableMinutes,
  }) {
    final tokens = <String>{
      ...interests.map((e) => e.toLowerCase()),
      ...hobbies.map((e) => e.toLowerCase()),
    };

    final scored = SeedActivities.all
        .where((a) => a.durationMinutes <= availableMinutes)
        .map((activity) {
      var score = 0;
      final hay =
          '${activity.title} ${activity.subtitle} ${activity.description} ${activity.category.label}'
              .toLowerCase();
      for (final token in tokens) {
        for (final word in token.split(RegExp(r'\s+'))) {
          if (word.length >= 3 && hay.contains(word)) {
            score += 2;
          }
        }
      }
      return (activity: activity, score: score);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return scored.take(3).map((e) => e.activity).toList();
  }
}
