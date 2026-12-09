import 'package:material_ui/material_ui.dart';

import '../models/seed_entry.dart';
import '../services/app_database.dart';
import '../services/seed_generator.dart';

class SeedsScreen extends StatefulWidget {
  const SeedsScreen({super.key});

  @override
  State<SeedsScreen> createState() => _SeedsScreenState();
}

class _SeedsScreenState extends State<SeedsScreen> {
  List<SeedEntry> _seeds = <SeedEntry>[];
  String _generated = SeedGenerator.generate();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Defer so context is fully ready (avoids initState inherited-widget error).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadSeeds();
    });
  }

  Future<void> _loadSeeds() async {
    try {
      final values = await AppDatabase.instance.getSeeds();
      if (!mounted) return;
      setState(() {
        _seeds = values;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load seeds: $error')),
      );
    }
  }

  Future<void> _saveSeed() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      final now = DateTime.now();
      await AppDatabase.instance.insertSeed(
        SeedEntry(
          name: 'Seed ${now.toLocal().toString().substring(0, 16)}',
          seed: _generated,
          createdAt: now,
        ),
      );
      await _loadSeeds();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seed saved')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save seed: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteSeed(SeedEntry seed) async {
    final seedId = seed.id;
    if (seedId == null) return;

    try {
      await AppDatabase.instance.deleteSeed(seedId);
      await _loadSeeds();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete seed: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Seed Manager',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          'Generate and save world seeds',
          style: TextStyle(color: Colors.grey.shade400),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'New seed',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  _generated,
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
                          () => _generated = SeedGenerator.generate(),
                        ),
                        icon: const Icon(Icons.casino),
                        label: const Text('Generate'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      onPressed: _saving ? null : _saveSeed,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(_saving ? 'Saving…' : 'Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Saved seeds (${_seeds.length})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_seeds.isEmpty)
          Text(
            'No seeds saved yet.',
            style: TextStyle(color: Colors.grey.shade400),
          )
        else
          ..._seeds.map(
            (seed) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(seed.name),
                subtitle: SelectableText(seed.seed),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteSeed(seed),
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'Tip: copy a seed and paste it when creating a new world in Minecraft.',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      ],
    );
  }
}
