import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'deck.dart';
import 'localization.dart';

const ink = Color(0xff170f19);
const panel = Color(0xff231628);
const violet = Color(0xffda74f6);
const pale = Color(0xfff8eafa);
const muted = Color(0xffc6a9c9);
const hairline = Color(0xff59365f);

TextStyle serif(
  double size, {
  bool italic = false,
  Color color = pale,
  double? spacing,
  double height = 1.15,
  double weight = 500,
  bool glow = false,
}) => TextStyle(
  fontFamily: 'Cormorant',
  fontSize: size,
  fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  fontVariations: [FontVariation('wght', weight)],
  color: color,
  letterSpacing: spacing,
  height: height,
  shadows: glow
      ? const [Shadow(color: Color(0xffc858e5), blurRadius: 15)]
      : null,
);

TextStyle smallCaps({Color color = muted}) => TextStyle(
  fontFamily: 'Cormorant',
  fontVariations: const [FontVariation('wght', 650)],
  fontSize: 13,
  color: color,
  height: 1.25,
  letterSpacing: 2.3,
);

class ArcaneScaffold extends StatelessWidget {
  const ArcaneScaffold({
    super.key,
    required this.child,
    this.back = false,
    this.heading,
  });

  final Widget child;
  final bool back;
  final String? heading;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff110a14),
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xff25132b), Color(0xff100912)],
          radius: 1.02,
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: ink,
              border: Border.symmetric(
                vertical: BorderSide(color: Color(0xff2c1a30)),
              ),
            ),
            child: ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const IgnorePointer(
                    child: CustomPaint(painter: _PageDecoration()),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        if (back || heading != null)
                          SizedBox(
                            height: 76,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (heading != null)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 65,
                                      ),
                                      child: Text(
                                        heading!,
                                        textAlign: TextAlign.center,
                                        style: serif(26, italic: true),
                                      ),
                                    ),
                                  ),
                                if (back)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 13),
                                      child: DiamondIcon(
                                        icon: Icons.arrow_back_rounded,
                                        label: tr('Back'),
                                        onPressed: () =>
                                            Navigator.maybePop(context),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class DiamondIcon extends StatelessWidget {
  const DiamondIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: 49,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox.square(
                    dimension: 38,
                    child: CustomPaint(painter: _DiamondStroke()),
                  ),
                  Icon(
                    icon,
                    size: 18,
                    color: onPressed == null ? hairline : pale,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class ArcaneButton extends StatelessWidget {
  const ArcaneButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      gradient: const LinearGradient(
        colors: [Color(0xff60246e), Color(0xff8c399d), Color(0xff672773)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: violet.withValues(alpha: .23),
          blurRadius: 28,
          spreadRadius: 1,
        ),
      ],
    ),
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: pale,
        side: const BorderSide(color: Color(0xffb760c5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        minimumSize: const Size(164, 54),
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 11),
        textStyle: serif(22, weight: 630),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 9)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    ),
  );
}

class ArcaneDivider extends StatelessWidget {
  const ArcaneDivider({super.key, this.width = 182});

  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      height: 22,
      child: const CustomPaint(painter: _DividerPainter()),
    ),
  );
}

class ArcaneSigil extends StatelessWidget {
  const ArcaneSigil({super.key, required this.size, this.opacity = .7});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _SigilPainter(opacity)),
    ),
  );
}

class DiamondTile extends StatelessWidget {
  const DiamondTile({
    super.key,
    required this.size,
    required this.title,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.number,
    this.large = false,
  });

  final double size;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final int? number;
  final bool large;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: CustomPaint(painter: _TilePainter(large: large)),
        ),
        ClipPath(
          clipper: const _DiamondClipper(),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              hoverColor: violet.withValues(alpha: .14),
              focusColor: violet.withValues(alpha: .19),
              splashColor: violet.withValues(alpha: .24),
              mouseCursor: SystemMouseCursors.click,
              child: Align(
                alignment: const Alignment(0, -.04),
                child: SizedBox(
                  width: size * .72,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: violet, size: large ? 23 : 17),
                        SizedBox(height: large ? 9 : 3),
                      ],
                      if (number != null)
                        Text(
                          '$number',
                          style: serif(
                            39,
                            color: violet,
                            glow: true,
                            height: 1,
                          ),
                        ),
                      Text(
                        title,
                        style: serif(
                          large ? size * .128 : size * .132,
                          weight: 625,
                          height: 1,
                          glow: true,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          subtitle!,
                          style: serif(
                            size * .083,
                            italic: true,
                            color: pale,
                            weight: 560,
                          ),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class CardArtwork extends StatelessWidget {
  const CardArtwork({
    super.key,
    required this.card,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final TarotCard card;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
    card.image,
    fit: fit,
    alignment: alignment,
    semanticLabel: russian
        ? 'Иллюстрация карты ${cardName(card)}'
        : '${card.name} illustration',
    errorBuilder: (context, error, trace) => const ColoredBox(
      color: panel,
      child: Center(child: Icon(Icons.image_not_supported)),
    ),
  );
}

class CardBack extends StatelessWidget {
  const CardBack({super.key, this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: active ? violet : hairline, width: 1.2),
      gradient: const RadialGradient(
        radius: .95,
        center: Alignment(0, .65),
        colors: [Color(0xff4a1f53), Color(0xff1f1424), Color(0xff34203d)],
      ),
      boxShadow: [
        BoxShadow(
          color: violet.withValues(alpha: active ? .23 : .09),
          blurRadius: 27,
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(7),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xff71437b)),
          borderRadius: BorderRadius.circular(9),
        ),
        child: const Center(child: ArcaneSigil(size: 129, opacity: .72)),
      ),
    ),
  );
}

Path _diamond(Offset center, double radius) => Path()
  ..moveTo(center.dx, center.dy - radius)
  ..lineTo(center.dx + radius, center.dy)
  ..lineTo(center.dx, center.dy + radius)
  ..lineTo(center.dx - radius, center.dy)
  ..close();

class _DiamondClipper extends CustomClipper<Path> {
  const _DiamondClipper();

  @override
  Path getClip(Size size) =>
      _diamond(size.center(Offset.zero), size.width * .475);

  @override
  bool shouldReclip(_DiamondClipper oldClipper) => false;
}

class _DiamondStroke extends CustomPainter {
  const _DiamondStroke();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _diamond(size.center(Offset.zero), size.width * .45);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xff25142b)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xffaa73b2)
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_DiamondStroke oldDelegate) => false;
}

