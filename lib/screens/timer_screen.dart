import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../services/app_database.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with WidgetsBindingObserver {
  final Stopwatch _watch = Stopwatch();
  Timer? _ticker;
  final List<String> _splits = <String>[];
  static const List<String> _checkpoints = <String>[
    'Enter Nether',
    'Bastion',
    'Fortress',
    'Enter Stronghold',
    'Enter End',
    'Kill Dragon',
  ];

  int _checkpointIndex = 0;
  String _seed = '';
  bool _saved = false;
  bool _saving = false;

  bool get _running => _watch.isRunning;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
    }
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds =
        (duration.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds.$milliseconds';
  }

  void _start() {
    if (_saved) {
      _watch
        ..stop()
        ..reset();
      _splits.clear();
      _checkpointIndex = 0;
      _saved = false;
    }

    _watch.start();
    _ticker ??= Timer.periodic(
      const Duration(milliseconds: 30),
      (_) {
        if (mounted) setState(() {});
      },
    );
    setState(() {});
  }

  void _pause() {
    _watch.stop();
    _ticker?.cancel();
    _ticker = null;
    setState(() {});
  }

  void _reset() {
    _watch
      ..stop()
      ..reset();
    _ticker?.cancel();
    _ticker = null;
    _splits.clear();
    _checkpointIndex = 0;
    _saved = false;
    _saving = false;
    setState(() {});
  }

  void _addSplit() {
    if (!_running) return;

    final label = _checkpointIndex < _checkpoints.length
        ? _checkpoints[_checkpointIndex]
        : 'Split ${_splits.length + 1}';

    setState(() {
      _splits.add('$label — ${_format(_watch.elapsed)}');
      _checkpointIndex++;
    });
  }

  Future<void> _finish() async {
    if (_watch.elapsedMilliseconds <= 0 || _saved || _saving) return;

    _watch.stop();
    _ticker?.cancel();
    _ticker = null;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await AppDatabase.instance.insertRun(
        RunEntry(
          durationMs: _watch.elapsedMilliseconds,
          seed: _seed.trim(),
          completedAt: DateTime.now(),
          splits: List<String>.from(_splits),
        ),
      );

      if (!mounted) return;
      setState(() {
        _saved = true;
        _saving = false;
      });
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Run saved to local history and leaderboard'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Could not save run: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF72E69A);

    return Scaffold(
      appBar: AppBar(title: const Text('Speedrun Timer')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: 'Seed (optional)',
              hintText: 'Enter the seed used for this run',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => _seed = value,
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const Text(
                    'ELAPSED TIME',
                    style: TextStyle(color: green, letterSpacing: 2),
                  ),
                  const SizedBox(height: 18),
                  FittedBox(
                    child: Text(
                      _format(_watch.elapsed),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed:
                              _saving ? null : (_running ? _pause : _start),
                          icon: Icon(
                            _running ? Icons.pause : Icons.play_arrow,
                          ),
                          label: Text(_running ? 'PAUSE' : 'START / RESUME'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Reset',
                        onPressed: _saving ? null : _reset,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _running ? _addSplit : null,
                      icon: const Icon(Icons.flag),
                      label: const Text('RECORD NEXT CHECKPOINT'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: !_running &&
                              _watch.elapsedMilliseconds > 0 &&
                              !_saved &&
                              !_saving
                          ? _finish
                          : null,
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: Text(
                        _saving
                            ? 'SAVING...'
                            : (_saved ? 'RUN SAVED' : 'FINISH & SAVE RUN'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Checkpoint splits',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_splits.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No checkpoint recorded yet.'),
              ),
            ),
          for (var index = 0; index < _splits.length; index++)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(_splits[index]),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Splits are manually triggered in this release. '
            'Automatic detection of Nether/End game events is not available.',
            style: TextStyle(color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}
