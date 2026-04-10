import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/supabase_service.dart';


class PublishedStoriesScreen extends StatefulWidget {
  const PublishedStoriesScreen({super.key});

  @override
  State<PublishedStoriesScreen> createState() => _PublishedStoriesScreenState();
}

class _PublishedStoriesScreenState extends State<PublishedStoriesScreen> {
  List<Map<String, dynamic>> _stories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    try {
      final stories = await SupabaseService.getPublishedStories();
      if (mounted) {                             // ← FIX: mounted guard
        setState(() {
          _stories = stories;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {                             // ← FIX: mounted guard
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load stories: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        title: Text(
          'Published Stories',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_stories,
                        size: 60.sp,
                        color: const Color(0xFFBBDEFB),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'No published stories yet!',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: const Color(0xFF888888),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: _stories.length,
                  itemBuilder: (context, index) {
                    final story = _stories[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                StoryDetailScreen(story: story),
                          ),
                        );
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: const Color(0xFFEDEDED)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52.w,
                              height: 52.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F2FD),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.auto_stories,
                                color: const Color(0xFF1E88E5),
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    story['title'] ?? '',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF111111),
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    '${story['genre']} · ${story['era']} · ${story['atmosphere']}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: const Color(0xFF888888),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 14.sp,
                              color: const Color(0xFFAAAAAA),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}


// ── Story Detail Screen ───────────────────────────────────────────────────


class StoryDetailScreen extends StatefulWidget {
  final Map<String, dynamic> story;
  const StoryDetailScreen({super.key, required this.story});

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  List<Map<String, dynamic>> _chapters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  Future<void> _loadChapters() async {
    try {
      final chapters = await SupabaseService.getChapters(
        widget.story['id'].toString(),
      );
      if (mounted) {                             // ← FIX: mounted guard
        setState(() {
          _chapters = chapters;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {                             // ← FIX: mounted guard
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load chapters: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 18.sp,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.story['title'] ?? 'Story',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ── World info banner ────────────────
                Container(
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _infoChip(widget.story['genre'] ?? ''),
                      _infoChip(widget.story['era'] ?? ''),
                      _infoChip(widget.story['atmosphere'] ?? ''),
                      _infoChip('${_chapters.length} Ch.'),
                    ],
                  ),
                ),

                // ── Chapters list ────────────────────
                Expanded(
                  child: _chapters.isEmpty
                      ? Center(
                          child: Text(
                            'No chapters yet.',
                            style: TextStyle(
                              color: const Color(0xFF888888),
                              fontSize: 14.sp,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: _chapters.length,
                          itemBuilder: (context, index) {
                            final chapter = _chapters[index];
                            return _ChapterCard(
                              chapterNum:
                                  chapter['chapter_num'] ?? index + 1,
                              title: chapter['title'] ?? '',
                              content: chapter['content'] ?? '',
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _infoChip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1E88E5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}


// ── Chapter Card ──────────────────────────────────────────────────────────


class _ChapterCard extends StatefulWidget {
  final int chapterNum;
  final String title;
  final String content;

  const _ChapterCard({
    required this.chapterNum,
    required this.title,
    required this.content,
  });

  @override
  State<_ChapterCard> createState() => _ChapterCardState();
}

class _ChapterCardState extends State<_ChapterCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFEDEDED)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(
              'Chapter ${widget.chapterNum}: ${widget.title}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14.sp,
              ),
            ),
            trailing: Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              color: const Color(0xFF1E88E5),
              size: 22.sp,
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
              child: Text(
                widget.content,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF333333),
                  height: 1.7,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
