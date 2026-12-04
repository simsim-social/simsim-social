import 'package:supabase_flutter/supabase_flutter.dart';

class VideoService {
  bool get isConfigured {
    try { return Supabase.instance.client.auth.currentSession != null ||
      Supabase.instance.client.rest.url.isNotEmpty; } catch (_) { return false; }
  }

  SupabaseClient get _db => Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getFeed() async {
    final rows = await _db.from('videos').select(
      'id, video_url, caption, like_count, comment_count, created_at, profiles(username)'
    ).eq('status', 'published').order('created_at', ascending: false).limit(30);
    return rows.map((row) {
      final profile = row['profiles'] as Map<String, dynamic>?;
      return {...Map<String, dynamic>.from(row), 'username': profile?['username'] ?? 'simsim_user'};
    }).toList();
  }

  Future<void> recordView(String videoId) async {
    final user = _db.auth.currentUser;
    if (user == null) return;
    await _db.from('video_views').insert({'video_id': videoId, 'user_id': user.id});
  }

  Future<void> like(String videoId) async {
    final user = _db.auth.currentUser;
    if (user == null) return;
    await _db.from('likes').upsert({'video_id': videoId, 'user_id': user.id},
      onConflict: 'video_id,user_id');
  }
}
