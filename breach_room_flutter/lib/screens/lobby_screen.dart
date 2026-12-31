import 'package:breach_room_client/breach_room_client.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/theme.dart';
import '../providers/breach_room_provider.dart';
import '../widgets/cyber_widgets.dart';

/// Shared Lobby showing the large join code, QR code, real-time responder
/// roster with assigned SOC roles, role coverage matrix, and Host launch bar.
class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({super.key});

  String _qrPayload(String code) {
    if (kIsWeb && Uri.base.hasAuthority) {
      return Uri(
        scheme: Uri.base.scheme,
        host: Uri.base.host,
        port: Uri.base.hasPort ? Uri.base.port : null,
        path: '/',
        queryParameters: {'code': code},
      ).toString();
    }
    return code;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final participants = snapshot.participants;
    final isHost = state.mode == SessionMode.host;
    final me = state.participant;

    return Scaffold(
      body: TacticalBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(
                      room.code,
                      state.streamState,
                      isHost,
                      controller,
                    ),
                    const SizedBox(height: 16),
                    TacticalMessageBanner(
                      errorMessage: state.errorMessage,
                      infoMessage: state.infoMessage,
                      onDismiss: controller.clearMessages,
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 780;
                        final codePanel = _JoinCodeQrPanel(
                          code: room.code,
                          qrData: _qrPayload(room.code),
                        );
                        final rosterPanel = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _ResponderRosterPanel(
                              participants: participants,
                              myParticipantId: me?.id,
                            ),
                            const SizedBox(height: 16),
                            _RoleCoveragePanel(participants: participants),
                          ],
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: codePanel),
                              const SizedBox(width: 20),
                              Expanded(flex: 6, child: rosterPanel),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            if (me != null) ...[
                              _PlayerRoleBriefing(participant: me),
                              const SizedBox(height: 16),
                            ],
                            codePanel,
                            const SizedBox(height: 16),
                            rosterPanel,
                          ],
                        );
                      },
                    ),
                    if (me != null &&
                        MediaQuery.sizeOf(context).width >= 780) ...[
                      const SizedBox(height: 18),
                      _PlayerRoleBriefing(participant: me),
                    ],
                    const SizedBox(height: 20),
                    if (isHost)
                      _HostLaunchBar(
                        participantCount: participants.length,
                        isLoading: state.isLoading,
                        onLaunch: controller.startSimulation,
                        onEndRoom: () => controller.endRoom(returnToHome: true),
                      )
                    else
                      _PlayerWaitingBar(
                        onLeave: () => controller.leaveToHome(),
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

  Widget _buildTopBar(
    String code,
    StreamConnectionState streamState,
    bool isHost,
    BreachRoomController controller,
  ) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: BreachTheme.cyan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: BreachTheme.cyan.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                Icons.radar_rounded,
                color: BreachTheme.cyan,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHost
                      ? 'WAR-ROOM STAGING LOBBY'
                      : 'RESPONDER BRIEFING LOBBY',
                  style: BreachTheme.mono(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BreachTheme.textPrimary,
                  ),
                ),
                Text(
                  isHost
                      ? 'HOST COMMAND CONSOLE • ROOM $code'
                      : 'CONNECTED TO ROOM $code',
                  style: BreachTheme.mono(
                    fontSize: 10.5,
                    color: BreachTheme.cyan,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreamSyncChip(streamState: streamState),
            if (!isHost) ...[
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => controller.leaveToHome(),
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: const Text('Leave'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _JoinCodeQrPanel extends StatelessWidget {
  final String code;
  final String qrData;

  const _JoinCodeQrPanel({
    required this.code,
    required this.qrData,
  });

  @override
  Widget build(BuildContext context) {
    return CyberPanel(
      borderColor: BreachTheme.cyan.withValues(alpha: 0.5),
      glowColor: BreachTheme.cyan,
      child: Column(
        children: [
          Text(
            'ROOM ACCESS CODE',
            style: BreachTheme.mono(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: BreachTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          SelectableText(
            code,
            style: BreachTheme.mono(
              fontSize: 44,
              fontWeight: FontWeight.w800,
              color: BreachTheme.cyan,
              letterSpacing: 8,
            ),
          ),
          const SizedBox(height: 10),
          TacticalPressWrapper(
            child: OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) {
                  showBreachToast(
                    context,
                    'Copied room code $code to clipboard.',
                    icon: Icons.copy_rounded,
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: BreachTheme.cyan.withValues(alpha: 0.55),
                ),
                foregroundColor: BreachTheme.cyan,
              ),
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('COPY CODE'),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: BreachTheme.cyan.withValues(alpha: 0.16),
                  blurRadius: 18,
                ),
              ],
            ),
            child: QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 188,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Scan QR on any phone to join room $code automatically',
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

class _ResponderRosterPanel extends StatelessWidget {
  final List<Participant> participants;
  final int? myParticipantId;

  const _ResponderRosterPanel({
    required this.participants,
    required this.myParticipantId,
  });

  @override
  Widget build(BuildContext context) {
    return CyberPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_rounded, color: BreachTheme.emerald),
              const SizedBox(width: 8),
              Text(
                'SOC RESPONDER ROSTER',
                style: BreachTheme.mono(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: BreachTheme.emerald,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: BreachTheme.secondaryBackground,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: BreachTheme.border),
                ),
                child: Text(
                  '${participants.length} / 8 JOINED',
                  style: BreachTheme.mono(
                    fontSize: 11,
                    color: BreachTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: BreachMotion.duration(
              context,
              const Duration(milliseconds: 220),
            ),
            child: participants.isEmpty
                ? Container(
                    key: const ValueKey('empty-roster'),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: BreachTheme.secondaryBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: BreachTheme.border),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 36,
                          color: BreachTheme.textMuted,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Awaiting First SOC Responder',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: BreachTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Ask players in the room to enter the 6-character code or scan the QR code on their phones.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: BreachTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    key: ValueKey('roster-${participants.length}'),
                    children: participants.map((p) {
                      final isMe = p.id != null && p.id == myParticipantId;
                      final roleMeta = SocRoleMeta.of(p.role);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: BreachTheme.secondaryBackground,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isMe
                                ? BreachTheme.cyan.withValues(alpha: 0.72)
                                : BreachTheme.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: roleMeta.color.withValues(
                                alpha: 0.2,
                              ),
                              child: Text(
                                p.nickname.isNotEmpty
                                    ? p.nickname[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: roleMeta.color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      p.nickname,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  if (isMe) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: BreachTheme.cyan.withValues(
                                          alpha: 0.16,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'YOU',
                                        style: BreachTheme.mono(
                                          fontSize: 10,
                                          color: BreachTheme.cyan,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SocRoleBadge(role: p.role, compact: true),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RoleCoveragePanel extends StatelessWidget {
  final List<Participant> participants;

  const _RoleCoveragePanel({required this.participants});

  @override
  Widget build(BuildContext context) {
    final assigned = participants.map((p) => p.role).toSet();
    return CyberPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'SPECIALIST ROLE COVERAGE',
                style: BreachTheme.mono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: BreachTheme.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '${assigned.length}/4 COVERED',
                style: BreachTheme.mono(
                  fontSize: 11,
                  color: assigned.length == 4
                      ? BreachTheme.emerald
                      : BreachTheme.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SocRoleMeta.playableOrder.map((roleKey) {
              final meta = SocRoleMeta.of(roleKey);
              final isCovered = assigned.contains(roleKey);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isCovered
                      ? meta.color.withValues(alpha: 0.14)
                      : BreachTheme.secondaryBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCovered
                        ? meta.color.withValues(alpha: 0.55)
                        : BreachTheme.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCovered
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 14,
                      color: isCovered ? meta.color : BreachTheme.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      meta.shortLabel,
                      style: BreachTheme.mono(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isCovered ? meta.color : BreachTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _PlayerRoleBriefing extends StatelessWidget {
  final Participant participant;

  const _PlayerRoleBriefing({required this.participant});

  @override
  Widget build(BuildContext context) {
    final meta = SocRoleMeta.of(participant.role);
    return CyberPanel(
      borderColor: meta.color.withValues(alpha: 0.65),
      glowColor: meta.color,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: meta.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(meta.icon, color: meta.color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ASSIGNED SPECIALTY • ${participant.nickname.toUpperCase()}',
                  style: BreachTheme.mono(
                    fontSize: 11,
                    color: BreachTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta.title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: meta.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta.mission,
                  style: const TextStyle(
                    color: BreachTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${meta.capabilityLabel}: ${meta.controls}',
                  style: BreachTheme.mono(
                    fontSize: 11,
                    color: meta.color,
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

class _HostLaunchBar extends StatelessWidget {
  final int participantCount;
  final bool isLoading;
  final VoidCallback onLaunch;
  final VoidCallback onEndRoom;

  const _HostLaunchBar({
    required this.participantCount,
    required this.isLoading,
    required this.onLaunch,
    required this.onEndRoom,
  });

  @override
  Widget build(BuildContext context) {
    final canLaunch = participantCount > 0 && !isLoading;
    return CyberPanel(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      borderColor: canLaunch
          ? BreachTheme.emerald.withValues(alpha: 0.55)
          : BreachTheme.border,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        runSpacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                participantCount == 0
                    ? 'Waiting for at least 1 responder before launching'
                    : '$participantCount responder(s) ready for Wave 1: DDoS Defense',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                participantCount < 4
                    ? 'Demo-safe scaling active: unassigned SOC roles can be covered by online players.'
                    : 'Full 4-role SOC squad active with strict cross-role coordination.',
                style: const TextStyle(
                  color: BreachTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: isLoading ? null : onEndRoom,
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('END ROOM'),
              ),
              TacticalPressWrapper(
                enabled: canLaunch,
                child: ElevatedButton.icon(
                  onPressed: canLaunch ? onLaunch : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BreachTheme.emerald,
                    foregroundColor: const Color(0xFF03150D),
                  ),
                  icon: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow_rounded),
                  label: const Text('LAUNCH SIMULATION'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlayerWaitingBar extends StatelessWidget {
  final VoidCallback onLeave;

  const _PlayerWaitingBar({required this.onLeave});

  @override
  Widget build(BuildContext context) {
    return CyberPanel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: BreachTheme.cyan,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Connected to Command Room. Simulation starts automatically on your phone when Host launches Wave 1.',
              style: TextStyle(color: BreachTheme.textSecondary),
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: onLeave,
            child: const Text('LEAVE'),
          ),
        ],
      ),
    );
  }
}
