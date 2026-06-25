import 'package:flutter/material.dart';
import '../theme/auto_wallet_theme.dart';

class AutoWalletBackground extends StatelessWidget {
  final Widget child;

  const AutoWalletBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF4F8FB), Color(0xFFE7FAF5), Color(0xFFFFF6E6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: CustomPaint(painter: _BackgroundLinesPainter(), child: child),
    );
  }
}

class _BackgroundLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AutoWalletTheme.ink.withValues(alpha: 0.035)
      ..strokeWidth = 1.2;

    for (double x = -size.height; x < size.width; x += 52) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
    }

    final accentPaint = Paint()
      ..color = AutoWalletTheme.teal.withValues(alpha: 0.08)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.08, size.height * 0.16),
      Offset(size.width * 0.36, size.height * 0.07),
      accentPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.88),
      Offset(size.width * 0.94, size.height * 0.76),
      accentPaint..color = AutoWalletTheme.amber.withValues(alpha: 0.1),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AutoWalletLogo extends StatelessWidget {
  final double size;
  final bool showShadow;

  const AutoWalletLogo({super.key, this.size = 76, this.showShadow = true});

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(size * 0.2);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow
            ? AutoWalletTheme.softShadow(AutoWalletTheme.ink)
            : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Image.asset(
          'assets/icon/app_icon.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _LogoFallback(size: size),
        ),
      ),
    );
  }
}

class _LogoFallback extends StatelessWidget {
  final double size;

  const _LogoFallback({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AutoWalletTheme.primaryGradient,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.white,
            size: size * 0.54,
          ),
          Positioned(
            right: size * 0.14,
            bottom: size * 0.16,
            child: Container(
              padding: EdgeInsets.all(size * 0.055),
              decoration: const BoxDecoration(
                color: AutoWalletTheme.amber,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.sync_alt_rounded,
                color: AutoWalletTheme.ink,
                size: size * 0.22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AutoWalletAppBarTitle extends StatelessWidget {
  final String? subtitle;

  const AutoWalletAppBarTitle({super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AutoWalletLogo(size: 34, showShadow: false),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(AutoWalletTheme.appTitle),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AutoWalletPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final Border? border;

  const AutoWalletPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.gradient,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null
            ? color ?? (isDark ? const Color(0xFF10243D) : Colors.white)
            : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(8),
        border:
            border ??
            Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AutoWalletTheme.border,
            ),
        boxShadow: isDark
            ? null
            : AutoWalletTheme.softShadow(AutoWalletTheme.ink),
      ),
      child: child,
    );
  }
}

class AnimatedEntrance extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;

  const AnimatedEntrance({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 18,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: Future<void>.delayed(Duration(milliseconds: delayMs)),
      builder: (context, snapshot) {
        final started = snapshot.connectionState == ConnectionState.done;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: started ? 1 : 0),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * offsetY),
                child: child,
              ),
            );
          },
          child: child,
        );
      },
    );
  }
}

class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapCancel: () => _setPressed(false),
          onTapUp: (_) => _setPressed(false),
          borderRadius: widget.borderRadius,
          child: widget.child,
        ),
      ),
    );
  }
}

class AutoWalletSectionLabel extends StatelessWidget {
  final String text;
  final IconData? icon;

  const AutoWalletSectionLabel(this.text, {super.key, this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: AutoWalletTheme.teal),
          const SizedBox(width: 8),
        ],
        Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AutoWalletTheme.muted,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}

class MetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const MetricChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color = AutoWalletTheme.teal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AutoWalletEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const AutoWalletEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: AnimatedEntrance(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  gradient: AutoWalletTheme.actionGradient,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: AutoWalletTheme.softShadow(AutoWalletTheme.teal),
                ),
                child: Icon(icon, size: 42, color: AutoWalletTheme.ink),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (action != null) ...[const SizedBox(height: 22), action!],
            ],
          ),
        ),
      ),
    );
  }
}
