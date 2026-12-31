import 'package:breach_room_client/breach_room_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../providers/breach_room_provider.dart';
import '../widgets/cyber_widgets.dart';

/// Mobile-first SOC responder console featuring a role capability briefing,
/// role-filtered actionable threat cards, cross-role lock indicators, live
/// squad activity summary, and thumb-friendly one-tap mitigation controls.
class PlayerConsoleScreen extends ConsumerStatefulWidget {
  const PlayerConsoleScreen({super.key});

  @override
  ConsumerState<PlayerConsoleScreen> createState() =>
      _PlayerConsoleScreenState();
}

class _PlayerConsoleScreenState extends ConsumerState<PlayerConsoleScreen> {
  bool _showSquadActivity = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(breachRoomProvider);
    final controller = ref.read(breachRoomProvider.notifier);
    final snapshot = state.snapshot;
    final me = state.participant;

    if (snapshot == null || me == null) {
      return const Scaffold(
        body: TacticalBackdrop(
          child: Center(
            child: CircularProgressIndicator(color: BreachTheme.cyan),
          ),
        ),
      );
    }

    final room = snapshot.room;
    final assignedRoles = snapshot.participants.map((p) => p.role).toSet();
    final waveEvents = snapshot.attackEvents
        .where((e) => e.waveNumber == room.currentWave)
        .toList();

    final myActionable = waveEvents.where((e) {
      if (e.status != 'active') return false;
      return e.requiredRole == me.role ||
          !assignedRoles.contains(e.requiredRole);
    }).toList();

    final teammateActive = waveEvents.where((e) {
      if (e.status != 'active') return false;
      return e.requiredRole != me.role &&
          assignedRoles.contains(e.requiredRole);
    }).toList();

    final mitigatedThisWave = waveEvents
        .where((e) => e.status == 'mitigated')
        .toList();
    final roleMeta = SocRoleMeta.of(me.role);
    final recentLogs = snapshot.recentLogs.take(6).toList();

