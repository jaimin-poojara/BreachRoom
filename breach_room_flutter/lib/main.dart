// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client.dart';
import 'core/theme.dart';
import 'providers/breach_room_provider.dart';
import 'screens/debrief_screen.dart';
import 'screens/home_screen.dart';
import 'screens/host_war_room_screen.dart';
import 'screens/lobby_screen.dart';
import 'screens/player_console_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(
    const ProviderScope(
      child: BreachRoomApp(),
    ),
  );
}

/// Root BreachRoom widget routing declaratively from live Riverpod state.
class BreachRoomApp extends ConsumerWidget {
  const BreachRoomApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(breachRoomProvider);
    final snapshot = state.snapshot;

    final Widget activeScreen;
    if (state.mode == SessionMode.home || snapshot == null) {
      activeScreen = const HomeScreen(key: ValueKey('screen-home'));
    } else if (snapshot.room.status == 'waiting') {
      activeScreen = const LobbyScreen(key: ValueKey('screen-lobby'));
    } else if (snapshot.room.status == 'live') {
      activeScreen = state.mode == SessionMode.host
          ? const HostWarRoomScreen(key: ValueKey('screen-war-room'))
          : const PlayerConsoleScreen(key: ValueKey('screen-player'));
    } else {
      activeScreen = const DebriefScreen(key: ValueKey('screen-debrief'));
    }

    return MaterialApp(
      title: 'BreachRoom • Live SOC Command',
      debugShowCheckedModeBanner: false,
      theme: BreachTheme.darkTheme(),
      home: Builder(
        builder: (ctx) {
          final reduced = BreachMotion.reduced(ctx);
          return AnimatedSwitcher(
            duration: BreachMotion.duration(
              ctx,
              const Duration(milliseconds: 280),
            ),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              if (reduced) return child;
              final offsetAnimation = Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: offsetAnimation,
                  child: child,
                ),
              );
            },
            child: activeScreen,
          );
        },
      ),
    );
  }
}
