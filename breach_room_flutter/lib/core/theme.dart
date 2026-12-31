// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Consistent spacing scale for BreachRoom UI.
class BreachSpacing {
  BreachSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 64;
}

/// Reduced-motion helper honoring `MediaQuery.disableAnimationsOf(context)`.
class BreachMotion {
  BreachMotion._();

  static Duration duration(BuildContext context, Duration normal) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
  }

  static bool reduced(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }
}

/// Locked C+F Design System:
/// Professional SOC Command Center + Tactical Cyber Mission Interface.
class BreachTheme {
  BreachTheme._();

  static const Color background = Color(0xFF090B10);
  static const Color secondaryBackground = Color(0xFF10141D);
  static const Color surface = Color(0xFF151B26);
  static const Color elevatedSurface = Color(0xFF1A2432);
  static const Color surfaceElevated = elevatedSurface;

  static const Color border = Color(0xFF232E40);
  static const Color borderStrong = Color(0xFF33435C);

  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFFA1AAB8);
  static const Color textMuted = Color(0xFF687487);

  static const Color cyan = Color(0xFF00D9F5);
  static const Color emerald = Color(0xFF00D68F);
  static const Color amber = Color(0xFFFFB547);
  static const Color crimson = Color(0xFFFF4565);

  static ThemeData darkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    final interBase = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
    );

    final textTheme = interBase.copyWith(
      displayLarge: GoogleFonts.spaceGrotesk(
        textStyle: interBase.displayLarge,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.8,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        textStyle: interBase.displayMedium,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      headlineLarge: GoogleFonts.spaceGrotesk(
        textStyle: interBase.headlineLarge,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        textStyle: interBase.headlineMedium,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        textStyle: interBase.titleLarge,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleMedium: GoogleFonts.spaceGrotesk(
        textStyle: interBase.titleMedium,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: cyan,
        secondary: emerald,
        error: crimson,
        surface: surface,
        onPrimary: Color(0xFF041016),
        onSecondary: Color(0xFF03140D),
        onError: textPrimary,
        onSurface: textPrimary,
      ),
      textTheme: textTheme,
      dividerColor: border,
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: elevatedSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderStrong),
        ),
        textStyle: const TextStyle(
          color: textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: elevatedSurface,
        contentTextStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: borderStrong),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: secondaryBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: const TextStyle(
          color: textSecondary,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: const TextStyle(color: textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: cyan, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: crimson),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: crimson, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cyan,
          foregroundColor: const Color(0xFF041016),
          disabledBackgroundColor: border,
          disabledForegroundColor: textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  /// Display heading style using Space Grotesk.
  static TextStyle heading({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    Color color = textPrimary,
    double letterSpacing = -0.3,
    double? height,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Technical identifier, code, timestamp, and telemetry style using JetBrains Mono.
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
    Color color = textPrimary,
    double letterSpacing = 0.5,
    double? height,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static Color healthColor(int health) {
    if (health >= 70) return emerald;
    if (health >= 35) return amber;
    return crimson;
  }
}

/// Specialist role identity, telemetry scope, and defensive controls.
class SocRoleMeta {
  final String code;
  final String title;
  final String shortLabel;
  final String mission;
  final String capabilityLabel;
  final String inspects;
  final String controls;
  final String coordinationNote;
  final Color color;
  final IconData icon;

  const SocRoleMeta({
    required this.code,
    required this.title,
    required this.shortLabel,
    required this.mission,
    required this.capabilityLabel,
    required this.inspects,
    required this.controls,
    required this.coordinationNote,
    required this.color,
    required this.icon,
  });

  static const List<String> playableOrder = [
    'forensics',
    'firewall',
    'patch',
    'commander',
  ];

  static SocRoleMeta of(String role) {
    switch (role) {
      case 'forensics':
        return const SocRoleMeta(
          code: 'forensics',
          title: 'Log Forensics',
          shortLabel: 'FORENSICS',
          mission:
              'Investigate suspicious activity, trace intrusion vectors in logs, and isolate root attack indicators.',
          capabilityLabel: 'EVIDENCE & SIGNATURE TRIAGE',
          inspects:
              'SYN flood ASNs, SQL injection AST sinks, and JA4 proxy fingerprints',
          controls:
              'Isolates malicious indicators that unlock downstream Firewall, Patch, and Commander responses',
          coordinationNote:
              'Executes lead diagnostics first so teammates can act safely on verified signatures.',
          color: BreachTheme.cyan,
          icon: Icons.manage_search_rounded,
        );
      case 'firewall':
        return const SocRoleMeta(
          code: 'firewall',
          title: 'Firewall Ops',
          shortLabel: 'FIREWALL',
          mission:
              'Manage perimeter network filtering, ingress rate-limits, and outbound egress containment rules.',
          capabilityLabel: 'PERIMETER & EGRESS DEFENCE',
          inspects:
              'Gateway ingress saturation, database C2 port 4444 egress, and residential proxy bursts',
          controls:
              'Deploys BGP blackholes, severs C2 egress tunnels, and activates JA4 tarpit rules',
          coordinationNote:
              'Coordinates directly with Log Forensics indicators before enforcing perimeter drops.',
          color: BreachTheme.crimson,
          icon: Icons.security_rounded,
        );
      case 'patch':
        return const SocRoleMeta(
          code: 'patch',
          title: 'Patch Engineer',
          shortLabel: 'PATCH',
          mission:
              'Remediate vulnerable application code paths, sanitize database bindings, and harden exposed endpoints.',
          capabilityLabel: 'VULNERABILITY & CODE HARDENING',
          inspects:
              'Unparameterized SQL query sinks and legacy authentication bypass routes',
          controls:
              'Ships parameterized SQL hotfixes and deprecates vulnerable legacy auth endpoints',
          coordinationNote:
              'Applies targeted hotfixes once Log Forensics pinpoints the vulnerable API sink.',
          color: BreachTheme.emerald,
          icon: Icons.build_circle_outlined,
        );
      case 'commander':
        return const SocRoleMeta(
          code: 'commander',
          title: 'Incident Commander',
          shortLabel: 'COMMANDER',
          mission:
              'Coordinate incident response priorities, orchestrate failover routing, and enforce emergency auth lockdowns.',
          capabilityLabel: 'FAILOVER & INCIDENT COMMAND',
          inspects:
              'API burst saturation queues and privileged admin token hijack escalations',
          controls:
              'Routes burst traffic to failover PoPs, revokes active tokens, and enforces MFA locks',
          coordinationNote:
              'Maintains service continuity during DDoS surges and executes final auth containment.',
          color: BreachTheme.amber,
          icon: Icons.military_tech_rounded,
        );
      default:
        return const SocRoleMeta(
          code: 'system',
          title: 'SOC SIEM',
          shortLabel: 'SYSTEM',
          mission: 'Automated infrastructure telemetry',
          capabilityLabel: 'SIEM TELEMETRY',
          inspects: 'Global infrastructure health and wave transitions',
          controls: 'Wave escalations and system integrity scoring',
          coordinationNote:
              'Streams live updates across all connected room clients.',
          color: BreachTheme.textSecondary,
          icon: Icons.radar_rounded,
        );
    }
  }
}

/// Real simulation infrastructure entities exposed by `AttackEvent.targetNode`.
class NetworkNodeMeta {
  final String key;
  final String title;
  final String hostId;
  final String layerLabel;
  final IconData icon;

  const NetworkNodeMeta({
    required this.key,
    required this.title,
    required this.hostId,
    required this.layerLabel,
    required this.icon,
  });

  static const List<NetworkNodeMeta> all = [
    NetworkNodeMeta(
      key: 'gateway',
      title: 'Gateway & Perimeter',
      hostId: 'EDGE-GW-01',
      layerLabel: 'PERIMETER / WAF',
      icon: Icons.public_rounded,
    ),
    NetworkNodeMeta(
      key: 'api',
      title: 'API Mesh',
      hostId: 'API-CORE-02',
      layerLabel: 'APPLICATION TIER',
      icon: Icons.hub_rounded,
    ),
    NetworkNodeMeta(
      key: 'auth',
      title: 'Auth Cluster',
      hostId: 'IDP-AUTH-03',
      layerLabel: 'IDENTITY PLANE',
      icon: Icons.verified_user_rounded,
    ),
    NetworkNodeMeta(
      key: 'database',
      title: 'Core Database',
      hostId: 'PG-DATA-04',
      layerLabel: 'DATA VAULT',
      icon: Icons.storage_rounded,
    ),
  ];

  static NetworkNodeMeta of(String key) {
    return all.firstWhere(
      (n) => n.key == key,
      orElse: () => all.first,
    );
  }
}