    return Scaffold(
      body: TacticalBackdrop(
        accentColor: roleMeta.color,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                children: [
                  _ConsoleTopHeader(
                    room: room,
                    me: me,
                    streamState: state.streamState,
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      children: [
                        TacticalMessageBanner(
                          errorMessage: state.errorMessage,
                          infoMessage: state.infoMessage,
                          onDismiss: controller.clearMessages,
                        ),
                        _SpecialistCapabilityBrief(meta: roleMeta),
                        const SizedBox(height: 14),
                        _SectionHeader(
                          title: 'YOUR ACTION DECK',
                          count: myActionable.length,
                          color: roleMeta.color,
                        ),
                        const SizedBox(height: 10),
                        if (myActionable.isEmpty)
                          _EmptyActionDeckCard(
                            teammateCount: teammateActive.length,
                          )
                        else
                          for (final event in myActionable) ...[
                            _ThreatActionCard(
                              event: event,
                              allEvents: snapshot.attackEvents,
                              isUnassignedFallback:
                                  event.requiredRole != me.role,
                              isExecuting: state.mitigatingEventId == event.id,
                              anyBusy: state.mitigatingEventId != null,
                              onExecute: () =>
                                  controller.executeMitigation(event.id!),
                            ),
                            const SizedBox(height: 12),
                          ],
                        if (teammateActive.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _SectionHeader(
                            title: 'TEAMMATE QUEUE (ACTIVE)',
                            count: teammateActive.length,
                            color: BreachTheme.textSecondary,
                          ),
                          const SizedBox(height: 10),
                          for (final event in teammateActive) ...[
                            _TeammateQueueTile(event: event),
                            const SizedBox(height: 8),
                          ],
                        ],
                        if (recentLogs.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _MobileActivityToggle(
                            logs: recentLogs,
                            expanded: _showSquadActivity,
                            onToggle: () => setState(
                              () => _showSquadActivity = !_showSquadActivity,
                            ),
                          ),
                        ],
                        if (mitigatedThisWave.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _SectionHeader(
                            title: 'NEUTRALIZED IN WAVE ${room.currentWave}',
                            count: mitigatedThisWave.length,
                            color: BreachTheme.emerald,
                          ),
                          const SizedBox(height: 10),
                          for (final event in mitigatedThisWave) ...[
                            _MitigatedTile(event: event),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsoleTopHeader extends StatelessWidget {
  final Room room;
  final Participant me;
  final StreamConnectionState streamState;

  const _ConsoleTopHeader({
    required this.room,
    required this.me,
    required this.streamState,
  });

  @override
  Widget build(BuildContext context) {
    final roleMeta = SocRoleMeta.of(me.role);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: BreachTheme.secondaryBackground,
        border: Border(
          bottom: BorderSide(color: roleMeta.color.withValues(alpha: 0.45)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${me.nickname.toUpperCase()} • ROOM ${room.code}',
                      overflow: TextOverflow.ellipsis,
                      style: BreachTheme.mono(
                        fontSize: 11.5,
                        color: BreachTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SocRoleBadge(role: me.role),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: BreachTheme.crimson.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: BreachTheme.crimson.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            'WAVE ${room.currentWave}/3',
                            style: BreachTheme.mono(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: BreachTheme.crimson,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StreamSyncChip(streamState: streamState),
                  const SizedBox(height: 6),
                  AnimatedIntCounter(
                    value: room.containmentScore,
                    suffix: ' PTS',
                    style: BreachTheme.mono(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BreachTheme.emerald,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          SystemHealthGauge(health: room.systemHealth, compact: true),
        ],
      ),
    );
  }
}

class _SpecialistCapabilityBrief extends StatelessWidget {
  final SocRoleMeta meta;

  const _SpecialistCapabilityBrief({required this.meta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: meta.color.withValues(alpha: 0.38)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: meta.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(meta.icon, size: 18, color: meta.color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.capabilityLabel,
                  style: BreachTheme.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: meta.color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Inspects: ${meta.inspects} • Controls: ${meta.controls}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BreachTheme.textSecondary,
                    height: 1.35,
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

class _MobileActivityToggle extends StatelessWidget {
  final List<ActionLog> logs;
  final bool expanded;
  final VoidCallback onToggle;

  const _MobileActivityToggle({
    required this.logs,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BreachTheme.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  const Icon(
                    Icons.terminal_rounded,
                    size: 16,
                    color: BreachTheme.cyan,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      expanded
                          ? 'SQUAD ACTIVITY FEED'
                          : 'LATEST: ${logs.first.message}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: BreachTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: BreachTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1, color: BreachTheme.border),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final log in logs) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: !log.success
                                ? BreachTheme.crimson
                                : (log.participantId == 0
                                      ? BreachTheme.amber
                                      : BreachTheme.emerald),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            log.message,
                            style: const TextStyle(
                              fontSize: 12,
                              color: BreachTheme.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (log != logs.last) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: BreachTheme.mono(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: BreachTheme.mono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThreatActionCard extends StatelessWidget {
  final AttackEvent event;
  final List<AttackEvent> allEvents;
  final bool isUnassignedFallback;
  final bool isExecuting;
  final bool anyBusy;
  final VoidCallback onExecute;

  const _ThreatActionCard({
    required this.event,
    required this.allEvents,
    required this.isUnassignedFallback,
    required this.isExecuting,
    required this.anyBusy,
    required this.onExecute,
  });

  @override
  Widget build(BuildContext context) {
    final prerequisite = event.dependencyEventId == null
        ? null
        : allEvents.cast<AttackEvent?>().firstWhere(
            (e) => e?.id == event.dependencyEventId,
            orElse: () => null,
          );
    final isLocked = prerequisite != null && prerequisite.status != 'mitigated';
    final roleMeta = SocRoleMeta.of(event.requiredRole);
    final nodeMeta = NetworkNodeMeta.of(event.targetNode);
    final accent = isLocked ? BreachTheme.amber : roleMeta.color;

    return CyberPanel(
      padding: const EdgeInsets.all(16),
      borderColor: accent.withValues(alpha: 0.65),
      glowColor: isLocked ? BreachTheme.amber : accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: BreachTheme.secondaryBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: BreachTheme.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(nodeMeta.icon, size: 13, color: BreachTheme.cyan),
                    const SizedBox(width: 5),
                    Text(
                      nodeMeta.title.toUpperCase(),
                      style: BreachTheme.mono(
                        fontSize: 11,
                        color: BreachTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SocRoleBadge(role: event.requiredRole, compact: true),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: BreachTheme.crimson.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'SEV ${event.severity}/5',
                  style: BreachTheme.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: BreachTheme.crimson,
                  ),
                ),
              ),
              if (isUnassignedFallback)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: BreachTheme.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: BreachTheme.amber.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    'UNASSIGNED ROLE COVER',
                    style: BreachTheme.mono(
                      fontSize: 9.5,
                      color: BreachTheme.amber,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            event.title,
            style: BreachTheme.heading(
              fontSize: 17,
              color: BreachTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            event.description,
            style: const TextStyle(
              fontSize: 13.5,
              color: BreachTheme.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          if (isLocked) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: BreachTheme.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: BreachTheme.amber.withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    color: BreachTheme.amber,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'LOCKED — Waiting for ${SocRoleMeta.of(prerequisite.requiredRole).title} to complete "${prerequisite.title}"',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: BreachTheme.amber,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          TacticalPressWrapper(
            enabled: !isLocked && !anyBusy,
            child: ElevatedButton.icon(
              onPressed: (isLocked || anyBusy) ? null : onExecute,
              style: ElevatedButton.styleFrom(
                backgroundColor: isLocked
                    ? BreachTheme.elevatedSurface
                    : accent,
                foregroundColor: isLocked
                    ? BreachTheme.amber
                    : const Color(0xFF041016),
                minimumSize: const Size.fromHeight(52),
              ),
              icon: isExecuting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      isLocked
                          ? Icons.lock_outline_rounded
                          : Icons.bolt_rounded,
                    ),
              label: Text(
                isExecuting
                    ? 'DEPLOYING MITIGATION...'
                    : (isLocked
                          ? 'AWAITING PREREQUISITE'
                          : event.actionLabel.toUpperCase()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyActionDeckCard extends StatelessWidget {
  final int teammateCount;

  const _EmptyActionDeckCard({required this.teammateCount});

  @override
  Widget build(BuildContext context) {
    return CyberPanel(
      borderColor: BreachTheme.emerald.withValues(alpha: 0.5),
      child: Column(
        children: [
          const Icon(
            Icons.verified_rounded,
            color: BreachTheme.emerald,
            size: 36,
          ),
          const SizedBox(height: 10),
          const Text(
            'Your Sector Is Clear',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: BreachTheme.emerald,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            teammateCount > 0
                ? 'Coordinate with your squad — $teammateCount active threat(s) remain in teammates\' queues.'
                : 'Stand by for the next wave escalation.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: BreachTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _TeammateQueueTile extends StatelessWidget {
  final AttackEvent event;

  const _TeammateQueueTile({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BreachTheme.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  NetworkNodeMeta.of(event.targetNode).title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: BreachTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          SocRoleBadge(role: event.requiredRole, compact: true),
        ],
      ),
    );
  }
}

class _MitigatedTile extends StatelessWidget {
  final AttackEvent event;

  const _MitigatedTile({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: BreachTheme.emerald.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: BreachTheme.emerald.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: BreachTheme.emerald,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              event.title,
              style: const TextStyle(
                color: BreachTheme.textSecondary,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
