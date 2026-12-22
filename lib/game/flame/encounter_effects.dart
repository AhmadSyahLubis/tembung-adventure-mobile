import 'dart:math' as math;
import 'dart:ui';

import '../engine/abilities.dart';
import '../engine/animation_helpers.dart';
import '../engine/types.dart';

Color encounterEffectColor(FighterElement element) => switch (element) {
  FighterElement.earth => const Color(0xFFF2AE69),
  FighterElement.wind => const Color(0xFFC9DA87),
  FighterElement.lightning => const Color(0xFF7CDFFF),
  FighterElement.water => const Color(0xFF55E6CB),
  FighterElement.echo => const Color(0xFFFA83A0),
  FighterElement.fire => const Color(0xFFFF7F70),
};

Iterable<Rect> _footprints(List<BossZone> zones, double height) sync* {
  for (final zone in zones) {
    final left = math.max(0.0, zone.start);
    final right = math.min(ARENA_WIDTH, zone.end);
    if (right > left) {
      yield Rect.fromLTRB(left, ARENA_FLOOR - height, right, ARENA_FLOOR + 9);
    }
  }
}

void drawEncounterWarning(
  Canvas canvas,
  BossCast cast,
  BossSkillShape shape,
  Color color,
  double progress,
) {
  for (final rect in _footprints(cast.zones, 18)) {
    final fill = Paint()..color = color.withValues(alpha: 0.22);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color.withValues(alpha: 0.96);
    canvas.drawRect(rect, fill);
    canvas.drawRect(rect, stroke);
    canvas.save();
    canvas.clipRect(rect);
    final guide = Paint()
      ..strokeWidth = 1.4
      ..color = color.withValues(alpha: 0.58);
    for (double x = rect.left + 7; x < rect.right + 12; x += 14) {
      canvas.drawLine(Offset(x - 9, rect.bottom), Offset(x, rect.top), guide);
    }
    final width = rect.width * progress;
    canvas.drawRect(
      Rect.fromCenter(
        center: rect.bottomCenter - const Offset(0, 2),
        width: width,
        height: 4,
      ),
      Paint()..color = color.withValues(alpha: 0.96),
    );
    canvas.restore();
    if (shape == BossSkillShape.ring || shape == BossSkillShape.pair) {
      canvas.drawLine(rect.topLeft, rect.topLeft - const Offset(0, 10), stroke);
      canvas.drawLine(
        rect.topRight,
        rect.topRight - const Offset(0, 10),
        stroke,
      );
    }
  }
}

void drawEncounterRelease(
  Canvas canvas, {
  required List<BossZone> zones,
  required FighterElement element,
  required BossSkillShape shape,
  required Color color,
  required double progress,
  required bool miniBoss,
  required int facing,
}) {
  final opacity = math.pow(1 - progress, 1.3).toDouble();
  final growth = 1 - math.pow(1 - progress, 3).toDouble();
  final fullHeight = shape == BossSkillShape.ground
      ? 27.0
      : miniBoss
      ? 39.0
      : 78.0;
  final height = fullHeight * (0.28 + 0.72 * growth);
  final bright = Color.lerp(color, const Color(0xFFFFF4D1), 0.55)!;
  for (final rect in _footprints(zones, 12)) {
    final stroke = Paint()
      ..color = bright.withValues(alpha: opacity)
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final fill = Paint()..color = color.withValues(alpha: opacity * 0.42);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(rect.left, rect.top - 135, rect.right, rect.bottom),
    );
    canvas.drawRect(rect, fill);
    canvas.drawLine(rect.topLeft, rect.topRight, stroke);
    final y = rect.top + 8;
    switch (element) {
      case FighterElement.earth:
        _slabs(canvas, rect, y, height, stroke, fill);
      case FighterElement.wind:
        _wind(canvas, rect, y, height, progress, facing, stroke, fill);
      case FighterElement.lightning:
        _discharge(canvas, rect, y, height, progress, stroke, fill);
      case FighterElement.water:
        _tide(canvas, rect, y, height, growth, facing, stroke, fill);
      case FighterElement.echo:
        _chains(canvas, rect, y, height, growth, stroke);
      case FighterElement.fire:
        _arcs(canvas, rect, y, height, growth, stroke);
    }
    canvas.restore();
  }
}

void _arcs(
  Canvas canvas,
  Rect rect,
  double y,
  double height,
  double growth,
  Paint stroke,
) {
  for (int i = 0; i < 3; i++) {
    final width = rect.width * (0.42 + 0.22 * i);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(rect.center.dx, y),
        width: width,
        height: height * (0.8 + growth * i),
      ),
      math.pi * 1.03,
      math.pi * 0.94,
      false,
      stroke,
    );
  }
}

