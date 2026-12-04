import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/video_service.dart';
import '../services/video_player_view.dart';
import '../services/video_player_view.dart';

const purple = Color(0xFF8B2CF5);
const pink = Color(0xFFFF286B);

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final service = VideoService();
  List<Map<String, dynamic>> videos = [];
  bool loading = true;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!service.isConfigured) {
      setState(() => loading = false);
      return;
    }
    try {
      final result = await service.getFeed();
      if (mounted) setState(() { videos = result; loading = false; });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          _header(),
          _tabs(),
          Expanded(child: _feedBody()),
          _bottomBar(),
        ]),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
    child: Row(children: [
      const Icon(Icons.bolt_rounded, color: purple, size: 34),
      const SizedBox(width: 8),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('سمسم', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, height: 1)),
        Text('S I M S I M', style: TextStyle(fontSize: 9, letterSpacing: 3, color: Colors.white70)),
      ]),
      const Spacer(),
      IconButton(onPressed: () {}, icon: const Icon(Icons.search_rounded, size: 28)),
      IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, size: 27)),
    ]),
  );

  Widget _tabs() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _tabLabel('لك', 0), _tabLabel('متابع', 1), _tabLabel('استكشف', 2), _tabLabel('مباشر', 3),
    ]),
  );

  Widget _tabLabel(String label, int index) => GestureDetector(
    onTap: () => setState(() => tab = index),
    child: Column(children: [
      Text(label, style: TextStyle(fontSize: 15, fontWeight: tab == index ? FontWeight.bold : FontWeight.normal,
        color: tab == index ? Colors.white : Colors.white60)),
      const SizedBox(height: 7),
      Container(width: 34, height: 3, decoration: BoxDecoration(
        color: tab == index ? purple : Colors.transparent, borderRadius: BorderRadius.circular(8))),
    ]),
  );

  Widget _feedBody() {
    if (loading) return const Center(child: CircularProgressIndicator(color: purple));
    if (videos.isEmpty) {
      return Stack(fit: StackFit.expand, children: [
        Container(
          margin: const EdgeInsets.only(top: 8),
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF34204D), Color(0xFF100D17), Color(0xFF08070B)])),
        ),
        const Positioned(top: 45, left: 22, child: _Pill(text: '✨ مقترح لك')),
        const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.play_circle_outline_rounded, size: 72, color: purple),
          SizedBox(height: 12),
          Text('عالم سمسم يبدأ من هنا', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          SizedBox(height: 7),
          Text('اربط قاعدة البيانات وانشر أول فيديو', style: TextStyle(color: Colors.white60)),
        ])),
        const Positioned(left: 20, bottom: 24, child: Text('@SIMSIM\nشارك لحظتك ✨',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.7))),
      ]);
    }
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: videos.length,
      onPageChanged: (i) {
        final id = videos[i]['id'];
        if (id != null) service.recordView(id.toString());
      },
      itemBuilder: (context, i) => _videoCard(videos[i]),
    );
  }

  Widget _videoCard(Map<String, dynamic> video) {
    final url = video['video_url']?.toString() ?? '';
    return Stack(fit: StackFit.expand, children: [
      if (url.isNotEmpty) VideoPlayerView(url: url)
      else Container(color: const Color(0xFF20172C), child: const Center(
        child: Icon(Icons.movie_creation_outlined, size: 70, color: Colors.white24))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.black45, Colors.transparent, Colors.transparent, Colors.black87]))),
      Positioned(right: 12, bottom: 145, child: Column(children: [
        _action(Icons.favorite_rounded, '${video['like_count'] ?? 0}', pink, () => service.like(video['id'].toString())),
        _action(Icons.chat_bubble_rounded, '${video['comment_count'] ?? 0}', Colors.white, () {}),
        _action(Icons.bookmark_rounded, 'حفظ', Colors.white, () {}),
        _action(Icons.share_rounded, 'مشاركة', Colors.white, () {}),
      ])),
      Positioned(left: 18, right: 92, bottom: 28, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('@${video['username'] ?? 'simsim_user'}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 7),
          Text(video['caption']?.toString() ?? '', maxLines: 3,
            style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          const Row(children: [Icon(Icons.music_note, size: 16), SizedBox(width: 5),
            Text('الصوت الأصلي - سمسم', style: TextStyle(fontSize: 12))]),
        ])),
    ]);
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap) =>
    Padding(padding: const EdgeInsets.only(bottom: 19), child: GestureDetector(onTap: onTap,
      child: Column(children: [Icon(icon, color: color, size: 30),
        const SizedBox(height: 4), Text(label, style: const TextStyle(fontSize: 11))])));

  Widget _bottomBar() => Container(
    padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
    decoration: const BoxDecoration(color: Color(0xFF08070B), border: Border(top: BorderSide(color: Colors.white12))),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _nav(Icons.person_outline, 'ملفي', 0), _nav(Icons.chat_bubble_outline, 'الرسائل', 1),
      GestureDetector(onTap: () {}, child: Container(width: 54, height: 36,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11),
          border: const Border(left: BorderSide(color: Colors.cyanAccent, width: 4),
            right: BorderSide(color: pink, width: 4))),
        child: const Icon(Icons.add, color: Colors.black, size: 28))),
      _nav(Icons.explore_outlined, 'اكتشف', 2), _nav(Icons.home_rounded, 'الرئيسية', 3),
    ]),
  );

  Widget _nav(IconData icon, String label, int index) => Column(mainAxisSize: MainAxisSize.min,
    children: [Icon(icon, color: index == 3 ? purple : Colors.white70, size: 23),
      const SizedBox(height: 3), Text(label, style: TextStyle(fontSize: 10,
        color: index == 3 ? purple : Colors.white70))]);

}

class _Pill extends StatelessWidget {
  final String text;
  const _Pill({required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(24),
      border: Border.all(color: purple)),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)));
}
