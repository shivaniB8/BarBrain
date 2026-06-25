import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/drink.dart';
import '../providers/bar_brain_provider.dart';
import '../widgets/result_sheet.dart';

const _bg  = Color(0xFF0A0A0B);
const _bg2 = Color(0xFF141416);
const _gold      = Color(0xFFC9A84C);
const _goldLight = Color(0xFFF0D080);
const _goldDark  = Color(0xFF8B6914);
const _textColor = Color(0xFFF2EDE4);
const _text2     = Color(0xFFA89880);
const _text3     = Color(0xFF6B5E50);
const _border    = Color(0x2EC9A84C);
const _border2   = Color(0x59C9A84C);

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoLoad());
  }

  void _autoLoad() {
    if (!mounted) return;
    final p = context.read<BarBrainProvider>();
    if ((p.myBar.isNotEmpty || p.tasteProfileSet) &&
        p.recommendations.isEmpty &&
        !p.isLoadingRecs &&
        p.hasApiKey) {
      p.generateRecommendations();
    }
  }

  void _openSheet(Drink drink) {
    showDrinkResult(
      context,
      drink,
      onTryAnother: () =>
          context.read<BarBrainProvider>().generateRecommendations(),
    );
  }

  void _showPrefsSheet() {
    final p = context.read<BarBrainProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PrefsSheet(
        initialCats: p.tasteCats,
        initialVibes: p.tasteVibes,
        onSave: (cats, vibes) async {
          await context.read<BarBrainProvider>().saveTasteProfile(cats, vibes);
          if (!mounted) return;
          context.read<BarBrainProvider>().generateRecommendations();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BarBrainProvider>();

    if (!p.tasteProfileSet && p.myBar.isEmpty) {
      return _TasteQuestionnaire(onComplete: _autoLoad);
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(p),
          Expanded(child: _buildBody(p)),
        ],
      ),
    );
  }

  Widget _buildHeader(BarBrainProvider p) {
    final subtitle = p.myBar.isNotEmpty
        ? 'Based on your bar · ${p.myBar.length} item${p.myBar.length == 1 ? '' : 's'}'
        : 'Based on your taste preferences';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [_goldLight, _gold],
                  ).createShader(b),
                  child: Text(
                    'For You',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: _text2, fontSize: 12),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _showPrefsSheet,
            child: _HeaderIconBtn(icon: Icons.tune_rounded),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: p.isLoadingRecs
                ? null
                : () => context
                    .read<BarBrainProvider>()
                    .generateRecommendations(),
            child: p.isLoadingRecs
                ? Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _border),
                    ),
                    child: const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(_gold),
                      ),
                    ),
                  )
                : _HeaderIconBtn(icon: Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BarBrainProvider p) {
    if (!p.hasApiKey) return _NoApiKey();

    if (p.isLoadingRecs) return _LoadingState();

    if (p.recsError != null) {
      return _ErrorState(
        error: p.recsError!,
        onRetry: () =>
            context.read<BarBrainProvider>().generateRecommendations(),
      );
    }

    if (p.recommendations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🍸', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(
              'Ready to craft your picks',
              style: GoogleFonts.playfairDisplay(
                color: _text2,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () =>
                  context.read<BarBrainProvider>().generateRecommendations(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient:
                      const LinearGradient(colors: [_goldDark, _gold]),
                ),
                child: const Text(
                  '✨ Get Recommendations',
                  style: TextStyle(
                    color: _bg,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: p.recommendations.length,
      itemBuilder: (_, i) => _RecCard(
        drink: p.recommendations[i],
        onTap: () => _openSheet(p.recommendations[i]),
      ),
    );
  }
}

// ── First-time taste questionnaire ────────────────────────────────────────────
class _TasteQuestionnaire extends StatefulWidget {
  final VoidCallback onComplete;
  const _TasteQuestionnaire({required this.onComplete});

  @override
  State<_TasteQuestionnaire> createState() => _TasteQuestionnaireState();
}

class _TasteQuestionnaireState extends State<_TasteQuestionnaire> {
  final Set<String> _cats  = {};
  final Set<String> _vibes = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🍹', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                colors: [_goldLight, _gold],
              ).createShader(b),
              child: Text(
                "What's your taste?",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Help me craft your perfect recommendations',
              style: TextStyle(color: _text2, fontSize: 13),
            ),
            const SizedBox(height: 28),

            _sectionLabel('I ENJOY...'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kCategories.map((c) {
                final active = _cats.contains(c['id']);
                return _TastePill(
                  label: c['label']!,
                  active: active,
                  onTap: () => setState(() {
                    if (active) { _cats.remove(c['id']!); } else { _cats.add(c['id']!); }
                  }),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            _sectionLabel('MY VIBE IS...'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kVibes.map((v) {
                final active = _vibes.contains(v['id']);
                return _TastePill(
                  label: v['label']!,
                  active: active,
                  onTap: () => setState(() {
                    if (active) { _vibes.remove(v['id']!); } else { _vibes.add(v['id']!); }
                  }),
                );
              }).toList(),
            ),

            const SizedBox(height: 36),

            GestureDetector(
              onTap: () async {
                await context.read<BarBrainProvider>().saveTasteProfile(
                      _cats.toList(),
                      _vibes.toList(),
                    );
                widget.onComplete();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [_goldDark, _gold, _goldLight],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _gold.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('✨', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Text(
                        'Find My Drinks',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          color: _bg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'You can change preferences anytime',
                style: TextStyle(color: _text3, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Preferences bottom sheet ──────────────────────────────────────────────────
class _PrefsSheet extends StatefulWidget {
  final List<String> initialCats;
  final List<String> initialVibes;
  final Future<void> Function(List<String> cats, List<String> vibes) onSave;
  const _PrefsSheet({
    required this.initialCats,
    required this.initialVibes,
    required this.onSave,
  });

  @override
  State<_PrefsSheet> createState() => _PrefsSheetState();
}

class _PrefsSheetState extends State<_PrefsSheet> {
  late final Set<String> _cats;
  late final Set<String> _vibes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _cats  = Set<String>.from(widget.initialCats);
    _vibes = Set<String>.from(widget.initialVibes);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _text3,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Taste Preferences',
            style: GoogleFonts.playfairDisplay(
              color: _gold,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),

          _sectionLabel('I ENJOY...'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kCategories.map((c) {
              final active = _cats.contains(c['id']);
              return _TastePill(
                label: c['label']!,
                active: active,
                onTap: () => setState(() {
                  if (active) { _cats.remove(c['id']!); } else { _cats.add(c['id']!); }
                }),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          _sectionLabel('MY VIBE IS...'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kVibes.map((v) {
              final active = _vibes.contains(v['id']);
              return _TastePill(
                label: v['label']!,
                active: active,
                onTap: () => setState(() {
                  if (active) { _vibes.remove(v['id']!); } else { _vibes.add(v['id']!); }
                }),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),
          GestureDetector(
            onTap: _saving
                ? null
                : () async {
                    setState(() => _saving = true);
                    final nav = Navigator.of(context);
                    await widget.onSave(_cats.toList(), _vibes.toList());
                    if (mounted) nav.pop();
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                    colors: [_goldDark, _gold, _goldLight]),
              ),
              child: Center(
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation(Color(0xFF0A0A0B)),
                        ),
                      )
                    : Text(
                        'Update Recommendations',
                        style: TextStyle(
                          color: _bg,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Recommendation card ────────────────────────────────────────────────────────
class _RecCard extends StatelessWidget {
  final Drink drink;
  final VoidCallback onTap;
  const _RecCard({required this.drink, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ca = _hexColor(drink.colorA);
    final cb = _hexColor(drink.colorB);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border2),
          color: const Color(0xFF141416),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gradient image header
            Container(
              height: 130,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [ca, cb],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  // Subtle pattern overlay
                  Positioned.fill(
                    child: CustomPaint(painter: _CirclePainter(ca, cb)),
                  ),
                  // Emoji centered
                  Center(
                    child: Text(
                      drink.emoji,
                      style: const TextStyle(fontSize: 64),
                    ),
                  ),
                  // Category badge top-right
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        drink.category,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    drink.name,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '"${drink.tagline}"',
                    style: const TextStyle(
                      color: _text2,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(colors: [ca, cb]),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Recipe',
                          style: TextStyle(
                            color: _contrastColor(ca),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded,
                            color: _contrastColor(ca), size: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Loading state ──────────────────────────────────────────────────────────────
class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(_gold),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Crafting your recommendations…',
            style: TextStyle(color: _text2, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ── Error state ────────────────────────────────────────────────────────────────
class _ErrorState extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('⚠️', style: TextStyle(fontSize: 36)),
            const SizedBox(height: 12),
            Text(
              error,
              style: const TextStyle(color: _text2, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border2),
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── No API key state ──────────────────────────────────────────────────────────
class _NoApiKey extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔑', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 16),
            Text(
              'API Key Required',
              style: GoogleFonts.playfairDisplay(
                color: _text2,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your Gemini API key in the Mix tab to unlock recommendations',
              style: TextStyle(color: _text3, fontSize: 12, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => context.read<BarBrainProvider>().setTab(1),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient:
                      const LinearGradient(colors: [_goldDark, _gold]),
                ),
                child: const Text(
                  'Go to Mix tab →',
                  style: TextStyle(
                    color: Color(0xFF0A0A0B),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared small widgets ──────────────────────────────────────────────────────

class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  const _HeaderIconBtn({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Icon(icon, color: _text3, size: 17),
    );
  }
}

class _TastePill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TastePill(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: active
              ? _gold.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: active ? _gold : _border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? _gold : _text2,
            fontSize: 13,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ── Color helpers ──────────────────────────────────────────────────────────────

Color _hexColor(String hex) {
  try {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  } catch (_) {
    return const Color(0xFFC9A84C);
  }
}

Color _contrastColor(Color bg) {
  final luminance = bg.computeLuminance();
  return luminance > 0.4 ? const Color(0xFF0A0A0B) : Colors.white;
}

class _CirclePainter extends CustomPainter {
  final Color ca;
  final Color cb;
  const _CirclePainter(this.ca, this.cb);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..blendMode = BlendMode.overlay;
    p.color = Colors.white.withValues(alpha: 0.12);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.2), 60, p);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.8), 45, p);
  }

  @override
  bool shouldRepaint(_CirclePainter old) => false;
}

Widget _sectionLabel(String text) => Text(
      text,
      style: const TextStyle(
        color: _text3,
        fontSize: 10,
        letterSpacing: 1.3,
        fontWeight: FontWeight.w600,
      ),
    );
