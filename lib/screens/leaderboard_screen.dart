import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../services/app_database.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<RunEntry> _runs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await AppDatabase.instance.getRuns();
      if (!mounted) return;
      setState(() {
        _runs = values;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _runs = [];
        _loading = false;
      });
    }
  }

  String _format(int ms) {
    final d = Duration(milliseconds: ms);
    return '${d.inMinutes.toString().padLeft(2, '0')}:'
        '${(d.inSeconds % 60).toString().padLeft(2, '0')}.'
        '${(d.inMilliseconds % 1000).toString().padLeft(3, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Leaderboard',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Your local best runs',
              style: TextStyle(color: Colors.grey.shade400)),
          const SizedBox(height: 18),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (!_loading && _runs.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No completed runs yet. Finish a run in the Timer tab '
                  'to appear here.',
                ),
              ),
            ),
          ..._runs.asMap().entries.map(
                (entry) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          entry.key == 0 ? const Color(0xFF72E69A) : null,
                      foregroundColor: entry.key == 0 ? Colors.black : null,
                      child: Text('${entry.key + 1}'),
                    ),
                    title: Text(_format(entry.value.durationMs),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text(
                      entry.value.seed.isEmpty
                          ? 'Seed not recorded'
                          : 'Seed: ${entry.value.seed}',
                    ),
                    trailing: Text(
                      '${entry.value.completedAt.day}/'
                      '${entry.value.completedAt.month}/'
                      '${entry.value.completedAt.year}',
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 12),
          Text(
            'Local leaderboard only. Online rankings will require a server '
            'and run verification.',
            style: TextStyle(color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}
