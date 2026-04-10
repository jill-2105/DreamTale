import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/supabase_service.dart';
import '../constants/subscription_limits.dart';
import '../routes/app_routes.dart';
import 'adventure_screen.dart';


class ChooseCharactersScreen extends StatefulWidget {
  final String worldId;
  final Map<String, dynamic> world;


  const ChooseCharactersScreen({
    super.key,
    required this.worldId,
    required this.world,
  });


  @override
  State<ChooseCharactersScreen> createState() => _ChooseCharactersScreenState();
}


class _ChooseCharactersScreenState extends State<ChooseCharactersScreen> {
  List<Map<String, dynamic>> _characters = [];
  Set<int> _selectedIndexes = {};
  bool _isLoading = true;
  String _tier = 'free';


  final List<Map<String, dynamic>> _defaultCharacters = [
    {
      'role': 'Hero',
      'name': 'Alden Stormrider',
      'type': 'Brave Warrior',
      'image': 'assets/images/image1.png',
      'description': '',
    },
    {
      'role': 'Sidekick',
      'name': 'Lyra Clever',
      'type': 'Brave Warrior',
      'image': 'assets/images/image2.png',
      'description': '',
    },
    {
      'role': 'Mentor',
      'name': 'Master Kaelan',
      'type': 'Wise Sorcerer',
      'image': 'assets/images/image3.png',
      'description': '',
    },
    {
      'role': 'Villain',
      'name': 'Lasy Morwen',
      'type': 'Dark Sorceress',
      'image': 'assets/images/image4.png',
      'description': '',
    },
  ];


  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }


  Future<void> _loadCharacters() async {
    try {
      final chars = await SupabaseService.getCharacters(widget.worldId);
      final tier = await SupabaseService.getSubscriptionTier();
      if (mounted) {
        setState(() {
          _characters = chars.isNotEmpty ? chars : _defaultCharacters;
          _selectedIndexes = Set.from(
            List.generate(_characters.length, (i) => i),
          );
          _tier = tier;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _characters = _defaultCharacters;
          _selectedIndexes = {0, 1, 2, 3};
          _isLoading = false;
        });
      }
    }
  }


  void _toggleSelection(int index) {
    setState(() {
      if (_selectedIndexes.contains(index)) {
        _selectedIndexes.remove(index);
      } else {
        _selectedIndexes.add(index);
      }
    });
  }


  List<Map<String, dynamic>> get _selectedCharacters =>
      _selectedIndexes.map((i) => _characters[i]).toList();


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
          '$reason\nUpgrade to Pro or Elite to unlock more.',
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
              _loadCharacters();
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


  void _confirmDeleteCharacter(Map<String, dynamic> character, int index) {
    final isDbCharacter = character.containsKey('world_id');
    if (!isDbCharacter) return;


    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Delete Character?',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        content: Text(
          '"${character['name']}" will be permanently removed from this world.',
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
              await _deleteCharacter(character['id'].toString(), index);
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


  Future<void> _deleteCharacter(String characterId, int index) async {
    try {
      await SupabaseService.deleteCharacter(characterId);
      if (mounted) {
        setState(() {
          _characters.removeAt(index);
          _selectedIndexes.remove(index);
          _selectedIndexes = _selectedIndexes
              .map((i) => i > index ? i - 1 : i)
              .toSet();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Character deleted.',
              style: TextStyle(fontSize: 13.sp),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error deleting character: $e',
              style: TextStyle(fontSize: 13.sp),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }


  void _handleCreateCharacter() {
    final maxChars = SubscriptionLimits.get(_tier, 'max_characters');
    final dbCharCount =
        _characters.where((c) => c.containsKey('world_id')).length;


    if (maxChars != null && dbCharCount >= maxChars) {
      _showUpgradeDialog(
        "You've reached the $maxChars character limit on your current plan.",
      );
      return;
    }


    _showCreateCharacterDialog();
  }


  void _showCreateCharacterDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController(); // ✅ NEW
    String selectedRole = 'Hero';
    String selectedType = 'Brave Warrior';


    final roles = ['Hero', 'Sidekick', 'Mentor', 'Villain'];
    final types = [
      'Brave Warrior',
      'Wise Sorcerer',
      'Dark Sorceress',
      'Cunning Rogue',
      'Gentle Healer',
    ];


    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Create New Character',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16.sp),
          ),
          content: SingleChildScrollView( // ✅ wrap in scroll for smaller screens
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Character Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  items: roles
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (val) =>
                      setDialogState(() => selectedRole = val!),
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  items: types
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) =>
                      setDialogState(() => selectedType = val!),
                ),
                SizedBox(height: 12.h),
                // ✅ NEW: Personality/description field
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Personality (optional)',
                    hintText:
                        'e.g. Brave but reckless, speaks in riddles, secretly evil...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(fontSize: 14.sp)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) return;
                await SupabaseService.createCharacter(
                  widget.worldId,
                  nameController.text.trim(),
                  selectedRole,
                  selectedType,
                  descriptionController.text.trim(), // ✅ NEW
                );
                Navigator.pop(context);
                await _loadCharacters();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: Text('Save', style: TextStyle(fontSize: 14.sp)),
            ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final maxChars = SubscriptionLimits.get(_tier, 'max_characters');
    final dbCharCount =
        _characters.where((c) => c.containsKey('world_id')).length;


    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              size: 18.sp, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Choose Characters',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Center(
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E88E5),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${_selectedIndexes.length} selected',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (maxChars != null)
                  Container(
                    margin: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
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
                              'Characters Used',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF444444),
                              ),
                            ),
                            Text(
                              '$dbCharCount / $maxChars',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: dbCharCount >= maxChars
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
                            value:
                                maxChars > 0 ? dbCharCount / maxChars : 0,
                            minHeight: 6.h,
                            backgroundColor: const Color(0xFFE3F2FD),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              dbCharCount >= maxChars
                                  ? Colors.redAccent
                                  : const Color(0xFF1E88E5),
                            ),
                          ),
                        ),
                        if (dbCharCount >= maxChars)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h),
                            child: GestureDetector(
                              onTap: () async {
                                await Navigator.pushNamed(
                                    context, AppRoutes.subscription);
                                _loadCharacters();
                              },
                              child: Text(
                                '⭐ Upgrade to add more characters',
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
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          widget.world['title'] ?? '',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1E88E5),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Tap to select · Long press to delete',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF666666),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          'Main Cast',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF111111),
                          ),
                        ),
                        SizedBox(height: 14.h),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _characters.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (context, index) {
                            final isSelected =
                                _selectedIndexes.contains(index);
                            final isDbChar = _characters[index]
                                .containsKey('world_id');
                            return _CharacterCard(
                              character: _characters[index],
                              isSelected: isSelected,
                              onTap: () => _toggleSelection(index),
                              onLongPress: isDbChar
                                  ? () => _confirmDeleteCharacter(
                                      _characters[index], index)
                                  : null,
                            );
                          },
                        ),
                        SizedBox(height: 20.h),
                        GestureDetector(
                          onTap: _handleCreateCharacter,
                          child: Column(
                            children: [
                              Container(
                                width: 56.w,
                                height: 56.h,
                                decoration: BoxDecoration(
                                  color: maxChars != null &&
                                          dbCharCount >= maxChars
                                      ? const Color(0xFFBBDEFB)
                                      : const Color(0xFF1E88E5),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF1E88E5)
                                          .withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  maxChars != null && dbCharCount >= maxChars
                                      ? Icons.lock
                                      : Icons.add,
                                  color: Colors.white,
                                  size: 28.sp,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                maxChars != null && dbCharCount >= maxChars
                                    ? '⭐ Upgrade to Add More'
                                    : 'Create New Character',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: maxChars != null &&
                                          dbCharCount >= maxChars
                                      ? const Color(0xFF1E88E5)
                                      : const Color(0xFF111111),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                maxChars != null && dbCharCount >= maxChars
                                    ? 'You\'ve reached the $maxChars character limit'
                                    : 'Build a unique hero, sidekick, or villain.',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: const Color(0xFF888888),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),


                Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      if (_selectedIndexes.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: const Color(0xFF1E88E5),
                                size: 16.sp,
                              ),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: Text(
                                  _selectedCharacters
                                      .map((c) => c['name'])
                                      .join(', '),
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: const Color(0xFF555555),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton(
                          onPressed: _selectedIndexes.isEmpty
                              ? null
                              : () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AdventureScreen(
                                        worldId: widget.worldId,
                                        world: widget.world,
                                        characters: _selectedCharacters,
                                      ),
                                    ),
                                  );
                                  _loadCharacters();
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E88E5),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFFBBDEFB),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            _selectedIndexes.isEmpty
                                ? 'Select at least 1 character'
                                : 'Continue to Adventure (${_selectedIndexes.length})',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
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
}


