import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 12),
          // Section: Satuan & Preferensi
          _buildSectionHeader('PREFERENSI TAMPILAN'),
          SwitchListTile(
            title: const Text('Gunakan Satuan Imperial (°F, mph)'),
            subtitle: const Text('Matikan untuk menggunakan Metric (°C, km/h)'),
            value: settings.isImperial,
            onChanged: (val) => notifier.toggleUnit(val),
            secondary: const Icon(Icons.thermostat_rounded),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Tema Aplikasi'),
            subtitle: Text(settings.themeMode.toUpperCase()),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _showThemeDialog(context, ref),
          ),
          const Divider(),

          // Section: Notifikasi
          _buildSectionHeader('NOTIFIKASI CUACA'),
          SwitchListTile(
            title: const Text('Peringatan Cuaca Ekstrem'),
            subtitle: const Text('Terima notifikasi push saat ada potensi hujan lebat/suhu ekstrem'),
            value: settings.notificationsEnabled,
            onChanged: (val) => notifier.toggleNotifications(val),
            secondary: const Icon(Icons.notifications_active_outlined),
          ),
          const Divider(),

          // Section: Lokasi
          _buildSectionHeader('LOKASI'),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: const Text('Kelola Lokasi'),
            subtitle: const Text('Hapus atau urutkan lokasi tersimpan'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => context.push('/manage-locations'),
          ),
          const Divider(),

          // Section: Akun & Cloud Sync
          _buildSectionHeader('AKUN & SINKRONISASI'),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('Akun Pengguna'),
            subtitle: const Text('Hubungkan akun Google untuk sync antar HP'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => context.push('/account'),
          ),
          const Divider(),

          // Section: Informasional
          _buildSectionHeader('INFORMASI'),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('Tentang & Atribusi Data'),
            subtitle: const Text('Weather data provided by OpenWeather'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => context.push('/about'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.amberAccent,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Pilih Tema'),
        children: [
          SimpleDialogOption(
            onPressed: () {
              ref.read(settingsProvider.notifier).setThemeMode('system');
              Navigator.pop(ctx);
            },
            child: const Text('Mengikuti Sistem'),
          ),
          SimpleDialogOption(
            onPressed: () {
              ref.read(settingsProvider.notifier).setThemeMode('dark');
              Navigator.pop(ctx);
            },
            child: const Text('Gelap (Dark Mode)'),
          ),
          SimpleDialogOption(
            onPressed: () {
              ref.read(settingsProvider.notifier).setThemeMode('light');
              Navigator.pop(ctx);
            },
            child: const Text('Terang (Light Mode)'),
          ),
        ],
      ),
    );
  }
}
