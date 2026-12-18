import 'package:bebek_takip/models/baby_models.dart';
import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:bebek_takip/providers/baby_provider.dart';
import 'package:bebek_takip/widgets/form_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class UpdateBaby extends ConsumerStatefulWidget {
  final Baby baby;
  const UpdateBaby({super.key, required this.baby});

  @override
  ConsumerState<UpdateBaby> createState() => _UpdateBabyState();
}

class _UpdateBabyState extends ConsumerState<UpdateBaby> {
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _headController;
  late final TextEditingController _noteController;

  String? _heightError;
  String? _weightError;
  String? _headError;

  @override
  void initState() {
    super.initState();
    _heightController =
        TextEditingController(text: widget.baby.height.toString());
    _weightController =
        TextEditingController(text: widget.baby.weight.toInt().toString());
    _headController =
        TextEditingController(text: widget.baby.head.toString());
    _noteController =
        TextEditingController(text: widget.baby.note ?? '');
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _headController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool _validate() {
    bool valid = true;
    setState(() {
      _heightError = null;
      _weightError = null;
      _headError = null;

      if (_heightController.text.isEmpty ||
          double.tryParse(_heightController.text) == null) {
        _heightError = 'Geçerli bir boy giriniz';
        valid = false;
      }
      if (_weightController.text.isEmpty ||
          double.tryParse(_weightController.text) == null) {
        _weightError = 'Geçerli bir kilo giriniz';
        valid = false;
      }
      if (_headController.text.isEmpty ||
          double.tryParse(_headController.text) == null) {
        _headError = 'Geçerli bir ölçü giriniz';
        valid = false;
      }
    });
    return valid;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Ölçümü Güncelle',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: ref.watch(themeProvider),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_outlined,
              color: Colors.white),
          onPressed: () => context.go('/'),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CurrentRecordSummary(baby: widget.baby),
            const SizedBox(height: 16),
            DatePickerCard(
              selectedDate: widget.baby.time,
              onDateSelected: (date) =>
                  setState(() => widget.baby.time = date),
            ),
            const SizedBox(height: 16),
            MeasurementFormCard(
              heightController: _heightController,
              weightController: _weightController,
              headController: _headController,
              noteController: _noteController,
              heightError: _heightError,
              weightError: _weightError,
              headError: _headError,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                if (!_validate()) return;
                ref.read(babyProvider.notifier).updateBaby(
                      widget.baby,
                      _weightController.text,
                      _heightController.text,
                      _headController.text,
                      _noteController.text.isEmpty
                          ? null
                          : _noteController.text,
                      widget.baby.time,
                    );
                context.pop();
              },
              icon: const Icon(Icons.check_outlined),
              label: const Text('Güncelle',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: ref.watch(themeProvider),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentRecordSummary extends ConsumerWidget {
  final Baby baby;
  const _CurrentRecordSummary({required this.baby});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeColor = ref.watch(themeProvider);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: themeColor.withAlpha(25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: themeColor.withAlpha(80)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _InfoChip(
              icon: Icons.height, label: 'Boy', value: '${baby.height} cm', themeColor: themeColor),
          _InfoChip(
              icon: Icons.monitor_weight_outlined,
              label: 'Kilo',
              value: '${baby.weight.toInt()} gr', themeColor: themeColor),
          _InfoChip(
              icon: Icons.circle_outlined,
              label: 'Baş Çevresi',
              value: '${baby.head} cm', themeColor: themeColor),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color themeColor;

  const _InfoChip(
      {required this.icon, required this.label, required this.value, required this.themeColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: themeColor, size: 18),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade800, fontWeight: FontWeight.bold)),
        Text(value,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
