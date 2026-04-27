import 'package:characters/characters.dart';
import 'package:flutter/material.dart';

import '../adaptive.dart';
import '../theme.dart';

// ─── Dark card with optional tape/staple decoration ─────────────────────────
class BlameCard extends StatelessWidget {
  const BlameCard({
    required this.child,
    this.stamp,
    this.stampColor = BlameColors.red,
    this.borderColor = BlameColors.border,
    this.showTape = false,
    super.key,
  });

  final Widget child;
  final String? stamp;
  final Color stampColor;
  final Color borderColor;
  final bool showTape;

  @override
  Widget build(BuildContext context) {
    final padding = BlameViewport.scaled(context, 16, min: 13, max: 16);
    final stampPaddingH = BlameViewport.scaled(context, 14, min: 11, max: 14);
    final stampPaddingV = BlameViewport.scaled(context, 9, min: 7, max: 9);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (showTape)
          Positioned(
            top: -10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 60,
                height: 20,
                decoration: BoxDecoration(
                  color: BlameColors.cream.withOpacity(0.08),
                  border:
                      Border.all(color: BlameColors.cream.withOpacity(0.06)),
                ),
              ),
            ),
          ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: BlameColors.surface,
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (stamp != null)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: stampPaddingH,
                    vertical: stampPaddingV,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: borderColor, width: 1.5)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '——',
                        style: TextStyle(
                          color: BlameColors.mutedDeeper,
                          fontFamily: 'Courier New',
                          fontSize: 11,
                          letterSpacing: -2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        stamp!,
                        style: TextStyle(
                          color: BlameColors.muted,
                          fontFamily: 'Courier New',
                          fontSize: 10,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(padding),
                child: child,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────
class BlameLabel extends StatelessWidget {
  const BlameLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '——',
          style: const TextStyle(
            color: BlameColors.mutedDeeper,
            fontFamily: 'Courier New',
            fontSize: 11,
            letterSpacing: -2,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: BlameColors.muted,
            fontFamily: 'Courier New',
            fontSize: 10,
            letterSpacing: 3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '——',
          style: const TextStyle(
            color: BlameColors.mutedDeeper,
            fontFamily: 'Courier New',
            fontSize: 11,
            letterSpacing: -2,
          ),
        ),
      ],
    );
  }
}

// ─── Primary button ──────────────────────────────────────────────────────────
class BlamePrimaryButton extends StatelessWidget {
  const BlamePrimaryButton({
    required this.label,
    required this.onPressed,
    this.compact = false,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buttonPadding = compact
        ? BlameViewport.scaled(context, 14, min: 11, max: 14)
        : BlameViewport.scaled(context, 18, min: 14, max: 18);
    final fontSize = compact
        ? BlameViewport.scaled(context, 14, min: 12, max: 14)
        : BlameViewport.scaled(context, 16, min: 14, max: 16);
    final enabled = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: buttonPadding),
        decoration: BoxDecoration(
          color: enabled ? BlameColors.red : BlameColors.surface2,
          border: Border(
            top: BorderSide(
                color: enabled ? BlameColors.red : BlameColors.border,
                width: 2),
            left: BorderSide(
                color: enabled ? BlameColors.red : BlameColors.border,
                width: 2),
            right: BorderSide(
                color: enabled ? BlameColors.red : BlameColors.border,
                width: 2),
            bottom: BorderSide(
                color: enabled ? BlameColors.redDark : BlameColors.border,
                width: 5),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: enabled ? BlameColors.cream : BlameColors.mutedDark,
            fontFamily: 'Courier New',
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
      ),
    );
  }
}

// ─── Secondary button ─────────────────────────────────────────────────────────
class BlameSecondaryButton extends StatelessWidget {
  const BlameSecondaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final buttonPadding = BlameViewport.scaled(context, 14, min: 11, max: 14);
    final fontSize = BlameViewport.scaled(context, 12, min: 11, max: 12);
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: buttonPadding),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: BlameColors.border, width: 1.5),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: BlameColors.mutedDark,
            fontFamily: 'Courier New',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ).copyWith(fontSize: fontSize),
        ),
      ),
    );
  }
}

// ─── Stamp badge ──────────────────────────────────────────────────────────────
class BlameStamp extends StatelessWidget {
  const BlameStamp(this.text, {this.color = BlameColors.red, super.key});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontFamily: 'Courier New',
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
    );
  }
}

