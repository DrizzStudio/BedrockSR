import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../models/seed_entry.dart';
import '../services/app_database.dart';
import '../services/seed_generator.dart';
import 'timer_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _seed = 'Generate a seed to begin';
  int _seedCount = 0;
  RunEntry? _pb;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final seeds = await AppDatabase.instance.getSeeds();
      final pb = await AppDatabase.instance.getPersonalBest();
      if (!mounted) return;
      setState(() {
        _seedCount = seeds.length;
        _pb = pb;
      });
    } catch (_) {
      // Database may be unavailable in tests or on first launch edge cases.
      if (!mounted) return;
      setState(() {
        _seedCount = 0;
        _pb = null;
      });
    }
  }

  String _format(int ms) {
    final d = Duration(milliseconds: ms);
    return '${d.inMinutes.toString().padLeft(2, '0')}:'
        '${(d.inSeconds % 60).toString().padLeft(2, '0')}.'
        '${(d.inMilliseconds % 1000).toString().padLeft(3, '0')}';
  }

  Future<void> _saveSeed() async {
    if (_seed == 'Generate a seed to begin') return;
    final messenger = ScaffoldMessenger.of(context);
    await AppDatabase.instance.insertSeed(
      SeedEntry(
        name: 'Seed ${DateTime.now().millisecondsSinceEpoch}',
        seed: _seed,
        createdAt: DateTime.now(),
      ),
    );
    await _load();
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Seed saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF72E69A);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Row(
          children: [
            Icon(Icons.bolt, color: green, size: 34),
            SizedBox(width: 9),
            Text(
              'BedrockSR',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Minecraft Bedrock Speedrun Companion',
          style: TextStyle(color: Colors.grey.shade400),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'READY TO SPEEDRUN?',
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Start your next run.',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const TimerScreen()),
                    ),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('OPEN SPEEDRUN TIMER'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Saved Seeds',
                value: '$_seedCount',
                icon: Icons.public,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Personal Best',
                value: _pb == null ? '--:--' : _format(_pb!.durationMs),
                icon: Icons.emoji_events,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Random Seed',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  _seed,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => setState(
                          () => _seed = SeedGenerator.generate(),
                        ),
                        icon: const Icon(Icons.casino),
                        label: const Text('Generate'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Save seed',
                      onPressed: _seed == 'Generate a seed to begin'
                          ? null
                          : _saveSeed,
                      icon: const Icon(Icons.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'About BedrockSR',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'BedrockSR is a companion app. This release provides local seed '
          'management, timing and run records. It does not read live game '
          'events or modify Minecraft worlds.',
          style: TextStyle(color: Colors.grey.shade400, height: 1.4),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF72E69A);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: green, size: 22),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
