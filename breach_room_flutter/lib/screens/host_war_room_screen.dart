import 'package:breach_room_client/breach_room_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../providers/breach_room_provider.dart';
import '../widgets/cyber_widgets.dart';
import '../widgets/network_topology_board.dart';

/// Enterprise SOC War-Room Dashboard following Section 09's tactical grid:
/// TOP: Branding, Room ID, Session state, Wave, Stream state, Health, Score, End
/// LEFT: Wave progression, Objectives, Threat Vector Queue
/// CENTER: Large Interactive Network Topology
/// RIGHT: Team Coordination & Selected Node Telemetry Inspector
/// BOTTOM: Live Incident Activity Timeline
class HostWarRoomScreen extends ConsumerStatefulWidget {
  const HostWarRoomScreen({super.key});

  @override
  ConsumerState<HostWarRoomScreen> createState() => _HostWarRoomScreenState();
}

class _HostWarRoomScreenState extends ConsumerState<HostWarRoomScreen> {
  String _selectedNodeKey = 'gateway';
  int _lastWave = 0;

  String _waveSubtitle(int wave) {
    switch (wave) {
      case 1:
        return 'VOLUMETRIC DDoS';
      case 2:
        return 'SQL INJECTION';
      case 3:
        return 'CREDENTIAL STUFFING';
      default:
        return 'STANDBY';
    }
  }

  String _waveObjective(int wave) {
    switch (wave) {
      case 1:
        return 'Isolate botnet ASN, deploy Gateway BGP blackhole, and trigger API failover.';
      case 2:
        return 'Pinpoint vulnerable SQL AST sink, hotfix Data Vault queries, and sever egress :4444.';
      case 3:
        return 'Correlate JA4 proxy swarm, revoke hijacked admin tokens, and retire legacy /auth/v1.';
      default:
        return 'Monitoring infrastructure telemetry.';
    }
  }