class _TilePainter extends CustomPainter {
  const _TilePainter({required this.large});

  final bool large;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final line = Paint()..style = PaintingStyle.stroke;
    for (final angle in [0.0, math.pi / 10, -math.pi / 10]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: r * 1.21, height: r * 1.21),
        line..color = violet.withValues(alpha: angle == 0 ? .51 : .18),
      );
      canvas.restore();
    }
    final outside = _diamond(center, r * .955);
    canvas.drawPath(
      outside,
      Paint()
        ..color = violet.withValues(alpha: large ? .52 : .34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawPath(
      outside,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xff281b2d), Color(0xff190f1d), Color(0xff7b348b)],
          stops: [0, .58, 1],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(outside, line..color = const Color(0xffba72c5));
    canvas.drawPath(
      _diamond(center, r * .885),
      line..color = violet.withValues(alpha: .41),
    );
    canvas.drawPath(
      _diamond(Offset(center.dx, center.dy + r * .73), large ? 4 : 3),
      Paint()..color = const Color(0xfffcd0fe),
    );
  }

  @override
  bool shouldRepaint(_TilePainter oldDelegate) => large != oldDelegate.large;
}

class _DividerPainter extends CustomPainter {
  const _DividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = const Color(0xffd79bdd)
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(3, center.dy),
      Offset(center.dx - 32, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + 32, center.dy),
      Offset(size.width - 3, center.dy),
      paint,
    );
    for (final x in [-21.0, 0.0, 21.0]) {
      canvas.drawPath(
        _diamond(Offset(center.dx + x, center.dy), x == 0 ? 8 : 5),
        paint,
      );
    }
    canvas.drawCircle(Offset(2.5, center.dy), 2, paint);
    canvas.drawCircle(Offset(size.width - 2.5, center.dy), 2, paint);
  }

  @override
  bool shouldRepaint(_DividerPainter oldDelegate) => false;
}

void _geometry(Canvas canvas, Offset center, double r, Paint paint) {
  for (final fraction in [.62, .77, .91, 1.0]) {
    canvas.drawCircle(center, r * fraction, paint);
  }
  for (var i = 0; i < 4; i++) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(i * math.pi / 8);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: r * 1.35, height: r * 1.35),
      paint,
    );
    canvas.restore();
  }
  for (var i = 0; i < 8; i++) {
    final angle = i * math.pi / 4;
    final vertex = Offset(math.cos(angle), math.sin(angle));
    canvas.drawCircle(center + vertex * r * .84, r * .027, paint);
  }
}

class _SigilPainter extends CustomPainter {
  const _SigilPainter(this.opacity);

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width * .46;
    _geometry(
      canvas,
      center,
      r,
      Paint()
        ..color = violet.withValues(alpha: opacity * .62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .75,
    );
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final angle = math.pi * i / 4;
      final length = r * (i.isEven ? .49 : .115);
      final point = center + Offset(math.cos(angle), math.sin(angle)) * length;
      i == 0
          ? star.moveTo(point.dx, point.dy)
          : star.lineTo(point.dx, point.dy);
    }
    star.close();
    canvas.drawPath(star, Paint()..color = pale.withValues(alpha: opacity));
    canvas.drawPath(
      star,
      Paint()
        ..color = violet.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  @override
  bool shouldRepaint(_SigilPainter oldDelegate) =>
      opacity != oldDelegate.opacity;
}

class _PageDecoration extends CustomPainter {
  const _PageDecoration();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * .55;
    final top = Offset(size.width / 2, -r * .72);
    final bottom = Offset(size.width / 2, size.height + r * .48);
    _geometry(
      canvas,
      top,
      r,
      Paint()
        ..color = violet.withValues(alpha: .24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .75,
    );
    _geometry(
      canvas,
      bottom,
      r,
      Paint()
        ..color = violet.withValues(alpha: .27)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .75,
    );
    final rand = math.Random(83);
    for (var i = 0; i < 70; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final brightness = rand.nextDouble();
      canvas.drawCircle(
        Offset(x, y),
        .25 + .55 * brightness,
        Paint()..color = violet.withValues(alpha: .045 + .14 * brightness),
      );
    }
  }

  @override
  bool shouldRepaint(_PageDecoration oldDelegate) => false;
}
