import 'package:breach_room_client/breach_room_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../providers/breach_room_provider.dart';
import '../widgets/cyber_widgets.dart';

/// Shared post-incident debrief displaying CONTAINED / BREACHED outcome,
/// animated summary metrics, MVP responder spotlight, team scoreboard,
/// chronological timeline, and session cleanup actions.
class DebriefScreen extends ConsumerWidget {
  const DebriefScreen({super.key});

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    final s = local.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(breachRoomProvider);
    final controller = ref.read(breachRoomProvider.notifier);
    final report = state.debrief;
    final isHost = state.mode == SessionMode.host;

    if (state.isDebriefLoading && report == null) {
      return const Scaffold(
        body: TacticalBackdrop(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: BreachTheme.cyan),
                SizedBox(height: 14),
                Text(
                  'Compiling Post-Incident Debrief...',
                  style: TextStyle(color: BreachTheme.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (report == null) {
      return Scaffold(
        body: TacticalBackdrop(
          accentColor: BreachTheme.crimson,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: CyberPanel(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: BreachTheme.crimson,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage ?? 'Unable to load debrief report.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton(
                            onPressed: () => controller.leaveToHome(),
                            child: const Text('HOME'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: controller.loadDebrief,
                            child: const Text('RETRY'),
                          ),
                        ],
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

    final isContained = report.room.outcome == 'CONTAINED';
    final bannerColor = isContained ? BreachTheme.emerald : BreachTheme.crimson;

    return Scaffold(
      body: TacticalBackdrop(
        accentColor: bannerColor,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CyberPanel(
                      borderColor: bannerColor.withValues(alpha: 0.75),
                      glowColor: bannerColor,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: bannerColor.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isContained
                                  ? Icons.verified_user_rounded
                                  : Icons.gpp_bad_rounded,
                              color: bannerColor,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isContained
                                ? 'THREAT CONTAINED'
                                : 'SYSTEM BREACHED',
                            textAlign: TextAlign.center,
                            style: BreachTheme.mono(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: bannerColor,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isContained
                                ? 'Your SOC squad neutralized all 3 cyberattack waves in room ${report.room.code}.'
                                : 'Critical infrastructure integrity failed in room ${report.room.code}.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: BreachTheme.textSecondary,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          WaveProgressionBar(
                            currentWave: report.room.currentWave,
                            ended: true,
                            contained: isContained,
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              _AnimatedStatPill(
                                label: 'CONTAINMENT SCORE',
                                value: report.room.containmentScore,
                                suffix: ' PTS',
                                color: BreachTheme.cyan,
                              ),
                              _AnimatedStatPill(
                                label: 'THREATS MITIGATED',
                                value: report.totalMitigated,
                                suffix: ' / 10',
                                color: BreachTheme.emerald,
                              ),
                              _AnimatedStatPill(
                                label: 'FINAL HEALTH',
                                value: report.room.systemHealth,
                                suffix: '%',
                                color: BreachTheme.healthColor(
                                  report.room.systemHealth,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 780;
                        final mvpCard = _MvpAndScoreboardCard(report: report);
                        final timelineCard = _TimelineCard(
                          timeline: report.timeline,
                          formatTime: _formatTimestamp,
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: mvpCard),
                              const SizedBox(width: 18),
                              Expanded(flex: 6, child: timelineCard),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            mvpCard,
                            const SizedBox(height: 18),
                            timelineCard,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        if (isHost)
                          TacticalPressWrapper(
                            enabled: !state.isLoading,
                            child: ElevatedButton.icon(
                              onPressed: state.isLoading
                                  ? null
                                  : () async {
                                      await controller.endRoom(
                                        returnToHome: true,
                                      );
                                      await controller.createRoom();
                                    },
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('START NEW ROOM'),
                            ),
                          ),
                        OutlinedButton.icon(
                          onPressed: () {
                            if (isHost) {
                              controller.endRoom(returnToHome: true);
                            } else {
                              controller.leaveToHome();
                            }
                          },
                          icon: const Icon(Icons.home_rounded),
                          label: Text(
                            isHost
                                ? 'CLOSE SESSION & RETURN HOME'
                                : 'RETURN TO HOME',
                          ),
                        ),
                      ],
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
}

class _AnimatedStatPill extends StatelessWidget {
  final String label;
  final int value;
  final String suffix;
  final Color color;

  const _AnimatedStatPill({
    required this.label,
    required this.value,
    required this.suffix,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: BreachTheme.secondaryBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: BreachTheme.mono(
              fontSize: 10,
              color: BreachTheme.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedIntCounter(
            value: value,
            suffix: suffix,
            style: BreachTheme.mono(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MvpAndScoreboardCard extends StatelessWidget {
  final DebriefReport report;

  const _MvpAndScoreboardCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final mvp = report.mvpParticipant;
    final maxActions = report.participants.fold<int>(
      1,
      (maxVal, p) => p.actionsTaken > maxVal ? p.actionsTaken : maxVal,
    );

    return CyberPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RESPONDER PERFORMANCE',
            style: BreachTheme.mono(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: BreachTheme.cyan,
            ),
          ),
          const SizedBox(height: 14),
          if (mvp != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BreachTheme.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: BreachTheme.amber.withValues(alpha: 0.65),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: BreachTheme.amber,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MVP RESPONDER',
                          style: BreachTheme.mono(
                            fontSize: 10,
                            color: BreachTheme.amber,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          mvp.nickname,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SocRoleBadge(role: mvp.role, compact: true),
                      ],
                    ),
                  ),
                  Text(
                    '${mvp.actionsTaken}\nACTIONS',
                    textAlign: TextAlign.right,
                    style: BreachTheme.mono(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: BreachTheme.amber,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (report.participants.isEmpty)
            const Text(
              'No responders recorded.',
              style: TextStyle(color: BreachTheme.textMuted),
            )
          else
            for (final p in report.participants)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: BreachTheme.secondaryBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: BreachTheme.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.nickname,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        SocRoleBadge(role: p.role, compact: true),
                        const SizedBox(width: 10),
                        Text(
                          '${p.actionsTaken}x',
                          style: BreachTheme.mono(
                            fontSize: 13,
                            color: BreachTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (p.actionsTaken / maxActions).clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: BreachTheme.surface,
                        color: SocRoleMeta.of(p.role).color,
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

class _TimelineCard extends StatelessWidget {
  final List<ActionLog> timeline;
  final String Function(DateTime) formatTime;

  const _TimelineCard({
    required this.timeline,
    required this.formatTime,
  });

  (IconData, Color) _entryStyle(ActionLog entry) {
    if (!entry.success) {
      return (Icons.block_rounded, BreachTheme.crimson);
    }
    if (entry.participantId == 0) {
      return (Icons.radar_rounded, BreachTheme.amber);
    }
    return (Icons.check_circle_rounded, BreachTheme.emerald);
  }

  @override
  Widget build(BuildContext context) {
    return CyberPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INCIDENT RESPONSE TIMELINE',
            style: BreachTheme.mono(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: BreachTheme.emerald,
            ),
          ),
          const SizedBox(height: 14),
          if (timeline.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No timeline actions logged.',
                style: TextStyle(color: BreachTheme.textMuted),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: timeline.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final entry = timeline[index];
                final (icon, color) = _entryStyle(entry);

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatTime(entry.timestamp),
                      style: BreachTheme.mono(
                        fontSize: 11,
                        color: BreachTheme.textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(icon, size: 14, color: color),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.message,
                        style: const TextStyle(
                          fontSize: 13,
                          color: BreachTheme.textPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
