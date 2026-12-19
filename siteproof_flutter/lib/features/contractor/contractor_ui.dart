// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'contractor_repository.dart';

const navy = Color(0xFF142A3B);
const yellow = Color(0xFFF4B444);
const green = Color(0xFF16704F);
const red = Color(0xFFAD352B);
const canvas = Color(0xFFF6F6F2);
const muted = Color(0xFF475569);
const line = Color(0xFFCFD6D7);
const white = Colors.white;

ThemeData contractorTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: navy).copyWith(
    primary: navy,
    onPrimary: white,
    secondary: yellow,
    onSecondary: navy,
    surface: white,
    onSurface: navy,
    error: const Color(0xFFB91C1C),
    outline: const Color(0xFF64748B),
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: canvas,
    useMaterial3: true,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: navy, displayColor: navy)
        .copyWith(
          headlineMedium: const TextStyle(
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: navy,
          ),
          titleLarge: const TextStyle(
            fontSize: 21,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: navy,
          ),
          bodyMedium: const TextStyle(fontSize: 15, height: 1.45, color: navy),
        ),
    cardTheme: CardThemeData(
      color: white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: line),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      iconColor: navy,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: green,
      linearTrackColor: line,
      linearMinHeight: 6,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: navy,
      contentTextStyle: TextStyle(color: white, fontSize: 15),
      actionTextColor: yellow,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    dividerTheme: const DividerThemeData(color: line, thickness: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: yellow,
        foregroundColor: navy,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF748188)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: navy, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      alignLabelWithHint: true,
    ),
  );
}

class ContractorPage extends StatelessWidget {
  const ContractorPage({
    super.key,
    required this.title,
    required this.children,
    this.isHome = false,
    this.onClose,
    this.actions = const [],
  });

  final String title;
  final List<Widget> children;
  final bool isHome;
  final VoidCallback? onClose;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      actions: actions,
      automaticallyImplyLeading: !isHome,
      leading: onClose == null ? null : BackButton(onPressed: onClose),
      title: isHome
          ? Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: yellow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.fact_check_outlined,
                    color: navy,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Text(title),
              ],
            )
          : Text(title),
    ),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.onTap, this.color = white});

  final Widget child;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: color == white ? line : color),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -.35,
    ),
  );
}

class MutedText extends StatelessWidget {
  const MutedText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: muted),
  );
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});

  @override
  Widget build(BuildContext context) => const Panel(
    color: Color(0xFFFFF4CA),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 19, color: navy),
        SizedBox(width: 9),
        Expanded(
          child: Text(
            'Demo data · Sample GPS results are simulated. New photos and locations stay in this app session.',
          ),
        ),
      ],
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  factory StatusBadge.review(EvidenceReview review) => switch (review) {
    EvidenceReview.pending => const StatusBadge(
      label: 'Pending review',
      icon: Icons.schedule,
      background: Color(0xFFFFF3C4),
      foreground: Color(0xFF713F12),
    ),
    EvidenceReview.approved => const StatusBadge(
      label: 'Approved',
      icon: Icons.check_circle_outline,
      background: Color(0xFFDCFCE7),
      foreground: Color(0xFF14532D),
    ),
    EvidenceReview.rejected => const StatusBadge(
      label: 'Rejected',
      icon: Icons.cancel_outlined,
      background: Color(0xFFFEE2E2),
      foreground: Color(0xFF991B1B),
    ),
  };

  factory StatusBadge.gps(GpsCheck check, {required bool demo}) =>
      switch (check) {
        GpsCheck.unverified => StatusBadge(
          label: 'Location unverified',
          icon: Icons.location_searching,
          background: const Color(0xFFFFF3C4),
          foreground: const Color(0xFF713F12),
        ),
        GpsCheck.withinRadius => StatusBadge(
          label: demo ? 'Simulated · within radius' : 'GPS verified',
          icon: Icons.location_on_outlined,
          background: const Color(0xFFDCFCE7),
          foreground: const Color(0xFF14532D),
        ),
        GpsCheck.outsideRadius => StatusBadge(
          label: demo ? 'Simulated · outside radius' : 'Outside radius',
          icon: Icons.location_off_outlined,
          background: const Color(0xFFFEE2E2),
          foreground: const Color(0xFF991B1B),
        ),
      };

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(color: foreground, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

class ChecklistProgress extends StatelessWidget {
  const ChecklistProgress({super.key, required this.job});

  final ContractorJobSummary job;

  @override
  Widget build(BuildContext context) {
    final complete = job.completedCount;
    final total = job.totalCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$complete of $total tasks complete',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: job.completionFraction,
          minHeight: 8,
          borderRadius: BorderRadius.circular(6),
          color: const Color(0xFF15803D),
          backgroundColor: const Color(0xFFE2E8F0),
          semanticsLabel: 'Checklist completion',
        ),
      ],
    );
  }
}

class PageMessage extends StatelessWidget {
  const PageMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: navy),
        const SizedBox(height: 12),
        Heading(title),
        const SizedBox(height: 6),
        MutedText(message),
        if (action case final button?) ...[
          const SizedBox(height: 14),
          button,
        ],
      ],
    ),
  );
}

class FormFeedback extends StatelessWidget {
  const FormFeedback(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Panel(
      color: const Color(0xFFFEE2E2),
      child: Text(message, style: const TextStyle(color: Color(0xFF991B1B))),
    ),
  );
}

class SubmitLabel extends StatelessWidget {
  const SubmitLabel({super.key, required this.label, required this.saving});

  final String label;
  final bool saving;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (saving) ...[
        const SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 8),
      ],
      Flexible(child: Text(label)),
    ],
  );
}

class MissingJob extends StatelessWidget {
  const MissingJob({super.key});

  @override
  Widget build(BuildContext context) => const PageMessage(
    icon: Icons.error_outline,
    title: 'Job unavailable',
    message: 'Go back to your dashboard and reopen the job.',
  );
}

String formatMetres(double value) {
  final text = value == value.truncateToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$text m';
}

void showFeedback(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
