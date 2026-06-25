// Run with: dart run tool/create_icon.dart
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  const cx = size ~/ 2;

  final image = img.Image(width: size, height: size, numChannels: 4);

  // ── Dark background ──────────────────────────────────────────────────────
  final bg = img.ColorRgba8(10, 10, 11, 255);
  final gold = img.ColorRgba8(201, 168, 76, 255);
  final goldLight = img.ColorRgba8(240, 208, 128, 255);
  final goldGlow = img.ColorRgba8(201, 168, 76, 60);

  img.fill(image, color: bg);

  void px(int x, int y, img.Color color) {
    if (x >= 0 && x < size && y >= 0 && y < size) {
      image.setPixel(x, y, color);
    }
  }

  // ── Soft background glow (faint radial) ──────────────────────────────────
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      final dx = (x - cx).toDouble();
      final dy = (y - size * 0.42).toDouble();
      final dist = (dx * dx + dy * dy).abs();
      if (dist < 140000) {
        final strength = (1.0 - dist / 140000).clamp(0.0, 1.0);
        final alpha = (strength * 30).round();
        if (alpha > 0) {
          px(x, y, img.ColorRgba8(201, 168, 76, alpha));
        }
      }
    }
  }

  // ── Martini glass ────────────────────────────────────────────────────────

  // Bowl — inverted triangle, scan-line fill
  const bowlTopY = 220;
  const bowlBottomY = 585;
  const bowlHwTop = 255; // half-width at rim

  for (int y = bowlTopY; y <= bowlBottomY; y++) {
    final t = (y - bowlTopY) / (bowlBottomY - bowlTopY);
    final hw = (bowlHwTop * (1.0 - t)).round();
    final isRim = y <= bowlTopY + 18;
    final color = isRim ? goldLight : gold;
    for (int x = cx - hw; x <= cx + hw; x++) {
      px(x, y, color);
    }
  }

  // Subtle inner highlight on left face of bowl
  for (int y = bowlTopY + 20; y < bowlBottomY - 40; y++) {
    final t = (y - bowlTopY) / (bowlBottomY - bowlTopY);
    final hw = (bowlHwTop * (1.0 - t)).round();
    // Left inner stripe, 12px wide
    for (int x = cx - hw + 2; x <= cx - hw + 14; x++) {
      px(x, y, goldLight);
    }
  }

  // Stem
  for (int y = bowlBottomY; y <= 738; y++) {
    for (int x = cx - 12; x <= cx + 12; x++) {
      px(x, y, gold);
    }
  }

  // Base — tapered trapezoid (narrower on top)
  const baseTopY = 738;
  const baseBottomY = 780;
  const baseHwTop = 60;
  const baseHwBottom = 155;

  for (int y = baseTopY; y <= baseBottomY; y++) {
    final t = (y - baseTopY) / (baseBottomY - baseTopY);
    final hw = (baseHwTop + (baseHwBottom - baseHwTop) * t).round();
    for (int x = cx - hw; x <= cx + hw; x++) {
      px(x, y, gold);
    }
  }

  // ── Subtle olive garnish ─────────────────────────────────────────────────
  // Small circle near rim top
  const oliveX = cx + 120;
  const oliveY = bowlTopY + 30;
  const oliveR = 22;
  final oliveColor = img.ColorRgba8(80, 140, 60, 255);
  final oliveStem = img.ColorRgba8(120, 90, 50, 255);

  for (int y = oliveY - oliveR; y <= oliveY + oliveR; y++) {
    for (int x = oliveX - oliveR; x <= oliveX + oliveR; x++) {
      final dx = x - oliveX;
      final dy = y - oliveY;
      if (dx * dx + dy * dy <= oliveR * oliveR) {
        px(x, y, oliveColor);
      }
    }
  }
  // Olive stem (toothpick line)
  for (int i = 0; i < 60; i++) {
    px(oliveX - i, oliveY - i ~/ 2, oliveStem);
  }

  // ── Save ─────────────────────────────────────────────────────────────────
  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(image));
  print('✅  Icon saved → assets/icon/app_icon.png (${size}x$size)');
}
