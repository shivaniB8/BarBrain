import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/drink.dart';
import '../providers/bar_brain_provider.dart';
import '../widgets/result_sheet.dart';
import 'onboarding_screen.dart';

// ── Palette ────────────────────────────────────────────────────────────────
const _bg = Color(0xFF0A0A0B);
const _bg3 = Color(0xFF1C1C20);
const _gold = Color(0xFFC9A84C);
const _goldLight = Color(0xFFF0D080);
const _goldDark = Color(0xFF8B6914);
const _textColor = Color(0xFFF2EDE4);
const _text2 = Color(0xFFA89880);
const _text3 = Color(0xFF6B5E50);
const _danger = Color(0xFFE74C3C);
const _border = Color(0x2EC9A84C);
const _border2 = Color(0x59C9A84C);

// ── MixScreen ──────────────────────────────────────────────────────────────
class MixScreen extends StatefulWidget {
  const MixScreen({super.key});

  @override
  State<MixScreen> createState() => _MixScreenState();
}

class _MixScreenState extends State<MixScreen> {
  Future<void> _onGenerate() async {
    final provider = context.read<BarBrainProvider>();
    if (!provider.hasApiKey) {
      final saved = await _showApiKeyDialog(context, provider.apiKey);
      if (!saved || !mounted) return;
    }
    await context.read<BarBrainProvider>().generate();
    if (!mounted) return;
    final drink = context.read<BarBrainProvider>().currentDrink;
    if (drink != null) _openSheet(drink);
  }

  void _openSheet(Drink drink) {
    showDrinkResult(
      context,
      drink,
      onTryAnother: () async {
        await context.read<BarBrainProvider>().generate();
        if (!mounted) return;
        final next = context.read<BarBrainProvider>().currentDrink;
        if (next != null) _openSheet(next);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _Header(
            onKeyTap: () async {
              final p = context.read<BarBrainProvider>();
              await _showApiKeyDialog(context, p.apiKey);
            },
            onInfoTap: () => Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const OnboardingScreen(),
                transitionsBuilder: (_, anim, __, child) =>
                    FadeTransition(opacity: anim, child: child),
                transitionDuration: const Duration(milliseconds: 300),
              ),
            ),
            onResetTap: () => _showResetDialog(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _IngredientsPanel(),
                  const SizedBox(height: 12),
                  const _PreferencesPanel(),
                  const SizedBox(height: 18),
                  const _ErrorBanner(),
                  _GenerateButton(onTap: _onGenerate),
                  const SizedBox(height: 20),
                  const _HistorySection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reset dialog ──────────────────────────────────────────────────────────
void _showResetDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF141416),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _border2),
      ),
      title: Text('Reset App',
          style: GoogleFonts.playfairDisplay(color: _danger, fontSize: 18)),
      content: const Text(
        'This will clear all data — bar items, saved recipes, taste profile, and API key.',
        style: TextStyle(color: _text2, fontSize: 13, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: _text3)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _danger,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            context.read<BarBrainProvider>().resetAll();
            Navigator.pop(context);
          },
          child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}

// ── API key dialog ─────────────────────────────────────────────────────────
Future<bool> _showApiKeyDialog(BuildContext context, String current) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _ApiKeyDialog(current: current),
  );
  return result ?? false;
}

class _ApiKeyDialog extends StatefulWidget {
  final String current;
  const _ApiKeyDialog({required this.current});

