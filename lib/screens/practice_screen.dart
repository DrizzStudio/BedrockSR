import 'package:material_ui/material_ui.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  static const List<_PracticeMode> _modes = [
    _PracticeMode(
      title: 'Nether Entry',
      description: 'Practice portal entry and early Nether routing.',
      icon: Icons.local_fire_department,
    ),
    _PracticeMode(
      title: 'Bastion',
      description: 'Practice bastion navigation and looting routes.',
      icon: Icons.account_balance,
    ),
    _PracticeMode(
      title: 'Fortress',
      description: 'Practice fortress search and blaze progression.',
      icon: Icons.castle,
    ),
    _PracticeMode(
      title: 'Stronghold',
      description: 'Practice locating and entering the stronghold.',
      icon: Icons.explore,
    ),
    _PracticeMode(
      title: 'End Fight',
      description: 'Practice the End and dragon fight.',
      icon: Icons.bolt,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Practice Mode',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          'Choose a speedrun skill to practise',
          style: TextStyle(color: Colors.grey.shade400),
        ),
        const SizedBox(height: 18),
        for (final mode in _modes)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: Icon(
                mode.icon,
                color: const Color(0xFF72E69A),
                size: 30,
              ),
              title: Text(
                mode.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(mode.description),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(mode.title),
                  content: const Text(
                    'Practice guide category selected. World loading and '
                    'checkpoint teleportation are planned for a later release.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'This version does not modify Minecraft worlds. '
          'World reset and world import/export will be added after safe '
          'Android folder access is implemented.',
          style: TextStyle(color: Colors.grey.shade400),
        ),
      ],
    );
  }
}

class _PracticeMode {
  const _PracticeMode({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}
