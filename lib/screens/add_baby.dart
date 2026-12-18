import 'package:bebek_takip/models/baby_models.dart';
import 'package:bebek_takip/providers/baby_provider.dart';
import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:bebek_takip/widgets/form_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AddBaby extends ConsumerStatefulWidget {
  const AddBaby({super.key});

  @override
  ConsumerState<AddBaby> createState() => _AddBabyState();
}

class _AddBabyState extends ConsumerState<AddBaby> {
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
    final themeColor = ref.watch(themeProvider);
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Yeni Ölçüm Ekle',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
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
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                if (!_validate()) return;
                final baby = Baby(
                  time: _time,
                  weight: double.parse(_weightController.text),
                  height: double.parse(_heightController.text),
                  head: double.parse(_headController.text),
                  note: _noteController.text.isEmpty
                      ? null
                      : _noteController.text,
                );
                ref.read(babyProvider.notifier).addBaby(baby);
                context.go('/');
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('Kaydet',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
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
