import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/theme.dart';

/// Interactive 3D perspective network visualization for the BreachRoom Hero.
/// Supports mouse camera parallax, node hover identification, click-to-inspect
/// telemetry, simulated attack-path highlighting across Waves 1–3, and
/// reduced-motion static fallback. Clearly labeled as an illustrative preview.
class HeroSimulationPreview extends StatefulWidget {
  const HeroSimulationPreview({super.key});

  @override
  State<HeroSimulationPreview> createState() => _HeroSimulationPreviewState();
}

class _HeroSimulationPreviewState extends State<HeroSimulationPreview>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  double _phase = 0;
  double _targetYaw = 0.24;
  double _targetPitch = 0.26;
  double _currentYaw = 0.24;
  double _currentPitch = 0.26;

  int _selectedWave = 1;
  String? _hoveredNodeId;
  String _selectedNodeId = 'gateway';
  Offset? _pointerLocal;
  Size _canvasSize = Size.zero;

  static const List<_Node3D> _nodes = [
    _Node3D(
      id: 'gateway',
      label: 'EDGE GATEWAY',
      hostId: 'EDGE-GW-01',
      x: -1.35,
      y: -0.45,
      z: 0.55,
      radius: 17,
      summary:
          'Perimeter ingress node. Absorbs Wave 1 SYN floods and Wave 3 residential proxy swarms.',
    ),
    _Node3D(
      id: 'firewall',
      label: 'FIREWALL / WAF',
      hostId: 'WAF-OPS-02',
      x: -0.58,
      y: -0.22,
      z: 0.78,
      radius: 15,
      summary:
          'Enforces BGP blackholes, egress port 4444 blocks, and JA4 tarpit rules once Forensics isolates indicators.',
    ),
    _Node3D(
      id: 'api',
      label: 'API CORE MESH',
      hostId: 'API-CORE-03',
      x: 0.08,
      y: 0.02,
      z: 0.0,
      radius: 21,
      summary:
          'Central service plane routing client traffic across Auth and Data tiers. Targeted in all 3 waves.',
    ),
    _Node3D(
      id: 'workstations',
      label: 'SOC ENDPOINTS',
      hostId: 'WS-SOC-04',
      x: -0.92,
      y: 0.62,
      z: -0.44,
      radius: 14,
      summary:
          'Connected responder consoles coordinating live mitigations over Serverpod streams.',
    ),
    _Node3D(
      id: 'auth',
      label: 'AUTH CLUSTER',
      hostId: 'IDP-AUTH-05',
      x: 1.18,
      y: -0.58,
      z: -0.35,
      radius: 17,
      summary:
          'Identity provider & token store. Wave 3 targets compromised session replays and admin escalations.',
    ),
    _Node3D(
      id: 'database',
      label: 'DATA VAULT',
      hostId: 'PG-DATA-06',
      x: 1.08,
      y: 0.56,
      z: 0.38,
      radius: 17,
      summary:
          'Core PostgreSQL replica. Targeted in Wave 2 SQL injection exfiltration & outbound C2 tunnel.',
    ),
  ];

  static const List<(String, String)> _edges = [
    ('gateway', 'firewall'),
    ('firewall', 'api'),
    ('workstations', 'api'),
    ('api', 'auth'),
    ('api', 'database'),
    ('firewall', 'database'),
  ];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      final reduced = BreachMotion.reduced(context);
      final nextPhase = reduced
          ? 0.35
          : (elapsed.inMilliseconds / 3200.0) % 1.0;

      // Smooth damped camera interpolation toward pointer parallax.
      final nextYaw = _currentYaw + (_targetYaw - _currentYaw) * 0.12;
      final nextPitch = _currentPitch + (_targetPitch - _currentPitch) * 0.12;

      if (!reduced ||
          (nextYaw - _currentYaw).abs() > 0.001 ||
          (nextPitch - _currentPitch).abs() > 0.001) {
        setState(() {
          _phase = nextPhase;
          _currentYaw = nextYaw;
          _currentPitch = nextPitch;
        });
      }
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  List<_ProjectedNode> _projectNodes(Size size) {
    if (size.isEmpty) return const [];
    final cosY = math.cos(_currentYaw);
    final sinY = math.sin(_currentYaw);
    final cosX = math.cos(_currentPitch);
    final sinX = math.sin(_currentPitch);

    const focal = 4.2;
    final scaleBase = math.min(size.width, size.height) * 0.43;
    final center = Offset(size.width * 0.50, size.height * 0.42);

    final projected = <_ProjectedNode>[];
    for (final node in _nodes) {
      // Rotate around Y (yaw) then X (pitch).
      final x1 = node.x * cosY - node.z * sinY;
      final z1 = node.x * sinY + node.z * cosY;
      final y2 = node.y * cosX - z1 * sinX;
      final z2 = node.y * sinX + z1 * cosX;

      final perspective = focal / (focal + z2);
      final screen = Offset(
        center.dx + x1 * scaleBase * perspective,
        center.dy + y2 * scaleBase * perspective,
      );
      projected.add(
        _ProjectedNode(
          node: node,
          screen: screen,
          depth: z2,
          scale: perspective,
        ),
      );
    }
    projected.sort((a, b) => b.depth.compareTo(a.depth));
    return projected;
  }

  String? _hitTest(Offset position, Size size) {
    final projected = _projectNodes(size);
    // Iterate front-to-back (reverse of depth sort).
    for (final item in projected.reversed) {
      final hitRadius = (item.node.radius * item.scale) + 12;
      if ((item.screen - position).distance <= hitRadius) {
        return item.node.id;
      }
    }
    return null;
  }

  void _handleHover(Offset localPos, Size size) {
    _pointerLocal = localPos;
    if (!size.isEmpty && !BreachMotion.reduced(context)) {
      final nx = ((localPos.dx / size.width) - 0.5) * 2;
      final ny = ((localPos.dy / size.height) - 0.5) * 2;
      _targetYaw = 0.24 + (nx * 0.24);
      _targetPitch = 0.26 - (ny * 0.16);
    }
    final hit = _hitTest(localPos, size);
    if (hit != _hoveredNodeId) {
      setState(() => _hoveredNodeId = hit);
    }
  }

  void _resetCamera() {
    setState(() {
      _targetYaw = 0.24;
      _targetPitch = 0.26;
      _hoveredNodeId = null;
      _selectedNodeId = _WaveSpec3D.forWave(_selectedWave).primaryNodeId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final waveSpec = _WaveSpec3D.forWave(_selectedWave);
    final selectedNode = _nodes.firstWhere(
      (n) => n.id == (_hoveredNodeId ?? _selectedNodeId),
      orElse: () => _nodes.first,
    );

    return Container(
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BreachTheme.borderStrong),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: BreachTheme.cyan,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '3D TOPOLOGY PREVIEW',
                      style: BreachTheme.mono(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: BreachTheme.cyan,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: BreachTheme.secondaryBackground,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: BreachTheme.border),
                      ),
                      child: Text(
                        'ILLUSTRATIVE SIMULATION',
                        style: BreachTheme.mono(
                          fontSize: 9.5,
                          color: BreachTheme.textMuted,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _resetCamera,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Text(
                          'RESET VIEW',
                          style: BreachTheme.mono(
                            fontSize: 9.5,
                            color: BreachTheme.cyan,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: BreachTheme.border),
          SizedBox(
            height: 270,
            child: LayoutBuilder(
              builder: (context, constraints) {
                _canvasSize = constraints.biggest;
                final projected = _projectNodes(_canvasSize);
                final hoveredProj = _hoveredNodeId == null
                    ? null
                    : projected.cast<_ProjectedNode?>().firstWhere(
                        (p) => p?.node.id == _hoveredNodeId,
                        orElse: () => null,
                      );

                return MouseRegion(
                  cursor: _hoveredNodeId != null
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.grab,
                  onHover: (e) => _handleHover(e.localPosition, _canvasSize),
                  onExit: (_) {
                    if (mounted) {
                      setState(() {
                        _hoveredNodeId = null;
                        _targetYaw = 0.24;
                        _targetPitch = 0.26;
                      });
                    }
                  },
                  child: GestureDetector(
                    onTapDown: (details) {
                      final hit = _hitTest(details.localPosition, _canvasSize);
                      if (hit != null) {
                        setState(() => _selectedNodeId = hit);
                      }
                    },
                    child: ClipRect(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: _Hero3DTopologyPainter(
                                  projected: projected,
                                  edges: _edges,
                                  phase: _phase,
                                  yaw: _currentYaw,
                                  pitch: _currentPitch,
                                  waveSpec: waveSpec,
                                  selectedNodeId: _selectedNodeId,
                                  hoveredNodeId: _hoveredNodeId,
                                ),
                              ),
                            ),
                          ),
                          if (hoveredProj != null)
                            Positioned(
                              left: (hoveredProj.screen.dx - 75).clamp(
                                8.0,
                                math.max(8.0, _canvasSize.width - 170),
                              ),
                              top: math.max(8.0, hoveredProj.screen.dy - 46),
                              child: IgnorePointer(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: BreachTheme.elevatedSurface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: BreachTheme.cyan.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    '${hoveredProj.node.hostId} • ${hoveredProj.node.label}',
                                    style: BreachTheme.mono(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: BreachTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            left: 12,
                            bottom: 10,
                            child: IgnorePointer(
                              child: Text(
                                _pointerLocal == null
                                    ? 'MOVE CURSOR FOR PARALLAX • CLICK NODES TO INSPECT'
                                    : 'INTERACTIVE 3D DEPTH VIEW',
                                style: BreachTheme.mono(
                                  fontSize: 9,
                                  color: BreachTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    for (var wave = 1; wave <= 3; wave++) ...[
                      Expanded(
                        child: _PreviewWaveTab(
                          label:
                              'W$wave ${_WaveSpec3D.forWave(wave).shortName}',
                          selected: _selectedWave == wave,
                          onTap: () {
                            setState(() {
                              _selectedWave = wave;
                              _selectedNodeId = _WaveSpec3D.forWave(
                                wave,
                              ).primaryNodeId;
                            });
                          },
                        ),
                      ),
                      if (wave < 3) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: BreachMotion.duration(
                    context,
                    const Duration(milliseconds: 200),
                  ),
                  child: Container(
                    key: ValueKey('${_selectedWave}_${selectedNode.id}'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: BreachTheme.secondaryBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: BreachTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.adjust_rounded,
                              size: 14,
                              color: BreachTheme.cyan,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${selectedNode.hostId} • ${selectedNode.label}',
                                overflow: TextOverflow.ellipsis,
                                style: BreachTheme.mono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: BreachTheme.cyan,
                                ),
                              ),
                            ),
                            Text(
                              'PATH: ${waveSpec.pathLabel}',
                              style: BreachTheme.mono(
                                fontSize: 9.5,
                                color: BreachTheme.crimson,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          selectedNode.summary,
                          style: const TextStyle(
                            fontSize: 12,
                            color: BreachTheme.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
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

class _PreviewWaveTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PreviewWaveTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: BreachMotion.duration(
          context,
          const Duration(milliseconds: 160),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? BreachTheme.crimson.withValues(alpha: 0.14)
              : BreachTheme.secondaryBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? BreachTheme.crimson.withValues(alpha: 0.7)
                : BreachTheme.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: BreachTheme.mono(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: selected ? BreachTheme.crimson : BreachTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _Node3D {
  final String id;
  final String label;
  final String hostId;
  final double x;
  final double y;
  final double z;
  final double radius;
  final String summary;

  const _Node3D({
    required this.id,
    required this.label,
    required this.hostId,
    required this.x,
    required this.y,
    required this.z,
    required this.radius,
    required this.summary,
  });
}

class _ProjectedNode {
  final _Node3D node;
  final Offset screen;
  final double depth;
  final double scale;

  const _ProjectedNode({
    required this.node,
    required this.screen,
    required this.depth,
    required this.scale,
  });
}

class _WaveSpec3D {
  final String shortName;
  final String primaryNodeId;
  final String pathLabel;
  final Set<(String, String)> hotEdges;
  final Set<String> hotNodes;

  const _WaveSpec3D({
    required this.shortName,
    required this.primaryNodeId,
    required this.pathLabel,
    required this.hotEdges,
    required this.hotNodes,
  });

  static _WaveSpec3D forWave(int wave) {
    switch (wave) {
      case 1:
        return const _WaveSpec3D(
          shortName: 'DDoS',
          primaryNodeId: 'gateway',
          pathLabel: 'GW -> WAF -> API',
          hotEdges: {
            ('gateway', 'firewall'),
            ('firewall', 'api'),
          },
          hotNodes: {'gateway', 'firewall', 'api'},
        );
      case 2:
        return const _WaveSpec3D(
          shortName: 'SQLi',
          primaryNodeId: 'database',
          pathLabel: 'GW -> API -> DB',
          hotEdges: {
            ('firewall', 'api'),
            ('api', 'database'),
            ('firewall', 'database'),
          },
          hotNodes: {'api', 'database'},
        );
      default:
        return const _WaveSpec3D(
          shortName: 'Creds',
          primaryNodeId: 'auth',
          pathLabel: 'GW -> API -> AUTH',
          hotEdges: {
            ('gateway', 'firewall'),
            ('firewall', 'api'),
            ('api', 'auth'),
          },
          hotNodes: {'gateway', 'auth', 'api'},
        );
    }
  }
}

class _Hero3DTopologyPainter extends CustomPainter {
  final List<_ProjectedNode> projected;
  final List<(String, String)> edges;
  final double phase;
  final double yaw;
  final double pitch;
  final _WaveSpec3D waveSpec;
  final String selectedNodeId;
  final String? hoveredNodeId;

  const _Hero3DTopologyPainter({
    required this.projected,
    required this.edges,
    required this.phase,
    required this.yaw,
    required this.pitch,
    required this.waveSpec,
    required this.selectedNodeId,
    required this.hoveredNodeId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final map = <String, _ProjectedNode>{
      for (final p in projected) p.node.id: p,
    };

    // Draw subtle 3D tilted floor perspective grid.
    _drawPerspectiveFloor(canvas, size);

    // Draw connections sorted roughly by average depth.
    final sortedEdges = [...edges]
      ..sort((e1, e2) {
        final d1 = ((map[e1.$1]?.depth ?? 0) + (map[e1.$2]?.depth ?? 0)) / 2;
        final d2 = ((map[e2.$1]?.depth ?? 0) + (map[e2.$2]?.depth ?? 0)) / 2;
        return d2.compareTo(d1);
      });

    for (var i = 0; i < sortedEdges.length; i++) {
      final (aId, bId) = sortedEdges[i];
      final a = map[aId];
      final b = map[bId];
      if (a == null || b == null) continue;

      final isHot =
          waveSpec.hotEdges.contains((aId, bId)) ||
          waveSpec.hotEdges.contains((bId, aId));
      final color = isHot ? BreachTheme.crimson : BreachTheme.cyan;
      final avgDepthAlpha = (1.0 - (((a.depth + b.depth) / 2 + 1.4) / 4.2))
          .clamp(0.28, 0.9);

      final linePaint = Paint()
        ..color = color.withValues(alpha: (isHot ? 0.65 : 0.34) * avgDepthAlpha)
        ..strokeWidth = isHot ? 2.1 : 1.4;
      canvas.drawLine(a.screen, b.screen, linePaint);

      final t = (phase + i * 0.19) % 1.0;
      final particlePos = Offset.lerp(a.screen, b.screen, t)!;
      final particleGlow = Paint()
        ..color = color.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(particlePos, isHot ? 5.0 : 3.8, particleGlow);
      canvas.drawCircle(
        particlePos,
        isHot ? 2.5 : 2.0,
        Paint()..color = color,
      );
    }

    // Draw depth-sorted 3D nodes (back to front).
    for (final item in projected) {
      final node = item.node;
      final isSelected = node.id == selectedNodeId;
      final isHovered = node.id == hoveredNodeId;
      final isHot = waveSpec.hotNodes.contains(node.id);

      final accent = isHot
          ? (node.id == 'api' ? BreachTheme.amber : BreachTheme.crimson)
          : BreachTheme.emerald;
      final r = node.radius * item.scale;

      // Ambient halo
      if (isSelected || isHovered || isHot) {
        canvas.drawCircle(
          item.screen,
          r + (isSelected ? 10 : 6),
          Paint()
            ..color = (isSelected ? BreachTheme.cyan : accent).withValues(
              alpha: isSelected ? 0.22 : 0.14,
            ),
        );
      }

      // 3D shaded sphere body
      final spherePaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 0.9,
          colors: [
            Color.lerp(BreachTheme.elevatedSurface, accent, 0.38)!,
            BreachTheme.secondaryBackground,
          ],
        ).createShader(Rect.fromCircle(center: item.screen, radius: r));
      canvas.drawCircle(item.screen, r, spherePaint);

      // Ring border
      canvas.drawCircle(
        item.screen,
        r,
        Paint()
          ..color = isSelected ? BreachTheme.cyan : accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = (isSelected || isHovered) ? 2.2 : 1.5,
      );

      // Inner core dot
      canvas.drawCircle(item.screen, r * 0.28, Paint()..color = accent);

      // Label below node
      final tp = TextPainter(
        text: TextSpan(
          text: node.label,
          style: TextStyle(
            color: isSelected
                ? BreachTheme.textPrimary
                : BreachTheme.textSecondary,
            fontSize: (9.5 * item.scale).clamp(8.5, 11.5),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(item.screen.dx - tp.width / 2, item.screen.dy + r + 5),
      );
    }
  }

  void _drawPerspectiveFloor(Canvas canvas, Size size) {
    final cosY = math.cos(yaw);
    final sinY = math.sin(yaw);
    final cosX = math.cos(pitch);
    final sinX = math.sin(pitch);
    const focal = 4.2;
    final scaleBase = math.min(size.width, size.height) * 0.43;
    final center = Offset(size.width * 0.50, size.height * 0.42);

    Offset proj(double x, double y, double z) {
      final x1 = x * cosY - z * sinY;
      final z1 = x * sinY + z * cosY;
      final y2 = y * cosX - z1 * sinX;
      final z2 = y * sinX + z1 * cosX;
      final p = focal / (focal + z2);
      return Offset(
        center.dx + x1 * scaleBase * p,
        center.dy + y2 * scaleBase * p,
      );
    }

    final gridPaint = Paint()
      ..color = BreachTheme.border.withValues(alpha: 0.35)
      ..strokeWidth = 0.8;

    const yPlane = 1.05;
    for (var i = -2; i <= 2; i++) {
      final v = i * 0.72;
      canvas.drawLine(proj(v, yPlane, -1.4), proj(v, yPlane, 1.4), gridPaint);
      canvas.drawLine(
        proj(-1.5, yPlane, v * 0.9),
        proj(1.5, yPlane, v * 0.9),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Hero3DTopologyPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.selectedNodeId != selectedNodeId ||
        oldDelegate.hoveredNodeId != hoveredNodeId ||
        oldDelegate.waveSpec.shortName != waveSpec.shortName;
  }
}
