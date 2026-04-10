import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../routes/app_routes.dart';
import '../services/supabase_service.dart';


class CreateWorldScreen extends StatefulWidget {
  const CreateWorldScreen({super.key});

  @override
  State<CreateWorldScreen> createState() => _CreateWorldScreenState();
}

class _CreateWorldScreenState extends State<CreateWorldScreen> {
  final TextEditingController _worldNameController = TextEditingController();
  bool _isLoading = false;

  String _selectedGenre      = 'Primary';
  String _selectedEra        = 'Ancient';
  String _selectedAtmosphere = 'Dark & Gritty';
  String _selectedTheme      = 'Power & Control';
  String _selectedTech       = 'Primitive';
  String _selectedMagic      = 'Not allowed';
  String _selectedDeath      = 'Permanent death';
  String _selectedTime       = 'Linear time';
  String _selectedMorality   = 'Hopeful';
  String _selectedViolence   = 'Minimal';

  final List<String> _genres      = ['Primary', 'Sci-Fi', 'Cyberpunk', 'Romance', 'Horror'];
  final List<String> _eras        = ['Ancient', 'Medieval', 'Present Day', 'Near Future', 'Far Future'];
  final List<String> _atmospheres = ['Dark & Gritty', 'Hopeful', 'Mysterious', 'Epic', 'Romantic', 'Peaceful', 'Chaotic'];
  final List<String> _themes      = ['Power & Control', 'Love & Sacrifice', 'Good vs Evil', 'Survival', 'Freedom vs Oppression', 'Fate', 'Identity & Self-Discovery', 'Fate vs Choice'];
  final List<String> _techs       = ['Primitive', 'Medieval', 'Modern', 'Futuristic'];
  final List<String> _magics      = ['Not allowed', 'Limited', 'Unlimited'];
  final List<String> _deaths      = ['Permanent death', 'Resurrection possible', 'No death'];
  final List<String> _times       = ['Linear time', 'Time travel allowed', 'Time loops'];
  final List<String> _moralities  = ['Hopeful', 'Neutral', 'Dark'];
  final List<String> _violences   = ['Minimal', 'Neutral', 'Extreme'];

  @override
  void dispose() {
    _worldNameController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    final worldName = _worldNameController.text.trim();

    if (worldName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a world name')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ── FIX: createWorld now returns the created world directly ──
      final newWorld = await SupabaseService.createWorld({
        'title':          worldName,
        'genre':          _selectedGenre,
        'era':            _selectedEra,
        'atmosphere':     _selectedAtmosphere,
        'theme':          _selectedTheme,
        'tech_level':     _selectedTech,
        'magic':          _selectedMagic,
        'death_rules':    _selectedDeath,
        'time_rules':     _selectedTime,
        'morality':       _selectedMorality,
        'violence_level': _selectedViolence,
        'is_published':   false,
      });

      if (context.mounted) {
        Navigator.pushNamed(
          context,
          AppRoutes.chooseCharacters,
          arguments: {'world': newWorld},  // ← guaranteed correct world
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create world: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Widget _buildSection(
    String title,
    List<String> options,
    String selected,
    ValueChanged<String> onSelect,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20.h),
        Text(
          title,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: options.map((option) {
            final bool isSelected = selected == option;
            return GestureDetector(
              onTap: () => onSelect(option),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 8.h,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF1E88E5)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(999.r),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF1E88E5)
                        : const Color(0xFFCCCCCC),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF333333),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
          'Create Your World',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 8.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Define the universe where your story will unfold',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: const Color(0xFF1E88E5),
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                        decorationColor: const Color(0xFF1E88E5),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // ── World Name ─────────────────────
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 8.w),
                        Expanded(
                          child: TextField(
                            controller: _worldNameController,
                            style: TextStyle(fontSize: 14.sp),
                            decoration: InputDecoration(
                              hintText: 'World Name  e.g. Neon Ashes',
                              hintStyle: TextStyle(
                                color: const Color(0xFFAAAAAA),
                                fontSize: 14.sp,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  _buildSection('Genre', _genres, _selectedGenre,
                      (v) => setState(() => _selectedGenre = v)),
                  _buildSection('Era', _eras, _selectedEra,
                      (v) => setState(() => _selectedEra = v)),
                  _buildSection('Atmosphere', _atmospheres, _selectedAtmosphere,
                      (v) => setState(() => _selectedAtmosphere = v)),
                  _buildSection('Central Theme', _themes, _selectedTheme,
                      (v) => setState(() => _selectedTheme = v)),
                  _buildSection('Technology Level', _techs, _selectedTech,
                      (v) => setState(() => _selectedTech = v)),
                  _buildSection('Magic & Superpowers', _magics, _selectedMagic,
                      (v) => setState(() => _selectedMagic = v)),
                  _buildSection('Death & Consequences', _deaths, _selectedDeath,
                      (v) => setState(() => _selectedDeath = v)),
                  _buildSection('Time Rules', _times, _selectedTime,
                      (v) => setState(() => _selectedTime = v)),
                  _buildSection('Morality & Tone', _moralities, _selectedMorality,
                      (v) => setState(() => _selectedMorality = v)),
                  _buildSection('Violence Level', _violences, _selectedViolence,
                      (v) => setState(() => _selectedViolence = v)),

                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),

          // ── Bottom button ──────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 28.h),
            child: SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: _isLoading
                    ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Continue to World Rules',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