void _slabs(
  Canvas canvas,
  Rect rect,
  double y,
  double height,
  Paint stroke,
  Paint fill,
) {
  final width = rect.width / 5;
  for (int i = 0; i < 5; i++) {
    final x = rect.left + (i + 0.5) * width;
    final top = y - height * (i.isEven ? 0.84 : 0.53);
    final slab = Path()
      ..moveTo(x - width * 0.43, y)
      ..lineTo(x - width * 0.28, top + 8)
      ..lineTo(x + width * 0.15, top)
      ..lineTo(x + width * 0.42, top + 15)
      ..lineTo(x + width * 0.36, y)
      ..close();
    canvas.drawPath(slab, fill);
    canvas.drawPath(slab, stroke);
    final crack = Path()
      ..moveTo(x - width * 0.18, y - 2)
      ..lineTo(x + width * 0.04, top + (y - top) * 0.62)
      ..lineTo(x - width * 0.05, top + (y - top) * 0.36);
    canvas.drawPath(crack, stroke);
  }
}

void _wind(
  Canvas canvas,
  Rect rect,
  double y,
  double height,
  double t,
  int facing,
  Paint stroke,
  Paint fill,
) {
  for (int i = 0; i < 4; i++) {
    final w = rect.width * (0.48 + i * 0.15);
    final center = Offset(
      rect.center.dx + (t - 0.5) * rect.width * 0.18 * facing,
      y - height * (0.22 + i * 0.14),
    );
    canvas.drawArc(
      Rect.fromCenter(center: center, width: w, height: height * 0.46),
      t * facing * 3 + i * 0.6,
      math.pi * 1.56,
      false,
      stroke,
    );
  }
  for (int i = 0; i < 8; i++) {
    final x = rect.left + ((i * 0.21 + t * 0.45 * facing) % 1) * rect.width;
    final lift = height * (0.18 + (i % 5) * 0.15);
    final center = Offset(x, y - lift);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.36 * facing);
    canvas.drawOval(const Rect.fromLTWH(-4, -1.5, 8, 3), fill);
    canvas.restore();
  }
}

void _discharge(
  Canvas canvas,
  Rect rect,
  double y,
  double height,
  double t,
  Paint stroke,
  Paint fill,
) {
  for (int i = 1; i <= 3; i++) {
    final x = rect.left + i * rect.width / 4;
    final w = math.min(25.0, rect.width / 9);
    final step = math.sin((t * 11 + i * 2) * math.pi) * w * 0.16;
    final path = Path()
      ..moveTo(x - w, y - height - i * 7)
      ..lineTo(x + w * 0.5 + step, y - height * 0.75)
      ..lineTo(x - w * 0.48, y - height * 0.58)
      ..lineTo(x + w * 0.36 + step, y - height * 0.32)
      ..lineTo(x, y);
    canvas.drawPath(path, stroke);
    canvas.drawCircle(Offset(x, y), 5.5, fill);
    canvas.drawCircle(Offset(x, y), 4, stroke);
  }
}

void _tide(
  Canvas canvas,
  Rect rect,
  double y,
  double height,
  double growth,
  int facing,
  Paint stroke,
  Paint fill,
) {
  for (int i = 0; i < 3; i++) {
    final strip = rect.width / 3;
    final x = facing > 0 ? rect.left + i * strip : rect.right - i * strip;
    final h = height * (0.52 + i * 0.17);
    final tip = x + strip * (1.05 + growth * 0.12) * facing;
    final wave = Path()
      ..moveTo(x - strip * 0.16 * facing, y)
      ..quadraticBezierTo(
        x + strip * 0.12 * facing,
        y - h * 0.15,
        x + strip * 0.44 * facing,
        y - h * 0.67,
      )
      ..quadraticBezierTo(
        x + strip * 0.76 * facing,
        y - h * 1.3,
        tip,
        y - h * 0.72,
      )
      ..quadraticBezierTo(
        x + strip * 0.70 * facing,
        y - h * 0.76,
        x + strip * 0.80 * facing,
        y - h * 0.38,
      )
      ..lineTo(tip, y)
      ..close();
    canvas.drawPath(wave, fill);
    canvas.drawPath(wave, stroke);
  }
}

void _chains(
  Canvas canvas,
  Rect rect,
  double y,
  double height,
  double growth,
  Paint stroke,
) {
  final count = math.max(3, (rect.width / 23).ceil());
  final interval = rect.width / count;
  _arcs(canvas, rect, y, height, growth, stroke);
  for (int i = 0; i < count; i++) {
    final x = rect.left + (i + 0.5) * interval;
    final lift = math.sin((i + 0.5) * math.pi / count) * height * 0.63;
    canvas.save();
    canvas.translate(x, y - lift);
    canvas.rotate(i.isEven ? -0.34 : 0.34);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: interval * 1.42,
        height: interval * 0.5,
      ),
      stroke,
    );
    canvas.restore();
  }
}
