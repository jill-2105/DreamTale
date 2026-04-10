import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/subscription_limits.dart';


class SupabaseService {
  static final _client = Supabase.instance.client;


  // ── AUTH ──────────────────────────────────────────


  static Future<AuthResponse> signUp(String email, String password) async {
    return await _client.auth.signUp(email: email, password: password);
  }


  static Future<AuthResponse> login(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }


  static Future<void> logout() async {
    await _client.auth.signOut();
  }


  static Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }


  static Future<UserResponse> updatePassword(String newPassword) async {
    return await _client.auth.updateUser(UserAttributes(password: newPassword));
  }


  static User? get currentUser => _client.auth.currentUser;


  // ── GUEST ─────────────────────────────────────────


  static Future<void> signInAsGuest() async {
    await _client.auth.signInAnonymously();
  }


  // ── OTP ───────────────────────────────────────────


  static Future<void> sendSignupOtp(String email) async {
    await _client.auth.signInWithOtp(
      email: email,
      shouldCreateUser: true,
      emailRedirectTo: null,
    );
  }


  static Future<bool> emailExists(String email) async {
    final response = await _client.from('profiles').select().eq('email', email);
    return (response as List).isNotEmpty;
  }


  // ── DATABASE ──────────────────────────────────────


  static Future<void> createProfile(String name, String email) async {
    await _client.from('profiles').insert({
      'id': currentUser?.id,
      'name': name,
      'email': email,
    });
  }


  static Future<List<Map<String, dynamic>>> getPublishedStories() async {
    final response = await _client
        .from('worlds')
        .select()
        .eq('is_published', true);
    return List<Map<String, dynamic>>.from(response);
  }


  static Future<List<Map<String, dynamic>>> getUserWorlds() async {
    final userId = currentUser?.id;
    if (userId == null) return [];
    final response = await _client
        .from('worlds')
        .select()
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }


  static Future<Map<String, dynamic>> createWorld(
    Map<String, dynamic> worldData,
  ) async {
    final response = await _client
        .from('worlds')
        .insert({...worldData, 'user_id': currentUser?.id})
        .select()
        .single();
    return response;
  }


  static Future<void> deleteWorld(String worldId) async {
    await _client.from('worlds').delete().eq('id', worldId);
  }


  // ── CHARACTERS ────────────────────────────────────


  static Future<List<Map<String, dynamic>>> getCharacters(
    String worldId,
  ) async {
    final response = await _client
        .from('characters')
        .select()
        .eq('world_id', worldId);
    return List<Map<String, dynamic>>.from(response);
  }


  // ✅ UPDATED: now accepts optional description
  static Future<void> createCharacter(
    String worldId,
    String name,
    String role,
    String type, [
    String description = '',
  ]) async {
    await _client.from('characters').insert({
      'world_id': worldId,
      'name': name,
      'role': role,
      'type': type,
      'description': description, // ✅ new
    });
  }


  static Future<void> deleteCharacter(String characterId) async {
    await _client.from('characters').delete().eq('id', characterId);
  }


  // ── CHAPTERS ──────────────────────────────────────


  static Future<void> saveChapter(
    String worldId,
    int chapterNum,
    String title,
    String content,
  ) async {
    await _client.from('story_chapters').insert({
      'world_id': worldId,
      'chapter_num': chapterNum,
      'title': title,
      'content': content,
    });
  }


  static Future<List<Map<String, dynamic>>> getChapters(String worldId) async {
    final response = await _client
        .from('story_chapters')
        .select()
        .eq('world_id', worldId)
        .order('chapter_num', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }


  static Future<void> publishWorld(String worldId) async {
    await _client
        .from('worlds')
        .update({'is_published': true})
        .eq('id', worldId);
  }


  // ── SUBSCRIPTION ──────────────────────────────────


  static Future<String> getSubscriptionTier() async {
    final response = await _client
        .from('profiles')
        .select('subscription_tier')
        .eq('id', currentUser!.id)
        .single();
    return response['subscription_tier'] ?? 'free';
  }


  static Future<void> updateSubscriptionTier(String tier) async {
    await _client
        .from('profiles')
        .update({'subscription_tier': tier})
        .eq('id', currentUser!.id);
  }


  // ── AI GENERATION COUNTER ─────────────────────────


  static Future<Map<String, dynamic>> getAIUsageInfo() async {
    final response = await _client
        .from('profiles')
        .select(
          'subscription_tier, ai_generations_used, ai_generations_reset_at',
        )
        .eq('id', currentUser!.id)
        .single();


    final tier = response['subscription_tier'] ?? 'free';
    int used = response['ai_generations_used'] ?? 0;
    final resetAt = response['ai_generations_reset_at'] != null
        ? DateTime.parse(response['ai_generations_reset_at'])
        : DateTime.now();


    if (DateTime.now().isAfter(resetAt.add(const Duration(days: 30)))) {
      await _client
          .from('profiles')
          .update({
            'ai_generations_used': 0,
            'ai_generations_reset_at': DateTime.now().toIso8601String(),
          })
          .eq('id', currentUser!.id);
      used = 0;
    }


    final limit = SubscriptionLimits.get(tier, 'ai_generations');


    return {
      'used': used,
      'limit': limit,
      'tier': tier,
    };
  }


  static Future<bool> canUseAI() async {
    final info = await getAIUsageInfo();
    final used = info['used'] as int;
    final limit = info['limit'];
    if (limit == null) return true;
    return used < (limit as int);
  }


  static Future<void> incrementAIUsage() async {
    await _client.rpc(
      'increment_ai_usage',
      params: {'user_id': currentUser!.id},
    );
  }


  static Future<Map<String, dynamic>> getProfile() async {
    final response = await _client
        .from('profiles')
        .select('name, email, subscription_tier')
        .eq('id', currentUser!.id)
        .single();
    return response;
  }


  static Future<void> deleteAccount() async {
    final userId = currentUser!.id;
    await _client.from('profiles').delete().eq('id', userId);
    await _client.auth.signOut();
  }

    // ── DELETE CHAPTER ────────────────────────────────
  static Future<void> deleteChapter(String chapterId) async {
    await _client.from('story_chapters').delete().eq('id', chapterId);
  }


  // ── UPDATE CHAPTER (regenerate) ───────────────────
  static Future<void> updateChapter(
    String chapterId,
    String title,
    String content,
  ) async {
    await _client.from('story_chapters').update({
      'title': title,
      'content': content,
    }).eq('id', chapterId);
  }

}
