import 'package:bebek_takip/models/baby_models.dart';
import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:bebek_takip/providers/baby_provider.dart';
import 'package:bebek_takip/widgets/form_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddBabyDialog extends ConsumerStatefulWidget {
  const AddBabyDialog({super.key});

  @override
  ConsumerState<AddBabyDialog> createState() => _AddBabyDialogState();
}

class _AddBabyDialogState extends ConsumerState<AddBabyDialog> {
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _headController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _time = DateTime.now();

  String? _heightError;
  String? _weightError;
  String? _headError;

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
        _weightError = 'Geçerli bir gram giriniz (Örn: 3500)';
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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Başlık
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ref.watch(themeProvider),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_chart_rounded, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Yeni Ölçüm Ekle',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
            ),
            // İçerik
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DatePickerCard(
                      selectedDate: _time,
                      onDateSelected: (date) => setState(() => _time = date),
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
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ref.watch(themeProvider),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.save_rounded),
                          SizedBox(width: 8),
                          Text(
                            'KAYDET',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_validate()) return;
    final baby = Baby(
      time: _time,
      weight: double.parse(_weightController.text),
      height: double.parse(_heightController.text),
      head: double.parse(_headController.text),
      note: _noteController.text.isEmpty ? null : _noteController.text,
    );
    ref.read(babyProvider.notifier).addBaby(baby);
    Navigator.pop(context);
  }
}
