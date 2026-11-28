import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../wallet/domain/wallet_models.dart';
import '../domain/constellation_models.dart';

/// 双环星图绘制：恒星（通行证）、行星（应用卡）、发光贝塞尔连线。
class ConstellationPainter extends CustomPainter {
  ConstellationPainter({
    required this.layout,
    required this.graph,
    required this.selectedPassportId,
    required this.orphanAccountIds,
    required this.orphanOnly,
    required this.blastRadius,
    required this.pulse,
  }) : super(repaint: pulse);

  final ConstellationLayout layout;
  final ConstellationGraph graph;
  final String? selectedPassportId;
  final Set<String> orphanAccountIds;
  final bool orphanOnly;
  final BlastRadius? blastRadius;
  final Animation<double>? pulse;

  @override
  void paint(Canvas canvas, Size size) {
    _paintRings(canvas);
    _paintStarfield(canvas, size);
    _paintEdges(canvas);
    _paintNodes(canvas);
  }

  void _paintRings(Canvas canvas) {
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AtlasPalette.rimIce.withValues(alpha: 0.55);
    canvas.drawCircle(layout.center, layout.innerRadius, ring);
    canvas.drawCircle(
      layout.center,
      layout.outerRadius,
      ring..color = AtlasPalette.rimIce.withValues(alpha: 0.35),
    );

    final Paint centerGlow = Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              AtlasPalette.accent.withValues(alpha: 0.10),
              AtlasPalette.accent.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: layout.center,
              radius: layout.innerRadius * 0.8,
            ),
          );
    canvas.drawCircle(layout.center, layout.innerRadius * 0.8, centerGlow);
  }

  void _paintStarfield(Canvas canvas, Size size) {
    final math.Random random = math.Random(20261129);
    final Paint star = Paint();
    for (var i = 0; i < 46; i++) {
      final Offset point = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final double radius = 0.6 + random.nextDouble() * 1.2;
      star.color = AtlasPalette.accent.withValues(
        alpha: 0.06 + random.nextDouble() * 0.10,
      );
      canvas.drawCircle(point, radius, star);
    }
  }

  void _paintEdges(Canvas canvas) {
    for (final AccountPassportLinkRow link in graph.links) {
      final Offset? from =
          layout.groupPositions[graph.groupIdOfLink(link) ?? ''];
      final Offset? to = layout.passportPositions[link.passportId];
      if (from == null || to == null) continue;

      final RelationType relation = RelationType.fromDb(link.relationType);
      final bool unlinked = link.isUnlinked == 1;
      Color color = switch (relation) {
        RelationType.primaryLogin => AtlasPalette.accent,
        RelationType.recoveryBinding => AtlasPalette.slate,
        RelationType.oauthGrant => AtlasPalette.violet,
      };
      if (unlinked) color = AtlasPalette.mint;

      double opacity = 0.5;
      if (selectedPassportId != null) {
        opacity = link.passportId == selectedPassportId ? 0.9 : 0.08;
      }
      if (orphanOnly) opacity *= 0.25;

      final Offset mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
      final Offset normal = Offset(-(to.dy - from.dy), to.dx - from.dx);
      final double length = math.max(normal.distance, 1);
      final Offset control =
          mid + normal / length * (from - to).distance * 0.18;

      final Path path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);

      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = unlinked ? 1.2 : 1.4
        ..color = color.withValues(alpha: opacity);
      if (relation == RelationType.recoveryBinding) {
        _drawDashed(canvas, path, paint);
      } else {
        canvas.drawPath(path, paint);
      }
    }
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = math.min(distance + 6, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + 5;
      }
    }
  }

  void _paintNodes(Canvas canvas) {
    // 行星
    for (final WalletGroup group in graph.groups) {
      final Offset? position = layout.groupPositions[group.group.id];
      if (position == null) continue;

      final bool hasOrphan = group.accounts.any(
        (AccountEntryRow account) => orphanAccountIds.contains(account.id),
      );
      double opacity = 1;
      if (selectedPassportId != null) {
        final bool related = group.accounts.any(
          (AccountEntryRow account) => graph
              .passportIdsOfAccount(account.id)
              .contains(selectedPassportId),
        );
        if (!related) opacity = 0.2;
      }
      if (orphanOnly && !hasOrphan) opacity = 0.12;

      final Color tint = group.tint;
      final Paint glow = Paint()
        ..color = tint.withValues(alpha: 0.30 * opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(position, 20, glow);

      final Paint core = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            Color.alphaBlend(tint.withValues(alpha: 0.9), Colors.white),
            Color.alphaBlend(tint.withValues(alpha: 0.55), Colors.white),
          ],
        ).createShader(Rect.fromCircle(center: position, radius: 13));
      canvas.drawCircle(position, 12, core);
      canvas.drawCircle(
        position,
        12,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white.withValues(alpha: 0.9 * opacity),
      );

      if (hasOrphan && orphanOnly) {
        canvas.drawCircle(
          position,
          16,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = AtlasPalette.amber.withValues(alpha: 0.75),
        );
      }

      if (selectedPassportId != null && opacity > 0.5) {
        _paintLabel(
          canvas,
          group.group.appName,
          position + const Offset(0, 26),
          color: AtlasPalette.ink.withValues(alpha: 0.85),
          fontSize: 10,
        );
      }
    }

    // 恒星
    for (final PassportRow passport in graph.passports) {
      final Offset? position = layout.passportPositions[passport.id];
      if (position == null) continue;

      final bool selected = selectedPassportId == passport.id;
      final bool related = selectedPassportId == null || selected;
      final double opacity = related ? 1 : 0.2;
      final Color color = parseAccent(passport.accentColorHex);

      final bool inBlast = blastRadius?.passportId == passport.id;
      if (inBlast && pulse != null) {
        final double t = pulse!.value;
        canvas.drawCircle(
          position,
          26 + 26 * t,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = AtlasPalette.amber.withValues(alpha: (1 - t) * 0.7),
        );
      }

      canvas.drawCircle(
        position,
        26,
        Paint()
          ..color = color.withValues(alpha: 0.30 * opacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
      canvas.drawCircle(
        position,
        selected ? 17 : 15,
        Paint()
          ..shader =
              RadialGradient(
                colors: <Color>[
                  Color.alphaBlend(color.withValues(alpha: 0.95), Colors.white),
                  color,
                ],
              ).createShader(
                Rect.fromCircle(center: position, radius: selected ? 17 : 15),
              ),
      );
      canvas.drawCircle(
        position,
        selected ? 17 : 15,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Colors.white.withValues(alpha: 0.95),
      );

      _paintLabel(
        canvas,
        passport.displayName,
        position + Offset(0, selected ? 30 : 26),
        color: AtlasPalette.ink.withValues(alpha: 0.9 * opacity),
        fontSize: 10.5,
        bold: selected,
        maxWidth: 92,
      );
    }
  }

  void _paintLabel(
    Canvas canvas,
    String text,
    Offset center, {
    required Color color,
    required double fontSize,
    bool bold = false,
    double maxWidth = 76,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
          color: color,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy - 4));
  }

  @override
  bool shouldRepaint(covariant ConstellationPainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.graph != graph ||
        oldDelegate.selectedPassportId != selectedPassportId ||
        oldDelegate.orphanOnly != orphanOnly ||
        oldDelegate.blastRadius != blastRadius ||
        oldDelegate.orphanAccountIds != orphanAccountIds;
  }
}

Color parseAccent(String hex) {
  final String cleaned = hex.replaceFirst('#', '');
  final int? value = int.tryParse(cleaned, radix: 16);
  if (value == null) return AtlasPalette.accent;
  return Color(0xFF000000 | value);
}