// ─── Progress dots ────────────────────────────────────────────────────────────
class BlameProgressDots extends StatelessWidget {
  const BlameProgressDots({
    required this.total,
    required this.current,
    super.key,
  });
  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        Color color;
        if (i < current) {
          color = BlameColors.mutedDark;
        } else if (i == current) {
          color = BlameColors.red;
        } else {
          color = BlameColors.mutedDeeper;
        }
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

// ─── Dashed divider ──────────────────────────────────────────────────────────
class BlameDivider extends StatelessWidget {
  const BlameDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: CustomPaint(
        painter: _DashPainter(),
        size: const Size(double.infinity, 1),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BlameColors.mutedDeeper
      ..strokeWidth = 1;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
      x += 8;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Scanlines overlay ────────────────────────────────────────────────────────
class BlameBackground extends StatelessWidget {
  const BlameBackground({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: BlameColors.bg,
      child: child,
    );
  }
}

// ─── Phase faz badge row ─────────────────────────────────────────────────────
class BlamePhaseBadge extends StatelessWidget {
  const BlamePhaseBadge({
    required this.label,
    required this.stamp,
    this.stampColor = BlameColors.red,
    super.key,
  });
  final String label;
  final String stamp;
  final Color stampColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              '——',
              style: const TextStyle(
                color: BlameColors.mutedDeeper,
                fontFamily: 'Courier New',
                fontSize: 11,
                letterSpacing: -2,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: BlameColors.muted,
                fontFamily: 'Courier New',
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        BlameStamp(stamp, color: stampColor),
      ],
    );
  }
}

// ─── BLAME logo SVG ──────────────────────────────────────────────────────────
class BlameLogo extends StatelessWidget {
  const BlameLogo({this.width = 260, super.key});
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: 1536 / 768,
        child: Image.asset(
          'assets/branding/blame_wordmark_logo_v2.png',
          fit: BoxFit.contain,
          alignment: Alignment.center,
        ),
      ),
    );
  }
}

class BlameLogoLoader extends StatefulWidget {
  const BlameLogoLoader({
    required this.label,
    this.size = 72,
    super.key,
  });

  final String label;
  final double size;

  @override
  State<BlameLogoLoader> createState() => _BlameLogoLoaderState();
}

class _BlameLogoLoaderState extends State<BlameLogoLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.92, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacity = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: Image.asset(
                  'assets/branding/blame_app_icon.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '${widget.label}...',
          style: const TextStyle(
            color: BlameColors.muted,
            fontFamily: 'Courier New',
            fontSize: 11,
            letterSpacing: 3,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class TypewriterText extends StatefulWidget {
  const TypewriterText(
    this.text, {
    required this.style,
    this.showCursor = true,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.typingSpeedMs = 28,
    super.key,
  });

  final String text;
  final TextStyle style;
  final bool showCursor;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final int typingSpeedMs;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  late List<String> _characters;
  int _visibleCount = 0;
  bool _completed = false;
  bool _skipRequested = false;

  @override
  void initState() {
    super.initState();
    _characters = widget.text.characters.toList();
    _restart();
  }

  @override
  void didUpdateWidget(covariant TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.typingSpeedMs != widget.typingSpeedMs) {
      _characters = widget.text.characters.toList();
      _restart();
    }
  }

  void _restart() {
    _visibleCount = 0;
    _completed = false;
    _skipRequested = false;
    _runTyping();
  }

  Future<void> _runTyping() async {
    if (_characters.isEmpty) {
      if (!mounted) return;
      setState(() => _completed = true);
      return;
    }

    for (var i = 0; i < _characters.length; i++) {
      if (!mounted) return;
      if (_skipRequested) {
        setState(() {
          _visibleCount = _characters.length;
          _completed = true;
        });
        return;
      }

      setState(() => _visibleCount = i + 1);
      await Future<void>.delayed(_delayFor(_characters[i]));
    }

    if (!mounted) return;
    setState(() => _completed = true);
  }

  Duration _delayFor(String character) {
    final base = widget.typingSpeedMs.clamp(25, 30);

    if (character == '.' ||
        character == '!' ||
        character == '?' ||
        character == '…') {
      return Duration(milliseconds: base + 130);
    }

    if (character == ',' ||
        character == ';' ||
        character == ':' ||
        character == '-') {
      return Duration(milliseconds: base + 60);
    }

    if (character == '\n') {
      return Duration(milliseconds: base + 90);
    }

    return Duration(milliseconds: base);
  }

  void _skipToEnd() {
    if (_completed) return;
    setState(() {
      _skipRequested = true;
      _visibleCount = _characters.length;
      _completed = true;
    });
  }

  @override
  void dispose() {
    _skipRequested = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _characters.take(_visibleCount).join();
    final cursor = widget.showCursor && !_completed ? '|' : '';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skipToEnd,
      child: Text(
        '$visible$cursor',
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
        style: widget.style,
      ),
    );
  }
}