// ── Character Card ─────────────────────────────────────────────────────────


class _CharacterCard extends StatelessWidget {
  final Map<String, dynamic> character;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;


  const _CharacterCard({
    required this.character,
    required this.isSelected,
    required this.onTap,
    this.onLongPress,
  });


  @override
  Widget build(BuildContext context) {
    final isDbChar = character.containsKey('world_id');


    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF1E88E5)
                : const Color(0xFFEDEDED),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF1E88E5).withOpacity(0.15)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(13.r),
                    topRight: Radius.circular(13.r),
                  ),
                  child: Stack(
                    children: [
                      Image.asset(
                        character['image'] as String? ??
                            'assets/images/image1.png',
                        width: double.infinity,
                        height: 130.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          height: 130.h,
                          color: const Color(0xFFE3F2FD),
                          child: Icon(
                            Icons.person,
                            size: 50.sp,
                            color: const Color(0xFF1E88E5),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 5.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF1E88E5)
                                : const Color(0xFF1E88E5).withOpacity(0.7),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(13.r),
                              topRight: Radius.circular(13.r),
                            ),
                          ),
                          child: Text(
                            character['role'] as String,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 4.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        character['name'] as String,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF111111),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        character['type'] as String,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: const Color(0xFF888888),
                        ),
                      ),
                      // ✅ NEW: show personality hint on card if exists
                      if ((character['description'] ?? '').toString().isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 3.h),
                          child: Text(
                            character['description'].toString(),
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: const Color(0xFF1E88E5),
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (isSelected)
              Positioned(
                top: 8.h,
                right: 8.w,
                child: Container(
                  width: 24.w,
                  height: 24.h,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E88E5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, color: Colors.white, size: 14.sp),
                ),
              ),
            if (isDbChar)
              Positioned(
                bottom: 8.h,
                right: 8.w,
                child: Icon(
                  Icons.delete_outline,
                  size: 14.sp,
                  color: const Color(0xFFCCCCCC),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
