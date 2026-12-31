// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../providers/breach_room_provider.dart';
import '../widgets/cyber_widgets.dart';
import '../widgets/hero_simulation_preview.dart';

/// Competition-grade BreachRoom landing page:
/// - Responsive top navigation
/// - Asymmetrical Hero with 3D Interactive Network Preview
/// - Visual progression "How It Works" story (01–03)
/// - Interactive 4-role Tactical Exploration Panel
/// - Focused Join War-Room Modal (auto-opens when QR `?code=` is present)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();
  final _howItWorksKey = GlobalKey();
  final _rolesKey = GlobalKey();
  final _aboutKey = GlobalKey();

  String _activeSection = 'top';
  String _selectedRoleKey = 'forensics';
  bool _openedPrefilledModal = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _openedPrefilledModal) return;
      final prefilled = ref.read(breachRoomProvider).prefilledCode;
      if (prefilled != null && prefilled.length == 6) {
        _openedPrefilledModal = true;
        _openJoinModal(initialCode: prefilled);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollTo(GlobalKey key, String sectionId) async {
    setState(() => _activeSection = sectionId);
    final targetContext = key.currentContext;
    if (targetContext != null) {
      await Scrollable.ensureVisible(
        targetContext,
        duration: BreachMotion.duration(
          context,
          const Duration(milliseconds: 420),
        ),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openJoinModal({String? initialCode}) async {
    ref.read(breachRoomProvider.notifier).clearMessages();
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => _JoinWarRoomDialog(
        initialCode: initialCode ?? ref.read(breachRoomProvider).prefilledCode,
      ),
    );
  }

  void _openMobileNavSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: BreachTheme.secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: BreachTheme.borderStrong),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'BREACHROOM NAVIGATION',
                  style: BreachTheme.mono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: BreachTheme.cyan,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.route_rounded,
                    color: BreachTheme.cyan,
                  ),
                  title: const Text('How It Works'),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _scrollTo(_howItWorksKey, 'how');
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.shield_rounded,
                    color: BreachTheme.emerald,
                  ),
                  title: const Text('SOC Roles'),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _scrollTo(_rolesKey, 'roles');
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.info_outline_rounded,
                    color: BreachTheme.amber,
                  ),
                  title: const Text('About'),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _scrollTo(_aboutKey, 'about');
                  },
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetCtx);
                    _openJoinModal();
                  },
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('JOIN WAR-ROOM'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(breachRoomProvider);
    final controller = ref.read(breachRoomProvider.notifier);

    return Scaffold(
      body: TacticalBackdrop(
        showGrid: true,
        child: SafeArea(
          child: Column(
            children: [
              _TopNavBar(
                activeSection: _activeSection,
                onHowItWorks: () => _scrollTo(_howItWorksKey, 'how'),
                onRoles: () => _scrollTo(_rolesKey, 'roles'),
                onAbout: () => _scrollTo(_aboutKey, 'about'),
                onJoinTap: () => _openJoinModal(),
                onMobileMenu: _openMobileNavSheet,
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TacticalMessageBanner(
                            errorMessage: state.errorMessage,
                            infoMessage: state.infoMessage,
                            onDismiss: controller.clearMessages,
                          ),
                          _HeroSection(
                            isLoading: state.isLoading,
                            onHostTap: controller.createRoom,
                            onJoinTap: () => _openJoinModal(),
                          ),
                          const SizedBox(height: 64),
                          Container(
                            key: _howItWorksKey,
                            child: const _HowItWorksStorySection(),
                          ),
                          const SizedBox(height: 64),
                          Container(
                            key: _rolesKey,
                            child: _InteractiveRoleExplorerSection(
                              selectedRoleKey: _selectedRoleKey,
                              onSelectRole: (key) =>
                                  setState(() => _selectedRoleKey = key),
                            ),
                          ),
                          const SizedBox(height: 64),
                          Container(
                            key: _aboutKey,
                            child: _AboutAndClosingCta(
                              isLoading: state.isLoading,
                              onHostTap: controller.createRoom,
                              onJoinTap: () => _openJoinModal(),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopNavBar extends StatelessWidget {
  final String activeSection;
  final VoidCallback onHowItWorks;
  final VoidCallback onRoles;
  final VoidCallback onAbout;
  final VoidCallback onJoinTap;
  final VoidCallback onMobileMenu;

  const _TopNavBar({
    required this.activeSection,
    required this.onHowItWorks,
    required this.onRoles,
    required this.onAbout,
    required this.onJoinTap,
    required this.onMobileMenu,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showFullNav = width >= 780;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: BreachTheme.secondaryBackground,
        border: Border(
          bottom: BorderSide(color: BreachTheme.border),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BreachTheme.cyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: BreachTheme.cyan.withValues(alpha: 0.45),
                  ),
                ),
                child: const Icon(
                  Icons.shield_moon_rounded,
                  color: BreachTheme.cyan,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'BREACHROOM',
                style: BreachTheme.mono(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 10),
              if (width >= 520)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: BreachTheme.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: BreachTheme.border),
                  ),
                  child: Text(
                    'SOC SIMULATION',
                    style: BreachTheme.mono(
                      fontSize: 9.5,
                      color: BreachTheme.textSecondary,
                    ),
                  ),
                ),
              const Spacer(),
              if (showFullNav) ...[
                _NavAnchorLink(
                  label: 'How It Works',
                  active: activeSection == 'how',
                  onPressed: onHowItWorks,
                ),
                _NavAnchorLink(
                  label: 'SOC Roles',
                  active: activeSection == 'roles',
                  onPressed: onRoles,
                ),
                _NavAnchorLink(
                  label: 'About',
                  active: activeSection == 'about',
                  onPressed: onAbout,
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: onJoinTap,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    side: BorderSide(
                      color: BreachTheme.cyan.withValues(alpha: 0.6),
                    ),
                    foregroundColor: BreachTheme.cyan,
                  ),
                  child: const Text('Join Room'),
                ),
              ] else
                IconButton(
                  onPressed: onMobileMenu,
                  tooltip: 'Open navigation menu',
                  icon: const Icon(Icons.menu_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavAnchorLink extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onPressed;

  const _NavAnchorLink({
    required this.label,
    required this.active,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: active ? BreachTheme.cyan : BreachTheme.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 2),
          AnimatedContainer(
            duration: BreachMotion.duration(
              context,
              const Duration(milliseconds: 180),
            ),
            height: 2,
            width: active ? 22 : 0,
            decoration: BoxDecoration(
              color: BreachTheme.cyan,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onHostTap;
  final VoidCallback onJoinTap;

  const _HeroSection({
    required this.isLoading,
    required this.onHostTap,
    required this.onJoinTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 920;
        final copy = _HeroCopyColumn(
          isWide: isWide,
          isLoading: isLoading,
          onHostTap: onHostTap,
          onJoinTap: onJoinTap,
        );
        const preview = HeroSimulationPreview();

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 6, child: copy),
              const SizedBox(width: 32),
              const Expanded(flex: 5, child: preview),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            copy,
            const SizedBox(height: 28),
            preview,
          ],
        );
      },
    );
  }
}

class _HeroCopyColumn extends StatelessWidget {
  final bool isWide;
  final bool isLoading;
  final VoidCallback onHostTap;
  final VoidCallback onJoinTap;

  const _HeroCopyColumn({
    required this.isWide,
    required this.isLoading,
    required this.onHostTap,
    required this.onJoinTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: BreachTheme.cyan.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: BreachTheme.cyan.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            'TACTICAL MULTIPLAYER CYBER DEFENCE • TRACK 01',
            style: BreachTheme.mono(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: BreachTheme.cyan,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'THE NETWORK IS UNDER ATTACK.\nYOUR TEAM IS THE DEFENCE.',
          style: BreachTheme.heading(
            fontSize: isWide ? 44 : 30,
            fontWeight: FontWeight.w700,
            height: 1.08,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Enter a shared cyber war-room. Take command of a specialist SOC role. Coordinate your response and defend your network against three evolving cyberattack waves.',
          style: TextStyle(
            fontSize: 16,
            height: 1.58,
            color: BreachTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            TacticalPressWrapper(
              enabled: !isLoading,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : onHostTap,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                ),
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.desktop_windows_rounded),
                label: Text(isLoading ? 'CREATING ROOM...' : 'HOST WAR-ROOM'),
              ),
            ),
            TacticalPressWrapper(
              child: OutlinedButton.icon(
                onPressed: onJoinTap,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  side: const BorderSide(color: BreachTheme.borderStrong),
                  foregroundColor: BreachTheme.textPrimary,
                ),
                icon: const Icon(
                  Icons.login_rounded,
                  color: BreachTheme.cyan,
                ),
                label: const Text('JOIN WAR-ROOM'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 20,
          runSpacing: 10,
          children: const [
            _ProductIndicator(
              label: '2–8 RESPONDERS',
              sub: 'Code or QR join',
            ),
            _ProductIndicator(
              label: '4 SOC ROLES',
              sub: 'Asymmetric actions',
            ),
            _ProductIndicator(
              label: '3 ATTACK WAVES',
              sub: 'Real-time Serverpod sync',
            ),
          ],
        ),
      ],
    );
  }
}

class _ProductIndicator extends StatelessWidget {
  final String label;
  final String sub;

  const _ProductIndicator({
    required this.label,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 3,
          height: 26,
          decoration: BoxDecoration(
            color: BreachTheme.cyan.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 9),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: BreachTheme.mono(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: BreachTheme.textPrimary,
              ),
            ),
            Text(
              sub,
              style: const TextStyle(
                fontSize: 11.5,
                color: BreachTheme.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Section 05: Visual progression story without generic identical card grids.
class _HowItWorksStorySection extends StatelessWidget {
  const _HowItWorksStorySection();

  static const _steps = [
    (
      '01',
      'ENTER THE WAR-ROOM',
      'Create a shared war-room on a presenter display or join from any phone using its 6-character code or QR link.',
      BreachTheme.cyan,
    ),
    (
      '02',
      'TAKE YOUR SPECIALIST POSITION',
      'Become a Log Forensics specialist, Firewall Operator, Patch Engineer or Incident Commander with balanced assignment.',
      BreachTheme.emerald,
    ),
    (
      '03',
      'DEFEND TOGETHER',
      'Coordinate prerequisite actions against three evolving attack waves while live telemetry updates across every device.',
      BreachTheme.amber,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      decoration: BoxDecoration(
        color: BreachTheme.secondaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BreachTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HOW IT WORKS',
            style: BreachTheme.mono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: BreachTheme.cyan,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Coordinated response in three stages',
            style: BreachTheme.heading(fontSize: 26),
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _steps.length; i++) ...[
                      Expanded(
                        child: _StoryStepNode(
                          number: _steps[i].$1,
                          title: _steps[i].$2,
                          body: _steps[i].$3,
                          color: _steps[i].$4,
                          showConnector: i < _steps.length - 1,
                        ),
                      ),
                      if (i < _steps.length - 1) const SizedBox(width: 22),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < _steps.length; i++) ...[
                    _StoryStepVertical(
                      number: _steps[i].$1,
                      title: _steps[i].$2,
                      body: _steps[i].$3,
                      color: _steps[i].$4,
                      isLast: i == _steps.length - 1,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StoryStepNode extends StatelessWidget {
  final String number;
  final String title;
  final String body;
  final Color color;
  final bool showConnector;

  const _StoryStepNode({
    required this.number,
    required this.title,
    required this.body,
    required this.color,
    required this.showConnector,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              number,
              style: BreachTheme.mono(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 1.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.7),
                      showConnector
                          ? BreachTheme.borderStrong
                          : Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: BreachTheme.heading(fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: const TextStyle(
            fontSize: 13.5,
            color: BreachTheme.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _StoryStepVertical extends StatelessWidget {
  final String number;
  final String title;
  final String body;
  final Color color;
  final bool isLast;

  const _StoryStepVertical({
    required this.number,
    required this.title,
    required this.body,
    required this.color,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Text(
                number,
                style: BreachTheme.mono(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    color: BreachTheme.borderStrong,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: BreachTheme.heading(fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: BreachTheme.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section 06: Interactive Tactical Role Exploration Panel.
class _InteractiveRoleExplorerSection extends StatelessWidget {
  final String selectedRoleKey;
  final ValueChanged<String> onSelectRole;

  const _InteractiveRoleExplorerSection({
    required this.selectedRoleKey,
    required this.onSelectRole,
  });

  @override
  Widget build(BuildContext context) {
    final selected = SocRoleMeta.of(selectedRoleKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FOUR SPECIALIST ROLES',
          style: BreachTheme.mono(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: BreachTheme.cyan,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Asymmetric command responsibilities',
          style: BreachTheme.heading(fontSize: 26),
        ),
        const SizedBox(height: 6),
        const Text(
          'Explore each SOC discipline below. When responders join a room, Serverpod automatically assigns balanced roles across the squad.',
          style: TextStyle(color: BreachTheme.textSecondary),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossCount = constraints.maxWidth >= 780 ? 4 : 2;
            const spacing = 10.0;
            final tabWidth =
                (constraints.maxWidth - (spacing * (crossCount - 1))) /
                crossCount;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: SocRoleMeta.playableOrder.map((roleKey) {
                final meta = SocRoleMeta.of(roleKey);
                final isSelected = roleKey == selectedRoleKey;
                return SizedBox(
                  width: tabWidth,
                  child: InkWell(
                    onTap: () => onSelectRole(roleKey),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: BreachMotion.duration(
                        context,
                        const Duration(milliseconds: 180),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? meta.color.withValues(alpha: 0.14)
                            : BreachTheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? meta.color : BreachTheme.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            meta.icon,
                            size: 18,
                            color: isSelected
                                ? meta.color
                                : BreachTheme.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              meta.title.toUpperCase(),
                              overflow: TextOverflow.ellipsis,
                              style: BreachTheme.mono(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? meta.color
                                    : BreachTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: BreachMotion.duration(
            context,
            const Duration(milliseconds: 220),
          ),
          child: Container(
            key: ValueKey(selected.code),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: BreachTheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected.color.withValues(alpha: 0.55),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                final overview = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SocRoleBadge(role: selected.code),
                    const SizedBox(height: 14),
                    Text(
                      selected.title,
                      style: BreachTheme.heading(
                        fontSize: 24,
                        color: selected.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      selected.mission,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: BreachTheme.textPrimary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      selected.coordinationNote,
                      style: const TextStyle(
                        fontSize: 13,
                        color: BreachTheme.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                );

                final capabilities = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CapabilityDetailBlock(
                      label: 'WHAT THIS ROLE INSPECTS',
                      content: selected.inspects,
                      color: selected.color,
                      icon: Icons.visibility_rounded,
                    ),
                    const SizedBox(height: 12),
                    _CapabilityDetailBlock(
                      label: 'DEFENSIVE CONTROLS OPERATED',
                      content: selected.controls,
                      color: selected.color,
                      icon: Icons.bolt_rounded,
                    ),
                  ],
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: overview),
                      const SizedBox(width: 24),
                      Expanded(flex: 6, child: capabilities),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    overview,
                    const SizedBox(height: 18),
                    capabilities,
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CapabilityDetailBlock extends StatelessWidget {
  final String label;
  final String content;
  final Color color;
  final IconData icon;

  const _CapabilityDetailBlock({
    required this.label,
    required this.content,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BreachTheme.secondaryBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BreachTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: BreachTheme.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 13,
                    color: BreachTheme.textSecondary,
                    height: 1.45,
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

class _AboutAndClosingCta extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onHostTap;
  final VoidCallback onJoinTap;

  const _AboutAndClosingCta({
    required this.isLoading,
    required this.onHostTap,
    required this.onJoinTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BreachTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: BreachTheme.cyan.withValues(alpha: 0.35),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 16,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BUILT FOR LIVE MULTIPLAYER COORDINATION',
                  style: BreachTheme.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: BreachTheme.cyan,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ready to launch a live War-Room?',
                  style: BreachTheme.heading(fontSize: 22),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Powered by Serverpod 4 real-time streams and PostgreSQL state persistence. Open the War-Room on your presenter screen and invite responders via room code or QR.',
                  style: TextStyle(
                    color: BreachTheme.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: isLoading ? null : onHostTap,
                icon: const Icon(Icons.desktop_windows_rounded),
                label: const Text('HOST WAR-ROOM'),
              ),
              OutlinedButton.icon(
                onPressed: onJoinTap,
                icon: const Icon(Icons.login_rounded),
                label: const Text('JOIN WAR-ROOM'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Focused modal dialog handling room joining cleanly without duplicating forms.
class _JoinWarRoomDialog extends ConsumerStatefulWidget {
  final String? initialCode;

  const _JoinWarRoomDialog({this.initialCode});

  @override
  ConsumerState<_JoinWarRoomDialog> createState() => _JoinWarRoomDialogState();
}

class _JoinWarRoomDialogState extends ConsumerState<_JoinWarRoomDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  final _nicknameController = TextEditingController();
  String _currentCode = '';

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCode ?? '';
    _codeController = TextEditingController(text: initial);
    _currentCode = initial;
    _codeController.addListener(() {
      if (mounted && _currentCode != _codeController.text) {
        setState(() => _currentCode = _codeController.text);
      }
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(breachRoomProvider.notifier)
        .joinRoom(
          rawCode: _codeController.text,
          rawNickname: _nicknameController.text,
        );
    if (!mounted) return;
    final current = ref.read(breachRoomProvider);
    if (current.mode == SessionMode.player && current.snapshot != null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(breachRoomProvider);
    final controller = ref.read(breachRoomProvider.notifier);

    return Dialog(
      backgroundColor: BreachTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: BreachTheme.borderStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: BreachTheme.cyan.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.login_rounded,
                        color: BreachTheme.cyan,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'JOIN WAR-ROOM',
                            style: BreachTheme.mono(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: BreachTheme.cyan,
                            ),
                          ),
                          const Text(
                            'Enter the 6-character code and your callsign',
                            style: TextStyle(
                              fontSize: 12,
                              color: BreachTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: state.isLoading
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close join dialog',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TacticalMessageBanner(
                  errorMessage: state.errorMessage,
                  onDismiss: controller.clearMessages,
                ),
                TextFormField(
                  controller: _codeController,
                  autofocus: widget.initialCode == null,
                  textCapitalization: TextCapitalization.characters,
                  style: BreachTheme.mono(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                  inputFormatters: [_UpperCaseRoomCodeFormatter()],
                  decoration: InputDecoration(
                    labelText: '6-Character Room Code',
                    hintText: 'e.g. A7K9QP',
                    prefixIcon: const Icon(Icons.tag_rounded),
                    suffixText: '${_currentCode.length}/6',
                    suffixStyle: BreachTheme.mono(
                      fontSize: 11,
                      color: _currentCode.length == 6
                          ? BreachTheme.emerald
                          : BreachTheme.textMuted,
                    ),
                  ),
                  validator: (value) {
                    final extracted = extractRoomCodeFromInput(value ?? '');
                    if (extracted == null || extracted.length != 6) {
                      return 'Enter the 6-character room code';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nicknameController,
                  autofocus: widget.initialCode != null,
                  maxLength: 24,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Responder Callsign',
                    hintText: 'e.g. CipherNora',
                    prefixIcon: Icon(Icons.badge_outlined),
                    counterText: '',
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Enter a callsign to join the SOC team';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                TacticalPressWrapper(
                  enabled: !state.isLoading,
                  child: ElevatedButton.icon(
                    onPressed: state.isLoading ? null : _submit,
                    icon: state.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.bolt_rounded),
                    label: Text(
                      state.isLoading
                          ? 'CONNECTING TO ROOM...'
                          : 'JOIN COMMAND ROOM',
                    ),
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

class _UpperCaseRoomCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final extracted = extractRoomCodeFromInput(newValue.text) ?? '';
    return TextEditingValue(
      text: extracted,
      selection: TextSelection.collapsed(offset: extracted.length),
    );
  }
}
