import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;


class OpenAIService {
  static String get _apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  static const String _url = 'https://api.openai.com/v1/chat/completions';


  static String _modelForTier(String tier) {
    switch (tier) {
      case 'elite':
        return 'gpt-4o';
      case 'pro':
        return 'gpt-4o-mini';
      default:
        return 'gpt-3.5-turbo';
    }
  }


  static Future<Map<String, String>> generateChapter({
    required String worldTitle,
    required String genre,
    required String era,
    required String atmosphere,
    required String theme,
    required String techLevel,
    required List<String> characters,
    required int chapterNumber,
    required String storyLength,
    required String tier,
    String previousSummary = '',
  }) async {
    final paragraphCount = storyLength == 'short'
        ? 2
        : storyLength == 'long'
            ? 8
            : 5;


    final characterList = characters.join(', ');
    final model = _modelForTier(tier);


    final prompt = '''
You are a creative story writer. Write Chapter $chapterNumber of a $genre story.

World Details:
- Title: $worldTitle
- Era: $era
- Atmosphere: $atmosphere
- Theme: $theme
- Tech Level: $techLevel
- Main Characters: $characterList
${previousSummary.isNotEmpty ? '- Story so far: $previousSummary' : ''}

Write exactly $paragraphCount paragraphs.
Start with a chapter title on the first line as: TITLE: [your creative title here]

IMPORTANT RULES FOR TITLE:
- The title MUST be creative and meaningful (e.g. "The Whispering Shadows", "Rise of the Fallen")
- NEVER write "Chapter $chapterNumber" as the title
- NEVER leave the title empty
- The title must reflect what happens in this chapter

Then write the chapter content below the title.
Make it immersive, vivid, and engaging.
''';


    final response = await http.post(
      Uri.parse(_url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'max_tokens': 1000,
        'temperature': 0.85,
      }),
    );


    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['choices'][0]['message']['content'] as String;


      final lines = text.trim().split('\n');
      String title = '';
      String content = text;


      if (lines.first.startsWith('TITLE:')) {
        title = lines.first.replaceFirst('TITLE:', '').trim();
        content = lines.skip(1).join('\n').trim();
      }


      if (title.isEmpty || title == 'Chapter $chapterNumber') {
        final genreWords = {
          'Sci-Fi': 'Beyond the Stars',
          'Medieval': 'The Iron Crown',
          'Mysterious': 'Shadows of the Unknown',
          'Fantasy': 'The Enchanted Path',
          'Horror': 'The Darkness Within',
        };
        title = genreWords[genre] ?? 'A New Beginning';
      }


      return {'title': title, 'content': content};
    } else {
      throw Exception('OpenAI error: ${response.statusCode} ${response.body}');
    }
  }


  // ✅ NEW: Regenerate a specific chapter with custom user prompt
  static Future<Map<String, String>> regenerateChapter({
    required String worldTitle,
    required String genre,
    required String era,
    required String atmosphere,
    required String theme,
    required String techLevel,
    required List<String> characters,
    required int chapterNumber,
    required String storyLength,
    required String tier,
    required String existingContent,
    String customPrompt = '',
  }) async {
    final paragraphCount = storyLength == 'short'
        ? 2
        : storyLength == 'long'
            ? 8
            : 5;


    final characterList = characters.join(', ');
    final model = _modelForTier(tier);


    final prompt = '''
You are a creative story writer. Rewrite Chapter $chapterNumber of a $genre story.

World Details:
- Title: $worldTitle
- Era: $era
- Atmosphere: $atmosphere
- Theme: $theme
- Tech Level: $techLevel
- Main Characters: $characterList

Previous version of this chapter:
$existingContent

${customPrompt.isNotEmpty ? 'User instruction for rewrite: $customPrompt' : 'Rewrite it in a fresh, more engaging way.'}

Write exactly $paragraphCount paragraphs.
Start with a chapter title on the first line as: TITLE: [your creative title here]

IMPORTANT RULES FOR TITLE:
- The title MUST be creative and meaningful
- NEVER write "Chapter $chapterNumber" as the title
- NEVER leave the title empty

Then write the rewritten chapter content below the title.
Make it immersive, vivid, and engaging.
''';


    final response = await http.post(
      Uri.parse(_url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'max_tokens': 1000,
        'temperature': 0.9,
      }),
    );


    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['choices'][0]['message']['content'] as String;


      final lines = text.trim().split('\n');
      String title = '';
      String content = text;


      if (lines.first.startsWith('TITLE:')) {
        title = lines.first.replaceFirst('TITLE:', '').trim();
        content = lines.skip(1).join('\n').trim();
      }


      if (title.isEmpty || title == 'Chapter $chapterNumber') {
        final genreWords = {
          'Sci-Fi': 'Beyond the Stars',
          'Medieval': 'The Iron Crown',
          'Mysterious': 'Shadows of the Unknown',
          'Fantasy': 'The Enchanted Path',
          'Horror': 'The Darkness Within',
        };
        title = genreWords[genre] ?? 'A New Beginning';
      }


      return {'title': title, 'content': content};
    } else {
      throw Exception('OpenAI error: ${response.statusCode} ${response.body}');
    }
  }
}