  @override
  State<_ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<_ApiKeyDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.current);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF141416),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _border2),
      ),
      title: Text(
        'Gemini API Key',
        style: GoogleFonts.playfairDisplay(color: _gold, fontSize: 18),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Free tier · stored locally · never shared.',
            style: TextStyle(color: _text3, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            obscureText: true,
            style: const TextStyle(color: _textColor, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'AIza...',
              hintStyle: const TextStyle(color: _text3),
              filled: true,
              fillColor: _bg3,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _gold),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _border),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel', style: TextStyle(color: _text3)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: _bg,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            context.read<BarBrainProvider>().saveApiKey(_ctrl.text);
            Navigator.pop(context, true);
          },
          child: const Text('Save',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

// ── Glass panel ────────────────────────────────────────────────────────────
class _GlassPanel extends StatelessWidget {
  final Widget child;
  const _GlassPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white.withValues(alpha: 0.03),
            border: Border.all(color: _border2),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final VoidCallback onKeyTap;
  final VoidCallback onInfoTap;
  final VoidCallback onResetTap;
  const _Header({required this.onKeyTap, required this.onInfoTap, required this.onResetTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              const Text('🍸', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 4),
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(
                  colors: [_goldLight, _gold, _goldDark],
                ).createShader(b),
                child: Text(
                  'BarBrain',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Tell me what you have — I\'ll craft something worthy',
                style: TextStyle(color: _text2, fontSize: 12, letterSpacing: 0.2),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          Positioned(
            left: 0,
            top: 0,
            child: GestureDetector(
              onTap: onInfoTap,
              onLongPress: onResetTap,
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.info_outline_rounded,
                    color: _text3, size: 17),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: onKeyTap,
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.key_rounded, color: _text3, size: 17),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Panel title row ────────────────────────────────────────────────────────
Widget _panelTitle(String text, IconData icon) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: _gold, size: 15),
          const SizedBox(width: 7),
          Text(
            text,
            style: GoogleFonts.playfairDisplay(
              color: _gold,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );

// ── Ingredients Panel ───────────────────────────────────────────────────────
class _IngredientsPanel extends StatefulWidget {
  const _IngredientsPanel();

  @override
  State<_IngredientsPanel> createState() => _IngredientsPanelState();
}

class _IngredientsPanelState extends State<_IngredientsPanel> {
  final _ctrl = TextEditingController();

  void _add() {
    context.read<BarBrainProvider>().addIngredient(_ctrl.text);
    _ctrl.clear();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ings = context.watch<BarBrainProvider>().ingredients;

    return _GlassPanel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _panelTitle('Your Ingredients', Icons.liquor_rounded),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: const TextStyle(color: _textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'e.g. vodka, mint, soda…',
                      hintStyle: const TextStyle(color: _text3, fontSize: 13),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.04),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _gold),
                      ),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _add,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [_goldDark, _gold]),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '+ Add',
                      style: TextStyle(
                        color: _bg,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (ings.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ings
                    .map((ing) => _IngTag(
                          name: ing,
                          onDelete: () => context
                              .read<BarBrainProvider>()
                              .removeIngredient(ing),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 6),
              Text(
                '${ings.length} ingredient${ings.length == 1 ? '' : 's'} added',
                style: const TextStyle(color: _text3, fontSize: 11),
              ),
            ],

            const SizedBox(height: 14),
            const Text(
              'QUICK ADD',
              style: TextStyle(
                  color: _text3,
                  fontSize: 10,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: kQuickAdd
                  .map((q) => GestureDetector(
                        onTap: () =>
                            context.read<BarBrainProvider>().addIngredient(q),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _border2),
                            color: Colors.white.withValues(alpha: 0.02),
                          ),
                          child: Text(q,
                              style: const TextStyle(
                                  color: _text2, fontSize: 11)),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngTag extends StatelessWidget {
  final String name;
  final VoidCallback onDelete;
  const _IngTag({required this.name, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 11, right: 5, top: 5, bottom: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _gold.withValues(alpha: 0.1),
        border: Border.all(color: _border2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name,
              style: const TextStyle(color: _textColor, fontSize: 12)),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close_rounded, color: _text3, size: 14),
          ),
        ],
      ),
    );
  }
}

// ── Preferences Panel ───────────────────────────────────────────────────────
class _PreferencesPanel extends StatelessWidget {
  const _PreferencesPanel();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarBrainProvider>();

    return _GlassPanel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _panelTitle('What Are You Feeling?', Icons.tune_rounded),

            const Text('Drink type',
                style: TextStyle(color: _text3, fontSize: 11)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: kCategories.map((c) {
                  final active = provider.selectedCategory == c['id'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: _PillButton(
                      label: c['label']!,
                      active: active,
                      onTap: () => context
                          .read<BarBrainProvider>()
                          .toggleCategory(c['id']!),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            const Text('Vibe',
                style: TextStyle(color: _text3, fontSize: 11)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: kVibes.map((v) {
                  final active = provider.selectedVibe == v['id'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: _PillButton(
                      label: v['label']!,
                      active: active,
                      onTap: () => context
                          .read<BarBrainProvider>()
                          .toggleVibe(v['id']!),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _PillButton(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: active
              ? _gold.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: active ? _gold : _border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? _gold : _text2,
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ── Error banner ────────────────────────────────────────────────────────────
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner();

  @override
  Widget build(BuildContext context) {
    final error = context.watch<BarBrainProvider>().error;
    if (error == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: _danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _danger.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Text('⚠️', style: TextStyle(fontSize: 14)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(error,
                  style: const TextStyle(color: _danger, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Generate button ─────────────────────────────────────────────────────────
class _GenerateButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GenerateButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<BarBrainProvider>().isLoading;

    return GestureDetector(
      onTap: loading ? null : onTap,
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
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor:
                        AlwaysStoppedAnimation(Color(0xFF0A0A0B)),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('✨', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(
                      'Suggest a Drink',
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
    );
  }
}

// ── History ─────────────────────────────────────────────────────────────────
class _HistorySection extends StatelessWidget {
  const _HistorySection();

  @override
  Widget build(BuildContext context) {
    final history = context.watch<BarBrainProvider>().history;
    if (history.length < 2) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PREVIOUS SUGGESTIONS',
          style: TextStyle(
              color: _text3,
              fontSize: 10,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: history
              .skip(1)
              .map((h) => GestureDetector(
                    onTap: () async {
                      await context.read<BarBrainProvider>().regenFromHistory(h);
                      if (!context.mounted) return;
                      final drink =
                          context.read<BarBrainProvider>().currentDrink;
                      if (drink != null) {
                        context
                            .findAncestorStateOfType<_MixScreenState>()
                            ?._openSheet(drink);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _border),
                      ),
                      child: Text(h.name,
                          style: const TextStyle(
                              color: _text2, fontSize: 12)),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