  Future<void> _confirmEndRoom(
    BuildContext context,
    BreachRoomController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BreachTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: BreachTheme.borderStrong),
        ),
        title: const Text('Terminate Command Room?'),
        content: const Text(
          'This stops the active attack simulation and moves all connected responders to the post-incident debrief.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: BreachTheme.crimson,
              foregroundColor: BreachTheme.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('END ROOM'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.endRoom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(breachRoomProvider);
    final controller = ref.read(breachRoomProvider.notifier);
    final snapshot = state.snapshot;

    if (snapshot == null) {
      return const Scaffold(
        body: TacticalBackdrop(
          child: Center(
            child: CircularProgressIndicator(color: BreachTheme.cyan),
          ),
        ),
      );
    }

    final room = snapshot.room;
    final currentWaveEvents = snapshot.attackEvents
        .where((e) => e.waveNumber == room.currentWave)
        .toList();

    if (_lastWave != room.currentWave) {
      _lastWave = room.currentWave;
      final firstActive = currentWaveEvents.cast<AttackEvent?>().firstWhere(
        (e) => e?.status == 'active',
        orElse: () => null,
      );
      if (firstActive != null) {
        _selectedNodeKey = firstActive.targetNode;
      }
    }

    final selectedMeta = NetworkNodeMeta.of(_selectedNodeKey);
    final selectedNodeEvents = currentWaveEvents
        .where((e) => e.targetNode == _selectedNodeKey)
        .toList();

    return Scaffold(
      body: TacticalBackdrop(
        accentColor: room.systemHealth < 40
            ? BreachTheme.crimson
            : BreachTheme.cyan,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopTelemetryBar(
                  room: room,
                  waveSubtitle: _waveSubtitle(room.currentWave),
                  streamState: state.streamState,
                  isEnding: state.isLoading,
                  onEndRoom: () => _confirmEndRoom(context, controller),
                ),
                const SizedBox(height: 10),
                TacticalMessageBanner(
                  errorMessage: state.errorMessage,
                  infoMessage: state.infoMessage,
                  onDismiss: controller.clearMessages,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isDesktop = constraints.maxWidth >= 1040;
                      if (isDesktop) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: SingleChildScrollView(
                                      child: _LeftMissionRail(
                                        waveNumber: room.currentWave,
                                        objective: _waveObjective(
                                          room.currentWave,
                                        ),
                                        waveEvents: currentWaveEvents,
                                        allEvents: snapshot.attackEvents,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 5,
                                    child: SingleChildScrollView(
                                      child: NetworkTopologyBoard(
                                        events: currentWaveEvents,
                                        allEvents: snapshot.attackEvents,
                                        currentWave: room.currentWave,
                                        selectedNodeKey: _selectedNodeKey,
                                        onSelectNode: (key) => setState(
                                          () => _selectedNodeKey = key,
                                        ),
                                        showInlineInspector: false,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 3,
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _TeamCoordinationPanel(
                                            participants: snapshot.participants,
                                            allEvents: currentWaveEvents,
                                          ),
                                          const SizedBox(height: 12),
                                          NodeTelemetryInspector(
                                            meta: selectedMeta,
                                            nodeEvents: selectedNodeEvents,
                                            allEvents: snapshot.attackEvents,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 170,
                              child: _IncidentTimelineDock(
                                logs: snapshot.recentLogs,
                              ),
                            ),
                          ],
                        );
                      }

                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            WaveProgressionBar(currentWave: room.currentWave),
                            const SizedBox(height: 12),
                            NetworkTopologyBoard(
                              events: currentWaveEvents,
                              allEvents: snapshot.attackEvents,
                              currentWave: room.currentWave,
                              selectedNodeKey: _selectedNodeKey,
                              onSelectNode: (key) =>
                                  setState(() => _selectedNodeKey = key),
                              showInlineInspector: true,
                            ),
                            const SizedBox(height: 12),
                            _LeftMissionRail(
                              waveNumber: room.currentWave,
                              objective: _waveObjective(room.currentWave),
                              waveEvents: currentWaveEvents,
                              allEvents: snapshot.attackEvents,
                              showVerticalWaveStepper: false,
                            ),
                            const SizedBox(height: 12),
                            _TeamCoordinationPanel(
                              participants: snapshot.participants,
                              allEvents: currentWaveEvents,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 260,
                              child: _IncidentTimelineDock(
                                logs: snapshot.recentLogs,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopTelemetryBar extends StatelessWidget {
  final Room room;
  final String waveSubtitle;
  final StreamConnectionState streamState;
  final bool isEnding;
  final VoidCallback onEndRoom;

  const _TopTelemetryBar({
    required this.room,
    required this.waveSubtitle,
    required this.streamState,
    required this.isEnding,
    required this.onEndRoom,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: BreachTheme.secondaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BreachTheme.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 880;
          final roomChip = Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shield_moon_rounded,
                    color: BreachTheme.cyan,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'BREACHROOM',
                    style: BreachTheme.mono(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: BreachTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: BreachTheme.cyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: BreachTheme.cyan.withValues(alpha: 0.48),
                  ),
                ),
                child: Text(
                  'ROOM ${room.code}',
                  style: BreachTheme.mono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: BreachTheme.cyan,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: BreachTheme.crimson.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: BreachTheme.crimson.withValues(alpha: 0.48),
                  ),
                ),
                child: Text(
                  'WAVE 0${room.currentWave}/03 • $waveSubtitle',
                  style: BreachTheme.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: BreachTheme.crimson,
                  ),
                ),
              ),
              StreamSyncChip(streamState: streamState),
            ],
          );

          final scoreAndAction = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'SCORE',
                    style: BreachTheme.mono(
                      fontSize: 9.5,
                      color: BreachTheme.textMuted,
                    ),
                  ),
                  AnimatedIntCounter(
                    value: room.containmentScore,
                    suffix: ' PTS',
                    style: BreachTheme.mono(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: BreachTheme.emerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              OutlinedButton.icon(
                onPressed: isEnding ? null : onEndRoom,
                style: OutlinedButton.styleFrom(
                  foregroundColor: BreachTheme.crimson,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  side: BorderSide(
                    color: BreachTheme.crimson.withValues(alpha: 0.6),
                  ),
                ),
                icon: const Icon(Icons.stop_circle_outlined, size: 16),
                label: const Text('END ROOM'),
              ),
            ],
          );

          if (isWide) {
            return Row(
              children: [
                Flexible(flex: 5, child: roomChip),
                const SizedBox(width: 18),
                Expanded(
                  flex: 4,
                  child: SystemHealthGauge(health: room.systemHealth),
                ),
                const SizedBox(width: 18),
                scoreAndAction,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [roomChip, scoreAndAction],
              ),
              const SizedBox(height: 10),
              SystemHealthGauge(health: room.systemHealth),
            ],
          );
        },
      ),
    );
  }
}

class _LeftMissionRail extends StatelessWidget {
  final int waveNumber;
  final String objective;
  final List<AttackEvent> waveEvents;
  final List<AttackEvent> allEvents;
  final bool showVerticalWaveStepper;

