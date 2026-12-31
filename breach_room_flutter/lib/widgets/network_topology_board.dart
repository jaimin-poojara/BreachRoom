import 'package:breach_room_client/breach_room_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'cyber_widgets.dart';

/// Interactive War-Room Network Topology displaying the real simulation
/// infrastructure (`Gateway`, `API Mesh`, `Auth Cluster`, `Core Database`),
/// animated connection paths derived strictly from live `AttackEvent`s,
/// hover identification, and click-to-inspect selection.
class NetworkTopologyBoard extends StatefulWidget {
  final List<AttackEvent> events;
  final List<AttackEvent> allEvents;
  final int currentWave;
  final String selectedNodeKey;
  final ValueChanged<String> onSelectNode;
  final bool showInlineInspector;

  const NetworkTopologyBoard({
    super.key,
    required this.events,
    required this.allEvents,
    required this.currentWave,
    required this.selectedNodeKey,
    required this.onSelectNode,
    this.showInlineInspector = true,
  });

  @override
  State<NetworkTopologyBoard> createState() => _NetworkTopologyBoardState();
}

class _NetworkTopologyBoardState extends State<NetworkTopologyBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  String? _hoveredNodeKey;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = BreachMotion.reduced(context);

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final pulse = reduced ? 0.5 : _pulseController.value;
        final wavePulse = (pulse <= 0.5 ? pulse * 2 : (1 - pulse) * 2);

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 540;
            final nodeCards = NetworkNodeMeta.all.map((node) {
              final nodeEvents = widget.events
                  .where((e) => e.targetNode == node.key)
                  .toList();
              final active = nodeEvents
                  .where((e) => e.status == 'active')
                  .toList();
              final mitigated = nodeEvents
                  .where((e) => e.status == 'mitigated')
                  .toList();
              final failed = nodeEvents
                  .where((e) => e.status == 'failed')
                  .toList();

              final hasLockedDependency = active.any((e) {
                if (e.dependencyEventId == null) return false;
                final dep = widget.allEvents.cast<AttackEvent?>().firstWhere(
                  (x) => x?.id == e.dependencyEventId,
                  orElse: () => null,
                );
                return dep != null && dep.status != 'mitigated';
              });

              return _TopologyNodeCard(
                meta: node,
                activeEvents: active,
                mitigatedCount: mitigated.length,
                failedCount: failed.length,
                hasLockedDependency: hasLockedDependency,
                pulseValue: wavePulse,
                selected: widget.selectedNodeKey == node.key,
                hovered: _hoveredNodeKey == node.key,
                onHover: (isHovered) {
                  final next = isHovered ? node.key : null;
                  if (_hoveredNodeKey != next) {
                    setState(() => _hoveredNodeKey = next);
                  }
                },
                onTap: () => widget.onSelectNode(node.key),
              );
            }).toList();

            final activeSelectedKey = _hoveredNodeKey ?? widget.selectedNodeKey;
            final selectedMeta = NetworkNodeMeta.of(activeSelectedKey);
            final selectedEvents = widget.events
                .where((e) => e.targetNode == activeSelectedKey)
                .toList();

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: BreachTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BreachTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.device_hub_rounded,
                            color: BreachTheme.cyan,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'LIVE NETWORK TOPOLOGY',
                            style: BreachTheme.mono(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: BreachTheme.cyan,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'HOVER OR SELECT NODE TO INSPECT',
                        style: BreachTheme.mono(
                          fontSize: 10,
                          color: BreachTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (isWide)
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: nodeCards[0]),
                            _AnimatedLinkPipe(
                              isHot: _isLinkHot('gateway', 'api'),
                              isHighlighted: _isLinkHighlighted(
                                'gateway',
                                'api',
                                activeSelectedKey,
                              ),
                              progress: pulse,
                              horizontal: true,
                            ),
                            Expanded(child: nodeCards[1]),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _AnimatedLinkPipe(
                                isHot: _isLinkHot('api', 'auth'),
                                isHighlighted: _isLinkHighlighted(
                                  'api',
                                  'auth',
                                  activeSelectedKey,
                                ),
                                progress: pulse,
                                horizontal: false,
                              ),
                              _AnimatedLinkPipe(
                                isHot: _isLinkHot('api', 'database'),
                                isHighlighted: _isLinkHighlighted(
                                  'api',
                                  'database',
                                  activeSelectedKey,
                                ),
                                progress: pulse,
                                horizontal: false,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(child: nodeCards[2]),
                            const SizedBox(width: 24),
                            Expanded(child: nodeCards[3]),
                          ],
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        for (var i = 0; i < nodeCards.length; i++) ...[
                          nodeCards[i],
                          if (i < nodeCards.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  if (widget.showInlineInspector) ...[
                    const SizedBox(height: 14),
                    NodeTelemetryInspector(
                      meta: selectedMeta,
                      nodeEvents: selectedEvents,
                      allEvents: widget.allEvents,
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  bool _isLinkHot(String a, String b) {
    return widget.events.any(
      (e) => e.status == 'active' && (e.targetNode == a || e.targetNode == b),
    );
  }

  bool _isLinkHighlighted(String a, String b, String selected) {
    return selected == a || selected == b;
  }
}

class _AnimatedLinkPipe extends StatelessWidget {
  final bool isHot;
  final bool isHighlighted;
  final double progress;
  final bool horizontal;

  const _AnimatedLinkPipe({
    required this.isHot,
    required this.isHighlighted,
    required this.progress,
    required this.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final color = isHot
        ? BreachTheme.crimson
        : (isHighlighted ? BreachTheme.cyan : BreachTheme.emerald);
    return SizedBox(
      width: horizontal ? 38 : 18,
      height: horizontal ? 18 : 30,
      child: CustomPaint(
        painter: _LinkPipePainter(
          color: color,
          progress: progress,
          horizontal: horizontal,
          isHighlighted: isHighlighted || isHot,
        ),
      ),
    );
  }
}

class _LinkPipePainter extends CustomPainter {
  final Color color;
  final double progress;
  final bool horizontal;
  final bool isHighlighted;

  const _LinkPipePainter({
    required this.color,
    required this.progress,
    required this.horizontal,
    required this.isHighlighted,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final start = horizontal
        ? Offset(0, size.height / 2)
        : Offset(size.width / 2, 0);
    final end = horizontal
        ? Offset(size.width, size.height / 2)
        : Offset(size.width / 2, size.height);

    final trackPaint = Paint()
      ..color = color.withValues(alpha: isHighlighted ? 0.45 : 0.28)
      ..strokeWidth = isHighlighted ? 2.4 : 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, trackPaint);

    final packet = Offset.lerp(start, end, progress)!;
    final glow = Paint()
      ..color = color.withValues(alpha: 0.42)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(packet, 4.5, glow);
    canvas.drawCircle(packet, 2.3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _LinkPipePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.progress != progress ||
        oldDelegate.horizontal != horizontal ||
        oldDelegate.isHighlighted != isHighlighted;
  }
}

class _TopologyNodeCard extends StatelessWidget {
  final NetworkNodeMeta meta;
  final List<AttackEvent> activeEvents;
  final int mitigatedCount;
  final int failedCount;
  final bool hasLockedDependency;
  final double pulseValue;
  final bool selected;
  final bool hovered;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const _TopologyNodeCard({
    required this.meta,
    required this.activeEvents,
    required this.mitigatedCount,
    required this.failedCount,
    required this.hasLockedDependency,
    required this.pulseValue,
    required this.selected,
    required this.hovered,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final underAttack = activeEvents.isNotEmpty;
    final hasFailure = !underAttack && failedCount > 0;
    final color = underAttack
        ? (hasLockedDependency && activeEvents.length == 1
              ? BreachTheme.amber
              : BreachTheme.crimson)
        : (hasFailure ? BreachTheme.amber : BreachTheme.emerald);

    final statusText = underAttack
        ? 'UNDER ATTACK (${activeEvents.length})'
        : (hasFailure
              ? 'COMPROMISED'
              : (mitigatedCount > 0
                    ? 'DEFENDED ($mitigatedCount)'
                    : 'HEALTHY'));

    final borderAlpha = underAttack ? 0.52 + (pulseValue * 0.45) : 0.4;
    final glowAlpha = underAttack ? 0.1 + (pulseValue * 0.2) : 0.06;

    return Tooltip(
      message: '${meta.hostId} • ${meta.title} ($statusText)',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => onHover(true),
        onExit: (_) => onHover(false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: BreachMotion.duration(
                context,
                const Duration(milliseconds: 180),
              ),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (selected || hovered)
                    ? BreachTheme.elevatedSurface
                    : BreachTheme.secondaryBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected
                      ? BreachTheme.cyan
                      : color.withValues(alpha: borderAlpha),
                  width: (selected || hovered || underAttack) ? 1.6 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (selected ? BreachTheme.cyan : color).withValues(
                      alpha: selected ? 0.18 : glowAlpha,
                    ),
                    blurRadius: (selected || underAttack) ? 16 : 6,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(meta.icon, color: color, size: 19),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meta.title.toUpperCase(),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: BreachTheme.textPrimary,
                              ),
                            ),
                            Text(
                              '${meta.hostId} • ${meta.layerLabel}',
                              overflow: TextOverflow.ellipsis,
                              style: BreachTheme.mono(
                                fontSize: 10,
                                color: BreachTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          statusText,
                          style: BreachTheme.mono(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (activeEvents.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    for (final event in activeEvents)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 13,
                              color: BreachTheme.crimson,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                event.title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: BreachTheme.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SocRoleBadge(
                              role: event.requiredRole,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable node telemetry details panel shown in the War-Room right rail
/// (desktop) or inline beneath the topology (tablet/mobile).
class NodeTelemetryInspector extends StatelessWidget {
  final NetworkNodeMeta meta;
  final List<AttackEvent> nodeEvents;
  final List<AttackEvent> allEvents;

  const NodeTelemetryInspector({
    super.key,
    required this.meta,
    required this.nodeEvents,
    required this.allEvents,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: BreachMotion.duration(
        context,
        const Duration(milliseconds: 180),
      ),
      child: Container(
        key: ValueKey(meta.key),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BreachTheme.secondaryBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: BreachTheme.cyan.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(meta.icon, size: 16, color: BreachTheme.cyan),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'NODE INSPECTOR • ${meta.hostId}',
                    overflow: TextOverflow.ellipsis,
                    style: BreachTheme.mono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: BreachTheme.cyan,
                    ),
                  ),
                ),
                Text(
                  meta.layerLabel,
                  style: BreachTheme.mono(
                    fontSize: 9.5,
                    color: BreachTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              meta.title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            if (nodeEvents.isEmpty)
              const Text(
                'No active threats targeting this node in the current wave. Telemetry healthy.',
                style: TextStyle(
                  fontSize: 12,
                  color: BreachTheme.textSecondary,
                  height: 1.4,
                ),
              )
            else
              for (final event in nodeEvents) ...[
                _NodeEventInspectorRow(
                  event: event,
                  allEvents: allEvents,
                ),
                if (event != nodeEvents.last) const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _NodeEventInspectorRow extends StatelessWidget {
  final AttackEvent event;
  final List<AttackEvent> allEvents;

  const _NodeEventInspectorRow({
    required this.event,
    required this.allEvents,
  });

  @override
  Widget build(BuildContext context) {
    final prerequisite = event.dependencyEventId == null
        ? null
        : allEvents.cast<AttackEvent?>().firstWhere(
            (e) => e?.id == event.dependencyEventId,
            orElse: () => null,
          );
    final isMitigated = event.status == 'mitigated';
    final isLocked =
        !isMitigated &&
        prerequisite != null &&
        prerequisite.status != 'mitigated';
    final color = isMitigated
        ? BreachTheme.emerald
        : (isLocked ? BreachTheme.amber : BreachTheme.crimson);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SocRoleBadge(role: event.requiredRole, compact: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            event.description,
            style: const TextStyle(
              fontSize: 11.5,
              color: BreachTheme.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isMitigated
                ? 'MITIGATED • ${event.actionLabel}'
                : (isLocked
                      ? 'LOCKED • Waiting on ${SocRoleMeta.of(prerequisite.requiredRole).title} (${prerequisite.title})'
                      : 'ACTIVE • ${event.actionLabel} (SEV ${event.severity}/5)'),
            style: BreachTheme.mono(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
