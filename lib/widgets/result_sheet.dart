import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/drink.dart';
import '../providers/bar_brain_provider.dart';

const _bg2 = Color(0xFF141416);
const _gold = Color(0xFFC9A84C);
const _goldLight = Color(0xFFF0D080);
const _goldDark = Color(0xFF8B6914);
const _textColor = Color(0xFFF2EDE4);
const _text2 = Color(0xFFA89880);
const _text3 = Color(0xFF6B5E50);
const _border = Color(0x2EC9A84C);
const _border2 = Color(0x59C9A84C);

Future<void> showDrinkResult(
  BuildContext context,
  Drink drink, {
  required Future<void> Function() onTryAnother,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.7),
    builder: (_) => _DrinkResultSheet(
      drink: drink,
      onTryAnother: onTryAnother,
    ),
  );
}

class _DrinkResultSheet extends StatefulWidget {
  final Drink drink;
  final Future<void> Function() onTryAnother;

  const _DrinkResultSheet({required this.drink, required this.onTryAnother});

  @override
  State<_DrinkResultSheet> createState() => _DrinkResultSheetState();
}

class _DrinkResultSheetState extends State<_DrinkResultSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Animation<double> _stagger(double start, double end) => CurvedAnimation(
        parent: _ctrl,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );

  @override
  Widget build(BuildContext context) {
    final d = widget.drink;
    final ca = _hexColor(d.colorA);
    final cb = _hexColor(d.colorB);
    final onGrad = _contrastColor(ca);

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: _bg2,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: _border2),
        ),
        child: Column(
          children: [
            // ── Gradient image header ──────────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: SizedBox(
                height: 200,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gradient background
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [ca, cb],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    // Decorative circles
                    CustomPaint(painter: _CirclePainter(ca, cb)),
                    // Drag handle
                    Positioned(
                      top: 12,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: onGrad.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    // Action buttons top-right
                    Positioned(
                      top: 8,
                      right: 12,
                      child: Row(
                        children: [
                          Consumer<BarBrainProvider>(
                            builder: (_, p, __) {
                              final saved = p.isSaved(d.name);
                              return GestureDetector(
                                onTap: () => p.toggleSaved(d),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                    color: saved ? Colors.white : Colors.white70,
                                    size: 17,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.close_rounded,
                                  color: Colors.white70, size: 17),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Big emoji center
                    Center(
                      child: Text(d.emoji,
                          style: const TextStyle(fontSize: 72)),
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable content
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  // Name
                  _FadeSlide(
                    animation: _stagger(0.0, 0.2),
                    child: Text(
                      d.name,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Badge + tagline
                  _FadeSlide(
                    animation: _stagger(0.08, 0.28),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: ca.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: ca.withValues(alpha: 0.5)),
                          ),
                          child: Text(d.category,
                              style: TextStyle(color: ca, fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  if (d.tagline.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _FadeSlide(
                      animation: _stagger(0.12, 0.32),
                      child: Text(
                        '"${d.tagline}"',
                        style: GoogleFonts.playfairDisplay(
                          color: _gold,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Description
                  _FadeSlide(
                    animation: _stagger(0.18, 0.38),
                    child: Text(
                      d.description,
                      style: const TextStyle(color: _text2, fontSize: 14, height: 1.6),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Ingredients
                  _FadeSlide(
                    animation: _stagger(0.25, 0.42),
                    child: _SectionLabel('Ingredients'),
                  ),
                  const SizedBox(height: 10),
                  ...d.ingredients.asMap().entries.map((e) {
                    final delay = 0.28 + e.key * 0.04;
                    return _FadeSlide(
                      animation: _stagger(delay, delay + 0.2),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 7, right: 10),
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _gold.withValues(alpha: 0.7),
                              ),
                            ),
                            Expanded(
                              child: Text(e.value,
                                  style: const TextStyle(
                                      color: _textColor, fontSize: 13, height: 1.4)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),

                  // Steps
                  _FadeSlide(
                    animation: _stagger(0.44, 0.6),
                    child: _SectionLabel('How to Make It'),
                  ),
                  const SizedBox(height: 10),
                  ...d.steps.asMap().entries.map((e) {
                    final delay = 0.48 + e.key * 0.05;
                    return _FadeSlide(
                      animation: _stagger(delay, delay + 0.22),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(right: 12),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _gold.withValues(alpha: 0.12),
                                border: Border.all(color: _border),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${e.key + 1}',
                                style: const TextStyle(
                                    color: _gold, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(e.value,
                                    style: const TextStyle(
                                        color: _text2, fontSize: 13, height: 1.5)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  // Tip
                  if (d.bartenderTip.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _FadeSlide(
                      animation: _stagger(0.72, 0.9),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _gold.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _gold.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('💡', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: RichText(
                                text: TextSpan(children: [
                                  const TextSpan(
                                    text: 'Bartender\'s Tip: ',
                                    style: TextStyle(
                                        color: _gold,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13),
                                  ),
                                  TextSpan(
                                    text: d.bartenderTip,
                                    style: const TextStyle(
                                        color: _text2, fontSize: 13, height: 1.5),
                                  ),
                                ]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Try Another
                  _FadeSlide(
                    animation: _stagger(0.82, 1.0),
                    child: GestureDetector(
                      onTap: _loading
                          ? null
                          : () async {
                              setState(() => _loading = true);
                              Navigator.pop(context);
                              await widget.onTryAnother();
                            },
                      child: AnimatedOpacity(
                        opacity: _loading ? 0.5 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [_goldDark, _gold, _goldLight],
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('✨', style: TextStyle(fontSize: 15)),
                              const SizedBox(width: 8),
                              Text(
                                'Try Another',
                                style: GoogleFonts.playfairDisplay(
                                  color: _bg2,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

Color _hexColor(String hex) {
  try {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  } catch (_) {
    return const Color(0xFFC9A84C);
  }
}

Color _contrastColor(Color bg) {
  return bg.computeLuminance() > 0.4
      ? const Color(0xFF0A0A0B)
      : Colors.white;
}

class _CirclePainter extends CustomPainter {
  final Color ca;
  final Color cb;
  const _CirclePainter(this.ca, this.cb);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..blendMode = BlendMode.overlay;
    p.color = Colors.white.withValues(alpha: 0.15);
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.15), 80, p);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.85), 60, p);
    p.color = Colors.white.withValues(alpha: 0.07);
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 1.1),
        size.width * 0.6, p);
  }

  @override
  bool shouldRepaint(_CirclePainter old) => false;
}

class _FadeSlide extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const _FadeSlide({required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
          color: _text3, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700),
    );
  }
}
