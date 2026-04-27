import 'package:bebek_takip/providers/baby_datetime_provider.dart';
import 'package:bebek_takip/providers/settings_provider.dart';
import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final birthDate = ref.watch(babyDateTimeProvider);
    final notificationsEnabled = ref.watch(settingsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Bebek Bilgileri Grubu
        _buildSectionHeader('Bebek Bilgileri'),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.cake_outlined, color: Colors.pink),
                title: const Text('Doğum Tarihi'),
                subtitle: Text(
                  birthDate != null
                      ? '${birthDate.day}/${birthDate.month}/${birthDate.year}'
                      : 'Henüz seçilmedi',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  DatePicker.showDatePicker(
                    context,
                    minTime: DateTime(2021),
                    maxTime: DateTime.now(),
                    locale: LocaleType.tr,
                    onConfirm: (time) {
                      ref.read(babyDateTimeProvider.notifier).write(time);
                    },
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Tema Ayarları Grubu
        _buildSectionHeader('Görünüm'),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tema Rengi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildColorOption(ref, Colors.blue, 'Blue'),
                    _buildColorOption(ref, Colors.pink, 'Pink'),
                    _buildColorOption(ref, Colors.teal, 'Teal'),
                    _buildColorOption(ref, Colors.deepPurple, 'Purple'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Uygulama Ayarları Grubu
        _buildSectionHeader('Uygulama Ayarları'),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              SwitchListTile(
                secondary: Icon(
                  notificationsEnabled ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                  color: notificationsEnabled ? Colors.teal : Colors.grey,
                ),
                title: const Text('Bildirimler'),
                subtitle: const Text('Aşı ve doğum günü hatırlatıcıları'),
                value: notificationsEnabled,
                activeThumbColor: Colors.teal,
                onChanged: (val) {
                  ref.read(settingsProvider.notifier).setNotifications(val);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.vaccines_outlined, color: Colors.blue),
                title: const Text('Aşı Takvimi'),
                subtitle: const Text('Bakanlık onaylı takvimi görüntüle'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/vaccine'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Hakkında
        _buildSectionHeader('Hakkında'),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline, color: Colors.orange),
                title: Text('Versiyon'),
                trailing: Text('2.0.0+2', style: TextStyle(color: Colors.grey)),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.business_outlined, color: Colors.blue),
                title: const Text('Geliştirici', style: TextStyle(fontSize: 13)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('A8 Bilişim', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('(ykakkaya)', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildColorOption(WidgetRef ref, Color color, String name) {
    final selectedColor = ref.watch(themeProvider);
    final isSelected = selectedColor.toARGB32() == color.toARGB32();

    return GestureDetector(
      onTap: () => ref.read(themeProvider.notifier).setThemeColor(color),
      child: Column(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.black87 : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withAlpha(102),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white)
                : null,
          ),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}
