import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/bar_brain_provider.dart';
import '../widgets/result_sheet.dart';

const _gold = Color(0xFFC9A84C);
const _goldLight = Color(0xFFF0D080);
const _text2 = Color(0xFFA89880);
const _text3 = Color(0xFF6B5E50);
const _border = Color(0x2EC9A84C);
const _border2 = Color(0x59C9A84C);
const _textColor = Color(0xFFF2EDE4);

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<BarBrainProvider>().savedRecipes;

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
                    'Saved Recipes',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${saved.length} cocktail${saved.length == 1 ? '' : 's'} saved',
                  style: const TextStyle(color: _text2, fontSize: 12),
                ),
              ],
            ),
          ),

          Expanded(
            child: saved.isEmpty
                ? _EmptySaved()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: saved.length,
                    itemBuilder: (ctx, i) {
                      final recipe = saved[i];
                      return _SavedCard(
                        name: recipe.drink.name,
                        category: recipe.drink.category,
                        tagline: recipe.drink.tagline,
                        savedAt: recipe.savedAt,
                        onTap: () => showDrinkResult(
                          ctx,
                          recipe.drink,
                          onTryAnother: () async {
                            // Navigate to Mix tab for a new suggestion
                            context.read<BarBrainProvider>().setTab(0);
                          },
                        ),
                        onDelete: () =>
                            context.read<BarBrainProvider>().removeSaved(recipe.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  final String name;
  final String category;
  final String tagline;
  final DateTime savedAt;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SavedCard({
    required this.name,
    required this.category,
    required this.tagline,
    required this.savedAt,
    required this.onTap,
    required this.onDelete,
  });

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.playfairDisplay(
                      color: _textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _gold.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _border2),
                        ),
                        child: Text(category,
                            style: const TextStyle(
                                color: _gold, fontSize: 10)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(savedAt),
                        style:
                            const TextStyle(color: _text3, fontSize: 11),
                      ),
                    ],
                  ),
                  if (tagline.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '"$tagline"',
                      style: const TextStyle(
                          color: _text2,
                          fontSize: 12,
                          fontStyle: FontStyle.italic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                const Icon(Icons.chevron_right_rounded,
                    color: _text3, size: 20),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _border),
                    ),
                    child: const Icon(Icons.delete_outline_rounded,
                        color: _text3, size: 15),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySaved extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔖', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            'No saved recipes',
            style: GoogleFonts.playfairDisplay(
              color: _text2,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the bookmark icon on any cocktail\nto save it for later',
            style: TextStyle(color: _text3, fontSize: 13, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
