// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../providers/breach_room_provider.dart';

/// Displays a sleek floating cyber-ops toast notification.
void showBreachToast(
  BuildContext context,
  String message, {
  Color accentColor = BreachTheme.cyan,
  IconData icon = Icons.check_circle_outline_rounded,
}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        backgroundColor: BreachTheme.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: accentColor.withValues(alpha: 0.6)),
        ),
        content: Row(
          children: [
            Icon(icon, color: accentColor, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: BreachTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

/// Near-black SOC atmosphere backdrop with subtle structural grid lines.
class TacticalBackdrop extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final bool showGrid;

  const TacticalBackdrop({
    super.key,
    required this.child,
    this.accentColor = BreachTheme.cyan,
    this.showGrid = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _TacticalBackdropPainter(
                accentColor: accentColor,
                showGrid: showGrid,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _TacticalBackdropPainter extends CustomPainter {
  final Color accentColor;
  final bool showGrid;

  const _TacticalBackdropPainter({
    required this.accentColor,
    required this.showGrid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          BreachTheme.background,
          BreachTheme.secondaryBackground,
          BreachTheme.background,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final radialPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.25, -0.8),
        radius: 0.9,
        colors: [
          accentColor.withValues(alpha: 0.06),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, radialPaint);

    if (showGrid) {
      final gridPaint = Paint()
        ..color = BreachTheme.border.withValues(alpha: 0.16)
        ..strokeWidth = 0.75;

      const step = 48.0;
      for (double x = 0; x <= size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
      for (double y = 0; y <= size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TacticalBackdropPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor ||
        oldDelegate.showGrid != showGrid;
  }
}

/// Restrained enterprise panel with subtle 1px border and optional hover focus.
class CyberPanel extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final Color backgroundColor;
  final Color? glowColor;
  final bool enableHover;
  final VoidCallback? onTap;

  const CyberPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor = BreachTheme.border,
    this.backgroundColor = BreachTheme.surface,
    this.glowColor,
    this.enableHover = false,
    this.onTap,
  });

  @override
  State<CyberPanel> createState() => _CyberPanelState();
}

class _CyberPanelState extends State<CyberPanel> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.enableHover || widget.onTap != null;
    final activeBorder = (_hovered && isInteractive)
        ? (widget.glowColor ?? BreachTheme.cyan).withValues(alpha: 0.65)
        : widget.borderColor;
    final duration = BreachMotion.duration(
      context,
      const Duration(milliseconds: 160),
    );

    Widget content = AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: (_hovered && isInteractive)
            ? Color.lerp(
                widget.backgroundColor,
                BreachTheme.elevatedSurface,
                0.55,
              )
            : widget.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: activeBorder, width: 1),
        boxShadow: [
          const BoxShadow(
            color: Color(0x45000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
          if (widget.glowColor != null || (_hovered && isInteractive))
            BoxShadow(
              color: (widget.glowColor ?? BreachTheme.cyan).withValues(
                alpha: _hovered ? 0.14 : 0.06,
              ),
              blurRadius: _hovered ? 20 : 12,
            ),
        ],
      ),
      child: widget.child,
    );

    if (widget.onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: content,
        ),
      );
    }

    if (!isInteractive) return content;

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: content,
    );
  }
}

