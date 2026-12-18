import 'package:bebek_takip/models/baby_models.dart';
import 'package:bebek_takip/project_settings/project_color.dart';
import 'package:bebek_takip/providers/baby_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:bebek_takip/providers/theme_provider.dart';

class AnalizPage extends ConsumerWidget {
  const AnalizPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final babyList = ref.watch(babyProvider);
    final themeColor = ref.watch(themeProvider);

    if (babyList.isEmpty) {
      return _EmptyState(themeColor: themeColor);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: babyList.length,
      itemBuilder: (context, index) {
        final item = babyList[index];
        final prev = index > 0 ? babyList[index - 1] : null;
        return _MeasurementCard(item: item, prev: prev);
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final Color themeColor;
  const _EmptyState({required this.themeColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: themeColor.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.child_care,
                size: 64, color: themeColor.withAlpha(180)),
          ),
          const SizedBox(height: 20),
          Text(
            'Hoşgeldiniz!',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: themeColor),
          ),
          const SizedBox(height: 8),
          Text(
            'Bebeğinizin büyümesini\ntakip etmeye başlayın.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          Image.asset("assets/images/anne.png", height: 160),
        ],
      ),
    );
  }
}

class _MeasurementCard extends ConsumerWidget {
  final Baby item;
  final Baby? prev;

  const _MeasurementCard({required this.item, this.prev});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetail(context),
        child: Column(
          children: [
            // Üst başlık bölümü
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: ref.watch(themeProvider).withAlpha(30),
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 16, color: ref.watch(themeProvider)),
                  const SizedBox(width: 6),
                  Text(
                    '${item.time.day}/${item.time.month}/${item.time.year}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ref.watch(themeProvider),
                        fontSize: 14),
                  ),
                  const Spacer(),
                  // Paylaş
                  _ActionButton(
                    icon: Icons.share_outlined,
                    color: Colors.blue,
                    onTap: () => _shareMeasurement(context),
                  ),
                  const SizedBox(width: 8),
                  // Düzenle
                  _ActionButton(
                    icon: Icons.edit_outlined,
                    color: ProjectColors.listTileUpdate,
                    onTap: () =>
                        context.push('/update-baby', extra: item),
                  ),
                  const SizedBox(width: 8),
                  // Sil
                  _ActionButton(
                    icon: Icons.delete_outline,
                    color: ProjectColors.listTileDelete,
                    onTap: () => _confirmDelete(context, ref),
                  ),
                ],
              ),
            ),
            // Ölçüm değerleri
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MeasurementBadge(
                    icon: Icons.height,
                    label: 'Boy',
                    value: '${item.height} cm',
                    delta: prev != null
                        ? item.height - prev!.height
                        : null,
                    color: Colors.green,
                  ),
                  _VerticalDivider(),
                  _MeasurementBadge(
                    icon: Icons.monitor_weight_outlined,
                    label: 'Kilo',
                    value: '${item.weight.toInt()} gr',
                    delta: prev != null
                        ? item.weight - prev!.weight
                        : null,
                    color: Colors.blue,
                  ),
                  _VerticalDivider(),
                  _MeasurementBadge(
                    icon: Icons.circle_outlined,
                    label: 'Baş Çevresi',
                    value: '${item.head} cm',
                    delta: prev != null
                        ? item.head - prev!.head
                        : null,
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
            // Not (varsa)
            if (item.note != null && item.note!.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  '📝 Not: ${item.note}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade800,
                    height: 1.4,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareMeasurement(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final date = '${item.time.day}/${item.time.month}/${item.time.year}';
    final shareText = '👶 Bebeğimin $date tarihli ölçüm değerleri:\n\n'
        '📏 Boy: ${item.height} cm\n'
        '⚖️ Kilo: ${item.weight.toInt()} gr\n'
        '⭕ Baş Çevresi: ${item.head} cm\n'
        '${item.note != null && item.note!.isNotEmpty ? "\n📝 Not: ${item.note}" : ""}\n\n'
        '#BebekTakip #BebekGelisimi';
        
    await SharePlus.instance.share(
      ShareParams(
        text: shareText,
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.teal.shade400),
            const SizedBox(width: 8),
            const Text('Ölçüm Detayı',
                style: TextStyle(fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DetailRow(Icons.calendar_today, 'Tarih',
                '${item.time.day}/${item.time.month}/${item.time.year}'),
            _DetailRow(Icons.height, 'Boy', '${item.height} cm'),
            _DetailRow(Icons.monitor_weight_outlined, 'Kilo',
                '${item.weight.toInt()} gr'),
            _DetailRow(
                Icons.circle_outlined, 'Baş Çevresi', '${item.head} cm'),
            if (item.note != null && item.note!.isNotEmpty)
              _DetailRow(Icons.notes, 'Not', item.note!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Kaydı Sil'),
          ],
        ),
        content: Text(
          '${item.time.day}/${item.time.month}/${item.time.year} tarihli ölçüm silinsin mi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              ref.read(babyProvider.notifier).removeBaby(item);
              Navigator.of(ctx).pop();
            },
            child: const Text('Sil',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

class _MeasurementBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final double? delta;
  final Color color;

  const _MeasurementBadge({
    required this.icon,
    required this.label,
    required this.value,
    this.delta,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
        if (delta != null && delta! != 0) ...[
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                delta! > 0
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                size: 10,
                color: delta! > 0 ? Colors.green : Colors.red,
              ),
              Text(
                delta! > 0 ? '+${delta!.toInt()}' : delta!.toInt().toString(),
                style: TextStyle(
                    fontSize: 10,
                    color: delta! > 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ]
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 1,
      color: Colors.grey.shade200,
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.teal),
          const SizedBox(width: 10),
          Text('$label: ',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13)),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
