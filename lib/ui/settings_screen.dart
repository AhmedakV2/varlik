import 'package:material_ui/material_ui.dart';

import 'widgets/layout.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ThemeMode mode;
  final Future<void> Function(ThemeMode) onChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeMode _mode = widget.mode;
  bool _saving = false;

  Future<void> _change(ThemeMode? mode) async {
    if (_saving || mode == null || mode == _mode) return;
    setState(() => _saving = true);
    try {
      await widget.onChanged(mode);
      if (mounted) setState(() => _mode = mode);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tema tercihi kaydedilemedi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ayarlar')),
    body: SafeArea(
      child: PageBody(
        children: [
          Text('Görünüm', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          RadioGroup<ThemeMode>(
            groupValue: _mode,
            onChanged: _change,
            child: Column(
              children: [
                RadioListTile(
                  value: ThemeMode.system,
                  enabled: !_saving,
                  title: const Text('Sistem'),
                  subtitle: const Text('Cihazın tema ayarını takip et'),
                  secondary: const Icon(Icons.brightness_auto_outlined),
                ),
                RadioListTile(
                  value: ThemeMode.light,
                  enabled: !_saving,
                  title: const Text('Aydınlık'),
                  secondary: const Icon(Icons.light_mode_outlined),
                ),
                RadioListTile(
                  value: ThemeMode.dark,
                  enabled: !_saving,
                  title: const Text('Karanlık'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