/// Tactile press wrapper for primary CTA and mitigation buttons.
class TacticalPressWrapper extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const TacticalPressWrapper({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<TacticalPressWrapper> createState() => _TacticalPressWrapperState();
}

class _TacticalPressWrapperState extends State<TacticalPressWrapper> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale =
        (!widget.enabled || !_pressed || BreachMotion.reduced(context))
        ? 1.0
        : 0.982;
    return Listener(
      onPointerDown: widget.enabled
          ? (_) => setState(() => _pressed = true)
          : null,
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: scale,
        duration: BreachMotion.duration(
          context,
          const Duration(milliseconds: 90),
        ),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Role pill displaying the SOC specialty icon, name, and accent color.
class SocRoleBadge extends StatelessWidget {
  final String role;
  final bool compact;

  const SocRoleBadge({
    super.key,
    required this.role,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final meta = SocRoleMeta.of(role);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: meta.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: meta.color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: compact ? 13 : 15, color: meta.color),
          const SizedBox(width: 6),
          Text(
            compact ? meta.shortLabel : meta.title.toUpperCase(),
            style: BreachTheme.mono(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: meta.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Live stream connection pill reflecting real `watchRoom` WebSocket status.
class StreamSyncChip extends StatefulWidget {
  final StreamConnectionState streamState;

  const StreamSyncChip({super.key, required this.streamState});

  @override
  State<StreamSyncChip> createState() => _StreamSyncChipState();
}

class _StreamSyncChipState extends State<StreamSyncChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blinkController;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (widget.streamState) {
      StreamConnectionState.connected => ('STREAM LIVE', BreachTheme.emerald),
      StreamConnectionState.connecting => ('SYNCING', BreachTheme.cyan),
      StreamConnectionState.reconnecting => ('RECONNECTING', BreachTheme.amber),
      StreamConnectionState.ended => ('ENDED', BreachTheme.textMuted),
      StreamConnectionState.disconnected => ('OFFLINE', BreachTheme.crimson),
    };

    final shouldPulse =
        widget.streamState == StreamConnectionState.connected &&
        !BreachMotion.reduced(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _blinkController,
            builder: (_, _) {
              final alpha = shouldPulse
                  ? 0.45 + (_blinkController.value * 0.55)
                  : 1.0;
              return Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: alpha),
                  shape: BoxShape.circle,
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: BreachTheme.mono(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Smooth animated integer counter for Containment Score and metrics.
class AnimatedIntCounter extends StatelessWidget {
  final int value;
  final String suffix;
  final TextStyle style;

  const AnimatedIntCounter({
    super.key,
    required this.value,
    this.suffix = '',
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: BreachMotion.duration(
        context,
        const Duration(milliseconds: 350),
      ),
      curve: Curves.easeOutCubic,
      builder: (_, animated, _) {
        return Text('${animated.round()}$suffix', style: style);
      },
    );
  }
}

/// Animated System Integrity bar (0–100%) with threshold colors.
class SystemHealthGauge extends StatelessWidget {
  final int health;
  final bool compact;

  const SystemHealthGauge({
    super.key,
    required this.health,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = health.clamp(0, 100);
    final color = BreachTheme.healthColor(clamped);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped.toDouble()),
      duration: BreachMotion.duration(
        context,
        const Duration(milliseconds: 320),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        final pct = (animatedValue / 100.0).clamp(0.0, 1.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'INFRASTRUCTURE HEALTH',
                  style: BreachTheme.mono(
                    fontSize: compact ? 10.5 : 11,
                    color: BreachTheme.textSecondary,
                  ),
                ),
                Text(
                  '${animatedValue.round()}%',
                  style: BreachTheme.mono(
                    fontSize: compact ? 13 : 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: compact ? 8 : 10,
                decoration: BoxDecoration(
                  color: BreachTheme.secondaryBackground,
                  border: Border.all(color: BreachTheme.border),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: pct,
                    child: AnimatedContainer(
                      duration: BreachMotion.duration(
                        context,
                        const Duration(milliseconds: 220),
                      ),
                      decoration: BoxDecoration(color: color),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Visual 3-wave progression stepper showing completed, active, and upcoming waves.
class WaveProgressionBar extends StatelessWidget {
  final int currentWave;
  final bool ended;
  final bool contained;
  final bool vertical;

  const WaveProgressionBar({
    super.key,
    required this.currentWave,
    this.ended = false,
    this.contained = false,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    const waves = [
      (1, 'WAVE 01', 'Volumetric DDoS', 'W1', 'DDoS'),
      (2, 'WAVE 02', 'SQL Injection', 'W2', 'SQLi'),
      (3, 'WAVE 03', 'Credential Stuffing', 'W3', 'Creds'),
    ];

    if (vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < waves.length; i++) ...[
            _WaveStepChip(
              waveNum: waves[i].$1,
              title: waves[i].$2,
              subtitle: waves[i].$3,
              currentWave: currentWave,
              ended: ended,
              contained: contained,
            ),
            if (i < waves.length - 1) const SizedBox(height: 8),
          ],
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        return Row(
          children: [
            for (var i = 0; i < waves.length; i++) ...[
              Expanded(
                child: _WaveStepChip(
                  waveNum: waves[i].$1,
                  title: compact ? waves[i].$4 : waves[i].$2,
                  subtitle: compact ? waves[i].$5 : waves[i].$3,
                  currentWave: currentWave,
                  ended: ended,
                  contained: contained,
                  compact: compact,
                ),
              ),
              if (i < waves.length - 1) SizedBox(width: compact ? 6 : 8),
            ],
          ],
        );
      },
    );
  }
}

class _WaveStepChip extends StatelessWidget {
  final int waveNum;
  final String title;
  final String subtitle;
  final int currentWave;
  final bool ended;
  final bool contained;
  final bool compact;

  const _WaveStepChip({
    required this.waveNum,
    required this.title,
    required this.subtitle,
    required this.currentWave,
    required this.ended,
    required this.contained,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isCleared = (ended && contained) || (currentWave > waveNum);
    final isCurrent = !ended && currentWave == waveNum;
    final isFailed = ended && !contained && currentWave == waveNum;

    final color = isCleared
        ? BreachTheme.emerald
        : (isCurrent || isFailed ? BreachTheme.crimson : BreachTheme.textMuted);

    return AnimatedContainer(
      duration: BreachMotion.duration(
        context,
        const Duration(milliseconds: 220),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: isCurrent
            ? BreachTheme.crimson.withValues(alpha: 0.12)
            : (isCleared
                  ? BreachTheme.emerald.withValues(alpha: 0.08)
                  : BreachTheme.secondaryBackground),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (isCurrent || isCleared || isFailed)
              ? color.withValues(alpha: 0.55)
              : BreachTheme.border,
          width: isCurrent ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isCleared
                ? Icons.check_circle_rounded
                : (isCurrent
                      ? Icons.crisis_alert_rounded
                      : (isFailed
                            ? Icons.gpp_bad_rounded
                            : Icons.radio_button_unchecked_rounded)),
            size: compact ? 14 : 16,
            color: color,
          ),
          SizedBox(width: compact ? 6 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: BreachTheme.mono(
                    fontSize: compact ? 10 : 10.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w600,
                    color: BreachTheme.textPrimary,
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

/// Dismissible animated banner for validation, lock errors, or status updates.
class TacticalMessageBanner extends StatelessWidget {
  final String? errorMessage;
  final String? infoMessage;
  final VoidCallback onDismiss;

  const TacticalMessageBanner({
    super.key,
    this.errorMessage,
    this.infoMessage,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final isError = errorMessage != null;
    final text = errorMessage ?? infoMessage;

    return AnimatedSwitcher(
      duration: BreachMotion.duration(
        context,
        const Duration(milliseconds: 220),
      ),
      child: text == null
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey('$isError:$text'),
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: (isError ? BreachTheme.crimson : BreachTheme.emerald)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (isError ? BreachTheme.crimson : BreachTheme.emerald)
                      .withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isError
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline_rounded,
                    color: isError ? BreachTheme.crimson : BreachTheme.emerald,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        color: BreachTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close, size: 18),
                    color: BreachTheme.textSecondary,
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Dismiss message',
                  ),
                ],
              ),
            ),
    );
  }
}
