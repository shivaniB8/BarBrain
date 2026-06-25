import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'main_screen.dart';

const _bg   = Color(0xFF0A0A0B);
const _gold = Color(0xFFC9A84C);
const _goldLight = Color(0xFFF0D080);
const _goldDark = Color(0xFF8B6914);
const _text2 = Color(0xFFA89880);
const _text3 = Color(0xFF6B5E50);
const _border2 = Color(0x59C9A84C);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardPage(
      emoji: '🍸',
      title: 'Welcome to BarBrain',
      subtitle: 'Your personal AI mixologist, always\nready to craft the perfect drink.',
    ),
    _OnboardPage(
      emoji: '🥃',
      title: 'Tell Me What You Have',
      subtitle: 'List your spirits, mixers, and garnishes.\nI\'ll work with exactly what\'s on your shelf.',
    ),
    _OnboardPage(
      emoji: '✨',
      title: 'Get Your Perfect Recipe',
      subtitle: 'Powered by Google Gemini.\nFree, fast, and always creative.',
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bb_onboarded', true);
    if (!mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _pages[i],
              ),
            ),

            // Dots + button
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
              child: Column(
                children: [
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _page == i ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: _page == i
                              ? _gold
                              : _text3.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Action button
                  GestureDetector(
                    onTap: isLast
                        ? _finish
                        : () => _pageCtrl.nextPage(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                            ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [_goldDark, _gold, _goldLight],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _gold.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          isLast ? 'Get Started' : 'Next',
                          style: GoogleFonts.playfairDisplay(
                            color: _bg,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (!isLast) ...[
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _finish,
                      child: const Text(
                        'Skip',
                        style: TextStyle(color: _text3, fontSize: 13),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;

  const _OnboardPage({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 32),
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [_goldLight, _gold],
            ).createShader(b),
            child: Text(
              title,
              style: GoogleFonts.playfairDisplay(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            style: const TextStyle(
                color: _text2, fontSize: 14, height: 1.6),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          // Decorative divider
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 24, height: 1, color: _border2),
              const SizedBox(width: 8),
              const Text('🍋', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 8),
              Container(width: 24, height: 1, color: _border2),
            ],
          ),
        ],
      ),
    );
  }
}
