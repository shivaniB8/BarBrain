import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bar_brain_provider.dart';
import 'home_screen.dart';
import 'my_bar_screen.dart';
import 'recommendations_screen.dart';
import 'saved_screen.dart';

const _bg   = Color(0xFF0A0A0B);
const _gold = Color(0xFFC9A84C);
const _text3 = Color(0xFF6B5E50);
const _border = Color(0x2EC9A84C);

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarBrainProvider>();

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Animated glow background
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _bgCtrl,
              builder: (_, __) => CustomPaint(
                painter: _GlowPainter(_bgCtrl.value),
                child: const SizedBox.expand(),
              ),
            ),
          ),

          IndexedStack(
            index: provider.currentTab,
            children: const [
              RecommendationsScreen(),
              MixScreen(),
              MyBarScreen(),
              SavedScreen(),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: provider.currentTab,
        onTap: provider.setTab,
      ),
    );
  }
}

// ── Glow painter (shared background) ─────────────────────────────────────────
class _GlowPainter extends CustomPainter {
  final double t;
  const _GlowPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    void orb(double cx, double cy, double r, double alpha) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [_gold.withValues(alpha: alpha), Colors.transparent],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
        ..blendMode = BlendMode.screen;
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }

    final s = math.sin(t * math.pi);
    final c = math.cos(t * math.pi);

    orb(
      size.width * 0.15 + size.width * 0.08 * s,
      size.height * 0.25 + size.height * 0.04 * c,
      size.width * 0.55,
      0.10,
    );
    orb(
      size.width * 0.85 - size.width * 0.07 * s,
      size.height * 0.75 - size.height * 0.05 * c,
      size.width * 0.45,
      0.07,
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => t != old.t;
}

// ── Bottom nav bar ────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _bg,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: Colors.transparent,
        selectedItemColor: _gold,
        unselectedItemColor: _text3,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome_rounded),
            label: 'For You',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.blender_rounded),
            label: 'Mix',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_bar_rounded),
            label: 'My Bar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
