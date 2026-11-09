import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/settings_page.dart';

void main() => runApp(const NovaApp());

class NovaApp extends StatefulWidget {
  const NovaApp({super.key});
  @override State<NovaApp> createState() => _NovaAppState();
}

class _NovaAppState extends State<NovaApp> {
  ThemeMode mode = ThemeMode.dark;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nova UI',
      themeMode: mode,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      home: HomeScreen(onTheme: () => setState(() => mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark)),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: dark ? const Color(0xFF080A0F) : const Color(0xFFF5F7FB),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C5CFF), brightness: brightness),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: dark ? Colors.white : const Color(0xFF11131A),
        displayColor: dark ? Colors.white : const Color(0xFF11131A),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: dark ? const Color(0xFF11141C) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final VoidCallback onTheme;
  const HomeScreen({super.key, required this.onTheme});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  final pages = [DashboardPage(), ActivityPage(), InsightsPage(), ProfilePage(), SettingsPage(onTheme: onTheme)];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 760;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _Rail(index: index, onTap: (v) => setState(() => index = v)),
            Expanded(
              child: Column(
                children: [
                  _TopBar(onTheme: widget.onTheme),
                  Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 280), child: pages[index])),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bolt_rounded), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onTheme;
  const _TopBar({required this.onTheme});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
    child: Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Good evening, Yasin', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)),
        SizedBox(height: 3),
        Text('Your space', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      ])),
      IconButton(onPressed: onTheme, icon: const Icon(Icons.brightness_6_outlined)),
      const SizedBox(width: 6),
      const CircleAvatar(radius: 20, child: Icon(Icons.person_rounded)),
    ]),
  );
}

class _Rail extends StatelessWidget {
  final int index; final ValueChanged<int> onTap;
  const _Rail({required this.index, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    width: 92,
    margin: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(28)),
    child: Column(children: [
      const SizedBox(height: 24),
      Container(width: 44, height: 44, decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF8B6CFF), Color(0xFF5B8CFF)]),
        borderRadius: BorderRadius.circular(15),
      ), child: const Icon(Icons.auto_awesome_rounded, color: Colors.white)),
      const SizedBox(height: 40),
      ...[Icons.grid_view_rounded, Icons.bolt_rounded, Icons.insights_rounded, Icons.person_outline_rounded, Icons.settings_outlined]
        .asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: IconButton(
            onPressed: () => onTap(e.key),
            icon: Icon(e.value),
            style: IconButton.styleFrom(
              backgroundColor: index == e.key ? Theme.of(context).colorScheme.primary.withOpacity(.16) : Colors.transparent,
              foregroundColor: index == e.key ? Theme.of(context).colorScheme.primary : null,
              minimumSize: const Size(52, 52),
            ),
          ),
        )),
    ]),
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF6D52FF), Color(0xFF8B5CF6), Color(0xFF3B82F6)]),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(Icons.auto_awesome_rounded, color: Colors.white), SizedBox(width: 8), Text('NOVA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 2))]),
            SizedBox(height: 28),
            Text('Build a better\ndigital life.', style: TextStyle(color: Colors.white, fontSize: 34, height: 1.05, fontWeight: FontWeight.w800)),
            SizedBox(height: 12),
            Text('One calm, intelligent space for everything that matters.', style: TextStyle(color: Colors.white70, fontSize: 15)),
          ]),
        ),
        const SizedBox(height: 18),
        const Row(children: [
          Expanded(child: _Stat(icon: Icons.trending_up_rounded, value: '82%', label: 'Progress')),
          SizedBox(width: 14),
          Expanded(child: _Stat(icon: Icons.timer_outlined, value: '6.4h', label: 'Focused')),
        ]),
        const SizedBox(height: 24),
        const Text('Quick actions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        const Wrap(spacing: 12, runSpacing: 12, children: [
          _Action(icon: Icons.add_rounded, title: 'Create', subtitle: 'Start something new'),
          _Action(icon: Icons.check_circle_outline_rounded, title: 'Tasks', subtitle: 'Stay on track'),
          _Action(icon: Icons.insights_rounded, title: 'Insights', subtitle: 'See your momentum'),
          _Action(icon: Icons.bookmark_border_rounded, title: 'Saved', subtitle: 'Your collection'),
        ]),
        const SizedBox(height: 28),
        const Text('Today', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        const _Timeline(),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon; final String value, label;
  const _Stat({required this.icon, required this.value, required this.label});
  @override Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(18),
    child: Row(children: [
      CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(.12), child: Icon(icon, color: Theme.of(context).colorScheme.primary)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ]),
    ]),
  ));
}

class _Action extends StatelessWidget {
  final IconData icon; final String title, subtitle;
  const _Action({required this.icon, required this.title, required this.subtitle});
  @override Widget build(BuildContext context) => SizedBox(width: 210, child: Card(child: InkWell(
    borderRadius: BorderRadius.circular(24),
    onTap: () {},
    child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 24),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: Colors.grey)),
    ])),
  )));
}

class _Timeline extends StatelessWidget {
  const _Timeline();
  @override Widget build(BuildContext context) => Card(child: Column(children: const [
    _Event(time: '09:30', title: 'Deep work session', detail: 'Completed • 1h 42m', icon: Icons.check_rounded),
    Divider(height: 1),
    _Event(time: '13:00', title: 'Design review', detail: 'Upcoming • 45m', icon: Icons.schedule_rounded),
    Divider(height: 1),
    _Event(time: '18:30', title: 'Daily reflection', detail: 'Planned • 15m', icon: Icons.self_improvement_rounded),
  ]));
}

class _Event extends StatelessWidget {
  final String time, title, detail; final IconData icon;
  const _Event({required this.time, required this.title, required this.detail, required this.icon});
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(18), child: Row(children: [
    SizedBox(width: 48, child: Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w700))),
    CircleAvatar(radius: 19, backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(.12), child: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary)),
    const SizedBox(width: 14),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text(detail, style: const TextStyle(color: Colors.grey, fontSize: 12))])),
  ]));
}

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});
  @override Widget build(BuildContext context) => const _SimplePage(icon: Icons.bolt_rounded, title: 'Activity', text: 'Your recent actions and momentum will live here.');
}
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});
  @override Widget build(BuildContext context) => const _SimplePage(icon: Icons.insights_rounded, title: 'Insights', text: 'Patterns, trends and useful intelligence at a glance.');
}
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override Widget build(BuildContext context) => const _SimplePage(icon: Icons.person_outline_rounded, title: 'Profile', text: 'Personalize your Nova experience.');
}
class _SimplePage extends StatelessWidget {
  final IconData icon; final String title, text;
  const _SimplePage({required this.icon, required this.title, required this.text});
  @override Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      CircleAvatar(radius: 38, child: Icon(icon, size: 34)),
      const SizedBox(height: 22),
      Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 15)),
    ]),
  ));
}
