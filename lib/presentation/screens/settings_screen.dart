import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/presentation/providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _serverUrlController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final settings = ref.read(settingsProvider).requireValue;

    _serverUrlController = TextEditingController(text: settings.serverUrl);
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    super.dispose();
  }

  String? _validateServerUrl(String? value) {
    final input = value?.trim() ?? '';
    final uri = Uri.tryParse(input);

    if (input.isEmpty) {
      return 'Введите адрес сервера';
    }

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return 'Введите корректный URL';
    }

    return null;
  }

  Future<void> _saveServerUrl() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await ref
          .read(settingsProvider.notifier)
          .updateServerUrl(_serverUrlController.text);

      if (!mounted) return;

      _showMessage('Адрес сервера сохранён');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Ошибка сохранения: $error');
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<void> _updateDarkMode(bool enabled) async {
    try {
      await ref.read(settingsProvider.notifier).updateDarkMode(enabled);
    } catch (error) {
      if (!mounted) return;

      _showMessage('Ошибка изменения темы: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text('Ошибка загрузки настроек: $error')),
        data: (settings) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Сервер расписания',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _serverUrlController,
                          keyboardType: TextInputType.url,
                          validator: _validateServerUrl,
                          decoration: const InputDecoration(
                            labelText: 'Адрес API',
                            hintText: 'http://192.168.1.100:5000/api',
                            prefixIcon: Icon(Icons.dns),
                            border: OutlineInputBorder(),
                            helperText:
                                'Укажите полный адрес API, включая /api',
                          ),
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _saveServerUrl,
                            icon: const Icon(Icons.save),
                            label: Text(
                              _saving ? 'Сохранение...' : 'Сохранить адрес',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: SwitchListTile(
                  title: const Text('Тёмная тема'),
                  subtitle: const Text(
                    'Использовать тёмное оформление приложения',
                  ),
                  secondary: const Icon(Icons.dark_mode),
                  value: settings.isDarkMode,
                  onChanged: _updateDarkMode,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
