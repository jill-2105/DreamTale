import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../services/supabase_service.dart';
import '../services/openai_service.dart';
import '../constants/subscription_limits.dart';
import '../routes/app_routes.dart';


class AdventureScreen extends StatefulWidget {
  final String worldId;
  final Map<String, dynamic> world;
  final List<Map<String, dynamic>> characters;


  const AdventureScreen({
    super.key,
    required this.worldId,
    required this.world,
    required this.characters,
  });


  @override
  State<AdventureScreen> createState() => _AdventureScreenState();
}


class _AdventureScreenState extends State<AdventureScreen> {
  List<Map<String, dynamic>> _chapters = [];
  bool _isGenerating = false;
  bool _isLoading = true;
  bool _isPublished = false;
  bool _isExporting = false;
  String _storyLength = 'medium';
  String _previousSummary = '';
  String _tier = 'free';
  int _aiUsed = 0;
  int? _aiLimit;


  @override
  void initState() {
    super.initState();
    _loadData();
    _isPublished = widget.world['is_published'] == true;
  }


  Future<void> _loadData() async {
    try {
      final chapters = await SupabaseService.getChapters(widget.worldId);
      final tier = await SupabaseService.getSubscriptionTier();
      final aiInfo = await SupabaseService.getAIUsageInfo();
      if (mounted) {
        setState(() {
          _chapters = chapters;
          _tier = tier;
          _aiUsed = aiInfo['used'] ?? 0;
          _aiLimit = aiInfo['limit'];
          _isLoading = false;
          if (chapters.isNotEmpty) {
            _previousSummary = chapters.last['content'].toString().substring(
              0,
              chapters.last['content'].toString().length > 300
                  ? 300
                  : chapters.last['content'].toString().length,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  // ── Upgrade Dialog ─────────────────────────────────
  void _showUpgradeDialog(String reason) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          '⭐ Upgrade Required',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        content: Text(
          '$reason\nUpgrade your plan to unlock this feature.',
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF666666),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Not now',
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF888888)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Navigator.pushNamed(context, AppRoutes.subscription);
              _loadData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text(
              'View Plans',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }


  // ── Chapter Options (long press) ───────────────────
  void _showChapterOptions(Map<String, dynamic> chapter) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 32.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chapter ${chapter['chapter_num']}: ${chapter['title']}',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111111),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'What would you like to do?',
              style: TextStyle(
                fontSize: 13.sp,
                color: const Color(0xFF888888),
              ),
            ),
            SizedBox(height: 20.h),
            // ✅ Regenerate option
            ListTile(
              leading: Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.auto_fix_high,
                  color: const Color(0xFF1E88E5),
                  size: 20.sp,
                ),
              ),
              title: Text(
                'Regenerate Chapter',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                'Rewrite with a custom prompt',
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFF888888)),
              ),
              onTap: () {
                Navigator.pop(context);
                _showRegenerateDialog(chapter);
              },
            ),
            SizedBox(height: 8.h),
            // ✅ Delete option
            ListTile(
              leading: Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                  size: 20.sp,
                ),
              ),
              title: Text(
                'Delete Chapter',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.redAccent,
                ),
              ),
              subtitle: Text(
                'Permanently remove this chapter',
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFF888888)),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteChapter(chapter);
              },
            ),
          ],
        ),
      ),
    );
  }


  // ── Confirm Delete Dialog ──────────────────────────
  void _confirmDeleteChapter(Map<String, dynamic> chapter) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Delete Chapter?',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        content: Text(
          '"Chapter ${chapter['chapter_num']}: ${chapter['title']}" will be permanently deleted.',
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF666666),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF888888)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _deleteChapter(chapter['id'].toString());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text(
              'Delete',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }


  // ── Delete Chapter ─────────────────────────────────
  Future<void> _deleteChapter(String chapterId) async {
    try {
      await SupabaseService.deleteChapter(chapterId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🗑️ Chapter deleted.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        await _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting chapter: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }


  // ── Regenerate Dialog ──────────────────────────────
  void _showRegenerateDialog(Map<String, dynamic> chapter) {
    final promptController = TextEditingController();


    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          '✏️ Regenerate Chapter ${chapter['chapter_num']}',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add a custom instruction (optional)',
              style: TextStyle(
                fontSize: 13.sp,
                color: const Color(0xFF666666),
              ),
            ),
            SizedBox(height: 10.h),
            TextField(
              controller: promptController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText:
                    'e.g. Make it darker, add more action, introduce a plot twist...',
                hintStyle: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFFAAAAAA),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                contentPadding: EdgeInsets.all(12.r),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF888888)),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await _regenerateChapter(
                chapter,
                promptController.text.trim(),
              );
            },
            icon: Icon(Icons.auto_fix_high, size: 16.sp),
            label: Text(
              'Regenerate 🪄',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
        ],
      ),
    );
  }


  // ── Regenerate Chapter ─────────────────────────────
  Future<void> _regenerateChapter(
    Map<String, dynamic> chapter,
    String customPrompt,
  ) async {
    final allowed = await SupabaseService.canUseAI();
    if (!allowed) {
      _showUpgradeDialog(
        'You\'ve used all $_aiUsed / $_aiLimit AI generations this month.',
      );
      return;
    }


    setState(() => _isGenerating = true);


    try {
      final characterNames = widget.characters.map((c) {
        final desc = (c['description'] ?? '').toString().trim();
        return desc.isNotEmpty
            ? '${c['name']} (${c['role']}) — $desc'
            : '${c['name']} (${c['role']})';
      }).toList();


      final result = await OpenAIService.regenerateChapter(
        worldTitle: widget.world['title'] ?? '',
        genre: widget.world['genre'] ?? '',
        era: widget.world['era'] ?? '',
        atmosphere: widget.world['atmosphere'] ?? '',
        theme: widget.world['theme'] ?? '',
        techLevel: widget.world['tech_level'] ?? '',
        characters: characterNames,
        chapterNumber: chapter['chapter_num'] ?? 1,
        storyLength: _storyLength,
        tier: _tier,
        existingContent: chapter['content'] ?? '',
        customPrompt: customPrompt,
      );


      final chapterTitle =
          (result['title'] == null || result['title']!.trim().isEmpty)
              ? chapter['title']
              : result['title']!;


      await SupabaseService.updateChapter(
        chapter['id'].toString(),
        chapterTitle,
        result['content']!,
      );


      await SupabaseService.incrementAIUsage();


      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Chapter regenerated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        await _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error regenerating chapter: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }


    if (mounted) setState(() => _isGenerating = false);
  }


  // ── Export as PDF (Elite only) ─────────────────────
  Future<void> _handleExportPdf() async {
    final canExport = SubscriptionLimits.get(_tier, 'export_pdf') ?? false;
    if (!canExport) {
      _showUpgradeDialog('PDF export is an Elite-only feature. 👑');
      return;
    }
    await _exportAsPdf();
  }


  Future<void> _exportAsPdf() async {
    setState(() => _isExporting = true);


    try {
      final pdf = pw.Document();
      final title = (widget.world['title'] ?? 'My Story').toString();
      final genre = (widget.world['genre'] ?? '').toString();
      final era = (widget.world['era'] ?? '').toString();
      final atmosphere = (widget.world['atmosphere'] ?? '').toString();


      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) => pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 16),
                pw.Text(
                  '$genre  ·  $era  ·  $atmosphere',
                  style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  '${_chapters.length} Chapter${_chapters.length == 1 ? '' : 's'}',
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey500),
                ),
                pw.SizedBox(height: 40),
                pw.Divider(color: PdfColors.grey300),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Generated by DreamTale',
                  style: pw.TextStyle(
                    fontSize: 11,
                    color: PdfColors.grey400,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      );


      for (final chapter in _chapters) {
        final chNum = chapter['chapter_num'] ?? 0;
        final chTitle = (chapter['title'] ?? '').toString();
        final chContent = (chapter['content'] ?? '').toString();
        final paragraphs = chContent
            .split('\n')
            .where((p) => p.trim().isNotEmpty)
            .toList();


        final chapterHeading = 'Chapter $chNum: $chTitle';


        pdf.addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(40),
            header: (pw.Context ctx) => pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(bottom: 12),
              child: pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey400,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
            ),
            footer: (pw.Context ctx) => pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(top: 12),
              child: pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey400),
              ),
            ),
            build: (pw.Context ctx) => [
              pw.Text(
                chapterHeading,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(color: PdfColors.blue100),
              pw.SizedBox(height: 16),
              ...paragraphs.map(
                (p) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 10),
                  child: pw.Text(
                    p.trim(),
                    style: const pw.TextStyle(fontSize: 13, lineSpacing: 6),
                  ),
                ),
              ),
            ],
          ),
        );
      }


      final bytes = await pdf.save();
      final fileName = '${title.replaceAll(' ', '_')}.pdf';


      Directory? dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) {
          dir = await getExternalStorageDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory();
      }


      final filePath = '${dir!.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);


      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ PDF saved to Downloads: $fileName'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting PDF: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }


    if (mounted) setState(() => _isExporting = false);
  }


  // ── Generate Chapter (gated) ───────────────────────
  Future<void> _handleGenerateChapter() async {
    final maxChapters = SubscriptionLimits.get(_tier, 'max_chapters');
    if (maxChapters != null && _chapters.length >= maxChapters) {
      _showUpgradeDialog(
        "You've reached the $maxChapters chapter limit on your current plan.",
      );
      return;
    }


    final allowed = await SupabaseService.canUseAI();
    if (!allowed) {
      _showUpgradeDialog(
        'You\'ve used all $_aiUsed / $_aiLimit AI generations this month.',
      );
      return;
    }


    await _generateNextChapter();
  }


  Future<void> _generateNextChapter() async {
    setState(() => _isGenerating = true);


    try {
      final characterNames = widget.characters.map((c) {
        final desc = (c['description'] ?? '').toString().trim();
        return desc.isNotEmpty
            ? '${c['name']} (${c['role']}) — $desc'
            : '${c['name']} (${c['role']})';
      }).toList();


      final result = await OpenAIService.generateChapter(
        worldTitle: widget.world['title'] ?? '',
        genre: widget.world['genre'] ?? '',
        era: widget.world['era'] ?? '',
        atmosphere: widget.world['atmosphere'] ?? '',
        theme: widget.world['theme'] ?? '',
        techLevel: widget.world['tech_level'] ?? '',
        characters: characterNames,
        chapterNumber: _chapters.length + 1,
        storyLength: _storyLength,
        tier: _tier,
        previousSummary: _previousSummary,
      );


      final chapterTitle =
          (result['title'] == null || result['title']!.trim().isEmpty)
              ? 'A New Beginning'
              : result['title']!;


      await SupabaseService.saveChapter(
        widget.worldId,
        _chapters.length + 1,
        chapterTitle,
        result['content']!,
      );


      await SupabaseService.incrementAIUsage();


      _previousSummary = result['content']!.substring(
        0,
        result['content']!.length > 300 ? 300 : result['content']!.length,
      );


      await _loadData();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating chapter: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }


    if (mounted) setState(() => _isGenerating = false);
  }


  // ── Publish Story (gated) ──────────────────────────
  Future<void> _handlePublish() async {
    final canPublish = SubscriptionLimits.get(_tier, 'can_publish') ?? false;
    if (!canPublish) {
      _showUpgradeDialog('Publishing stories is a Pro & Elite feature.');
      return;
    }
    await _publishStory();
  }


  Future<void> _publishStory() async {
    try {
      await SupabaseService.publishWorld(widget.worldId);
      if (mounted) {
        setState(() => _isPublished = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Story published! Others can now read it.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error publishing: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }


  void _showLengthPicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chapter Length',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 16.h),
            _lengthOption('short', '⚡ Short', '2 paragraphs — quick read'),
            _lengthOption('medium', '📖 Medium', '5 paragraphs — balanced'),
            _lengthOption('long', '📚 Long', '8 paragraphs — deep dive'),
          ],
        ),
      ),
    );
  }


  Widget _lengthOption(String value, String label, String subtitle) {
    return ListTile(
      leading: Radio<String>(
        value: value,
        groupValue: _storyLength,
        activeColor: const Color(0xFF1E88E5),
        onChanged: (val) {
          setState(() => _storyLength = val!);
          Navigator.pop(context);
        },
      ),
      title: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.sp),
      ),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12.sp)),
    );
  }


  @override
  Widget build(BuildContext context) {
    final maxChapters = SubscriptionLimits.get(_tier, 'max_chapters');
    final canPublish = SubscriptionLimits.get(_tier, 'can_publish') ?? false;
    final canExport = SubscriptionLimits.get(_tier, 'export_pdf') ?? false;
    final chapterLimitReached =
        maxChapters != null && _chapters.length >= maxChapters;
    final aiLimitReached = _aiLimit != null && _aiUsed >= _aiLimit!;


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
          widget.world['title'] ?? 'Adventure',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_chapters.isNotEmpty)
            _isExporting
                ? Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: Center(
                      child: SizedBox(
                        width: 18.w,
                        height: 18.h,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF1E88E5),
                        ),
                      ),
                    ),
                  )
                : IconButton(
                    icon: Icon(
                      Icons.picture_as_pdf,
                      color: canExport
                          ? const Color(0xFF1E88E5)
                          : const Color(0xFFCCCCCC),
                      size: 22.sp,
                    ),
                    tooltip: canExport
                        ? 'Export as PDF'
                        : 'Upgrade to Elite to export PDF 👑',
                    onPressed: _handleExportPdf,
                  ),
          IconButton(
            icon: Icon(Icons.tune, color: Colors.black, size: 22.sp),
            tooltip: 'Chapter length',
            onPressed: _showLengthPicker,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  margin: EdgeInsets.all(16.r),
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _infoChip(widget.world['genre'] ?? ''),
                      _infoChip(widget.world['era'] ?? ''),
                      _infoChip(widget.world['atmosphere'] ?? ''),
                      _infoChip('${_chapters.length} Ch.'),
                    ],
                  ),
                ),


                if (_aiLimit != null)
                  Container(
                    margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '✨ AI Generations',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF444444),
                              ),
                            ),
                            Text(
                              '$_aiUsed / $_aiLimit this month',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: aiLimitReached
                                    ? Colors.redAccent
                                    : const Color(0xFF1E88E5),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: LinearProgressIndicator(
                            value: _aiUsed / _aiLimit!,
                            minHeight: 6.h,
                            backgroundColor: const Color(0xFFE3F2FD),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              aiLimitReached
                                  ? Colors.redAccent
                                  : const Color(0xFF1E88E5),
                            ),
                          ),
                        ),
                        if (aiLimitReached)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h),
                            child: GestureDetector(
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  AppRoutes.subscription,
                                );
                                _loadData();
                              },
                              child: Text(
                                '⭐ Upgrade for more AI generations',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: const Color(0xFF1E88E5),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),


                if (maxChapters != null)
                  Container(
                    margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Chapters Used',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF444444),
                              ),
                            ),
                            Text(
                              '${_chapters.length} / $maxChapters',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: chapterLimitReached
                                    ? Colors.redAccent
                                    : const Color(0xFF1E88E5),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: LinearProgressIndicator(
                            value: _chapters.length / maxChapters,
                            minHeight: 6.h,
                            backgroundColor: const Color(0xFFE3F2FD),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              chapterLimitReached
                                  ? Colors.redAccent
                                  : const Color(0xFF1E88E5),
                            ),
                          ),
                        ),
                        if (chapterLimitReached)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h),
                            child: GestureDetector(
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  AppRoutes.subscription,
                                );
                                _loadData();
                              },
                              child: Text(
                                '⭐ Upgrade to write more chapters',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: const Color(0xFF1E88E5),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),


                Expanded(
                  child: _chapters.isEmpty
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
                                'Your story awaits...',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: const Color(0xFF888888),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Tap Generate to write Chapter 1',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: const Color(0xFFAAAAAA),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: _chapters.length,
                          itemBuilder: (context, index) {
                            final chapter = _chapters[index];
                            return _ChapterCard(
                              chapterNum: chapter['chapter_num'] ?? index + 1,
                              title: chapter['title'] ?? '',
                              content: chapter['content'] ?? '',
                              // ✅ long press triggers options menu
                              onLongPress: () => _showChapterOptions(chapter),
                            );
                          },
                        ),
                ),


                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton.icon(
                          onPressed: _isGenerating
                              ? null
                              : _handleGenerateChapter,
                          icon: _isGenerating
                              ? SizedBox(
                                  width: 18.w,
                                  height: 18.h,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  chapterLimitReached || aiLimitReached
                                      ? Icons.lock
                                      : Icons.auto_fix_high,
                                ),
                          label: Text(
                            _isGenerating
                                ? 'Generating Chapter ${_chapters.length + 1}...'
                                : aiLimitReached
                                ? '⭐ Upgrade for More AI'
                                : chapterLimitReached
                                ? '⭐ Upgrade to Generate More'
                                : 'Generate Chapter ${_chapters.length + 1}',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                chapterLimitReached || aiLimitReached
                                    ? const Color(0xFFBBDEFB)
                                    : const Color(0xFF1E88E5),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                      ),


                      SizedBox(height: 10.h),


                      if (_chapters.isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: OutlinedButton.icon(
                            onPressed: _isPublished ? null : _handlePublish,
                            icon: Icon(
                              _isPublished
                                  ? Icons.check_circle
                                  : !canPublish
                                  ? Icons.lock
                                  : Icons.publish,
                              size: 20.sp,
                            ),
                            label: Text(
                              _isPublished
                                  ? 'Published ✓'
                                  : !canPublish
                                  ? '⭐ Upgrade to Publish'
                                  : 'Publish Story',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _isPublished
                                  ? Colors.green
                                  : !canPublish
                                  ? const Color(0xFFAAAAAA)
                                  : const Color(0xFF1E88E5),
                              side: BorderSide(
                                color: _isPublished
                                    ? Colors.green
                                    : !canPublish
                                    ? const Color(0xFFCCCCCC)
                                    : const Color(0xFF1E88E5),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ),
                    ],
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


// ── Chapter Card ──────────────────────────────────────────────────────────────


class _ChapterCard extends StatefulWidget {
  final int chapterNum;
  final String title;
  final String content;
  final VoidCallback? onLongPress; // ✅ NEW


  const _ChapterCard({
    required this.chapterNum,
    required this.title,
    required this.content,
    this.onLongPress, // ✅ NEW
  });


  @override
  State<_ChapterCard> createState() => _ChapterCardState();
}


class _ChapterCardState extends State<_ChapterCard> {
  bool _expanded = false;


  @override
  Widget build(BuildContext context) {
    final displayTitle = 'Chapter ${widget.chapterNum}: ${widget.title}';


    return GestureDetector(
      onLongPress: widget.onLongPress, // ✅ long press triggers options
      child: Container(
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
                displayTitle,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14.sp,
                ),
              ),
              // ✅ hint icon so user knows long press is available
              subtitle: Text(
                'Long press to edit or delete',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: const Color(0xFFBBBBBB),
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
      ),
    );
  }
}
