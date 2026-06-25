import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/bar_brain_provider.dart';

const _bg = Color(0xFF0A0A0B);
const _gold = Color(0xFFC9A84C);
const _goldLight = Color(0xFFF0D080);
const _goldDark = Color(0xFF8B6914);
const _textColor = Color(0xFFF2EDE4);
const _text2 = Color(0xFFA89880);
const _text3 = Color(0xFF6B5E50);
const _border = Color(0x2EC9A84C);
const _border2 = Color(0x59C9A84C);

class MyBarScreen extends StatefulWidget {
  const MyBarScreen({super.key});

  @override
  State<MyBarScreen> createState() => _MyBarScreenState();
}

class _MyBarScreenState extends State<MyBarScreen> {
  final _ctrl    = TextEditingController();
  final _picker  = ImagePicker();
  bool _scanning = false;

  void _add() {
    context.read<BarBrainProvider>().addToMyBar(_ctrl.text);
    _ctrl.clear();
  }

  Future<void> _scanBottle() async {
    final provider  = context.read<BarBrainProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF141416),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _text3,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Scan a Bottle',
              style: GoogleFonts.playfairDisplay(
                color: _gold,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'AI will detect the spirit from your photo',
              style: TextStyle(color: _text3, fontSize: 12),
            ),
            const SizedBox(height: 20),
            _SheetOption(
              icon: Icons.camera_alt_rounded,
              label: 'Take a Photo',
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            const SizedBox(height: 10),
            _SheetOption(
              icon: Icons.photo_library_rounded,
              label: 'Choose from Gallery',
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    final xfile = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (xfile == null || !mounted) return;

    setState(() => _scanning = true);
    final bytes    = await xfile.readAsBytes();
    final detected = await provider.detectBottle(bytes);
    if (!mounted) return;
    setState(() => _scanning = false);

    if (detected != null) {
      provider.addToMyBar(detected);
      messenger.showSnackBar(
        SnackBar(
          content: Text('✓ Added: $detected'),
          backgroundColor: _gold.withValues(alpha: 0.92),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Couldn't identify the bottle. Try adding manually."),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarBrainProvider>();
    final bar = provider.myBar;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [_goldLight, _gold],
                  ).createShader(b),
                  child: Text(
                    'My Bar',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your personal ingredient cabinet',
                  style: TextStyle(color: _text2, fontSize: 12),
                ),
              ],
            ),
          ),

          // Add input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _GlassPanel(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ctrl,
                            style: const TextStyle(
                                color: _textColor, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Add an ingredient…',
                              hintStyle: const TextStyle(
                                  color: _text3, fontSize: 13),
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.04),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 11),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: _border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: _border),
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
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _scanning ? null : _scanBottle,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white.withValues(alpha: 0.03),
                          border: Border.all(color: _border2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: _scanning
                              ? [
                                  const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(_gold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Scanning…',
                                    style: TextStyle(
                                        color: _text2, fontSize: 12),
                                  ),
                                ]
                              : [
                                  const Icon(Icons.camera_alt_rounded,
                                      color: _gold, size: 15),
                                  const SizedBox(width: 7),
                                  const Text(
                                    'Scan a bottle',
                                    style: TextStyle(
                                      color: _gold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Ingredient list
          Expanded(
            child: bar.isEmpty
                ? _EmptyBar()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: bar.length,
                    itemBuilder: (_, i) => _BarItem(
                      name: bar[i],
                      onDelete: () =>
                          context.read<BarBrainProvider>().removeFromMyBar(bar[i]),
                    ),
                  ),
          ),

          // Load into Mixer button
          if (bar.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: SafeArea(
                top: false,
                child: GestureDetector(
                  onTap: () {
                    context.read<BarBrainProvider>().loadMyBarToMixer();
                    context.read<BarBrainProvider>().setTab(1);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [_goldDark, _gold, _goldLight],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _gold.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🍹', style: TextStyle(fontSize: 15)),
                        const SizedBox(width: 8),
                        Text(
                          'Load into Mixer',
                          style: GoogleFonts.playfairDisplay(
                            color: _bg,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded,
                            color: _bg.withValues(alpha: 0.7), size: 16),
                      ],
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

class _BarItem extends StatelessWidget {
  final String name;
  final VoidCallback onDelete;
  const _BarItem({required this.name, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _gold.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(name,
                style:
                    const TextStyle(color: _textColor, fontSize: 14)),
          ),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _border),
              ),
              child: const Icon(Icons.close_rounded,
                  color: _text3, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🍾', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            'Your bar is empty',
            style: GoogleFonts.playfairDisplay(
              color: _text2,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add what\'s on your shelf\nand load it straight into the mixer',
            style: TextStyle(color: _text3, fontSize: 13, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SheetOption(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Icon(icon, color: _gold, size: 18),
            const SizedBox(width: 12),
            Text(label,
                style:
                    const TextStyle(color: _textColor, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  final Widget child;
  const _GlassPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white.withValues(alpha: 0.03),
            border: Border.all(color: _border2),
          ),
          child: child,
        ),
      ),
    );
  }
}