  const _LeftMissionRail({
    required this.waveNumber,
    required this.objective,
    required this.waveEvents,
    required this.allEvents,
    this.showVerticalWaveStepper = true,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount = waveEvents.where((e) => e.status == 'active').length;
    final mitigatedTotal = allEvents
        .where((e) => e.status == 'mitigated')
        .length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BreachTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.track_changes_rounded,
                size: 16,
                color: BreachTheme.amber,
              ),
              const SizedBox(width: 6),
              Text(
                'WAVE & OBJECTIVES',
                style: BreachTheme.mono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: BreachTheme.amber,
                ),
              ),
              const Spacer(),
              Text(
                '$mitigatedTotal/10 CLEARED',
                style: BreachTheme.mono(
                  fontSize: 10,
                  color: BreachTheme.cyan,
                ),
              ),
            ],
          ),
          if (showVerticalWaveStepper) ...[
            const SizedBox(height: 10),
            WaveProgressionBar(currentWave: waveNumber, vertical: true),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: BreachTheme.secondaryBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: BreachTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WAVE 0$waveNumber OBJECTIVE ($activeCount ACTIVE)',
                  style: BreachTheme.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: BreachTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  objective,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BreachTheme.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'THREAT VECTOR QUEUE',
            style: BreachTheme.mono(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: BreachTheme.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (final event in waveEvents) ...[
            _CompactWaveVectorTile(
              event: event,
              allEvents: allEvents,
            ),
            if (event != waveEvents.last) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _CompactWaveVectorTile extends StatelessWidget {
  final AttackEvent event;
  final List<AttackEvent> allEvents;

  const _CompactWaveVectorTile({
    required this.event,
    required this.allEvents,
  });

  @override
  Widget build(BuildContext context) {
    final dep = event.dependencyEventId == null
        ? null
        : allEvents.cast<AttackEvent?>().firstWhere(
            (e) => e?.id == event.dependencyEventId,
            orElse: () => null,
          );
    final isMitigated = event.status == 'mitigated';
    final isLocked = !isMitigated && dep != null && dep.status != 'mitigated';
    final statusColor = isMitigated
        ? BreachTheme.emerald
        : (isLocked ? BreachTheme.amber : BreachTheme.crimson);
    final statusLabel = isMitigated
        ? 'MITIGATED'
        : (isLocked
              ? 'LOCKED (${SocRoleMeta.of(dep.requiredRole).shortLabel})'
              : 'ACTIVE');

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: BreachTheme.secondaryBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isMitigated
                    ? Icons.check_circle_rounded
                    : (isLocked
                          ? Icons.lock_clock_rounded
                          : Icons.crisis_alert_rounded),
                size: 14,
                color: statusColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  event.title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    decoration: isMitigated ? TextDecoration.lineThrough : null,
                    color: isMitigated
                        ? BreachTheme.textSecondary
                        : BreachTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SocRoleBadge(role: event.requiredRole, compact: true),
              Text(
                statusLabel,
                style: BreachTheme.mono(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeamCoordinationPanel extends StatelessWidget {
  final List<Participant> participants;
  final List<AttackEvent> allEvents;

  const _TeamCoordinationPanel({
    required this.participants,
    required this.allEvents,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BreachTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups_rounded,
                size: 16,
                color: BreachTheme.emerald,
              ),
              const SizedBox(width: 6),
              Text(
                'TEAM COORDINATION (${participants.length})',
                style: BreachTheme.mono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: BreachTheme.emerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (participants.isEmpty)
            const Text(
              'No responders joined.',
              style: TextStyle(fontSize: 12, color: BreachTheme.textMuted),
            )
          else
            for (final p in participants) ...[
              _ResponderRow(
                participant: p,
                pendingForRole: allEvents
                    .where(
                      (e) => e.status == 'active' && e.requiredRole == p.role,
                    )
                    .length,
              ),
              if (p != participants.last) const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _ResponderRow extends StatelessWidget {
  final Participant participant;
  final int pendingForRole;

  const _ResponderRow({
    required this.participant,
    required this.pendingForRole,
  });

  @override
  Widget build(BuildContext context) {
    final meta = SocRoleMeta.of(participant.role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: BreachTheme.secondaryBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: meta.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(meta.icon, size: 15, color: meta.color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  participant.nickname,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${meta.shortLabel} • ${pendingForRole > 0 ? "$pendingForRole active task" : "standby"}',
                  overflow: TextOverflow.ellipsis,
                  style: BreachTheme.mono(
                    fontSize: 9.5,
                    color: meta.color,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${participant.actionsTaken}x',
            style: BreachTheme.mono(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: BreachTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncidentTimelineDock extends StatelessWidget {
  final List<ActionLog> logs;

  const _IncidentTimelineDock({required this.logs});

  String _formatClock(DateTime ts) {
    final local = ts.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    final s = local.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  (IconData, String, Color) _categoryMeta(ActionLog log) {
    if (!log.success) {
      return (Icons.block_rounded, 'BLOCKED', BreachTheme.crimson);
    }
    if (log.participantId == 0) {
      return (Icons.radar_rounded, 'SIEM ALERT', BreachTheme.amber);
    }
    return (Icons.verified_rounded, 'DEFENSE', BreachTheme.emerald);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BreachTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.terminal_rounded,
                size: 16,
                color: BreachTheme.cyan,
              ),
              const SizedBox(width: 8),
              Text(
                'INCIDENT ACTIVITY TIMELINE',
                style: BreachTheme.mono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: BreachTheme.cyan,
                ),
              ),
              const Spacer(),
              Text(
                '${logs.length} EVENTS',
                style: BreachTheme.mono(
                  fontSize: 10,
                  color: BreachTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: logs.isEmpty
                ? const Center(
                    child: Text(
                      'Monitoring SIEM telemetry stream...',
                      style: TextStyle(color: BreachTheme.textMuted),
                    ),
                  )
                : ListView.separated(
                    itemCount: logs.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 10, color: BreachTheme.border),
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final (icon, category, accent) = _categoryMeta(log);

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatClock(log.timestamp),
                            style: BreachTheme.mono(
                              fontSize: 10.5,
                              color: BreachTheme.textMuted,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(icon, size: 14, color: accent),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              category,
                              style: BreachTheme.mono(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              log.message,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: BreachTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
