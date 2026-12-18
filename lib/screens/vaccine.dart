import 'package:bebek_takip/providers/baby_datetime_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class Vaccine extends ConsumerStatefulWidget {
  const Vaccine({super.key});

  @override
  ConsumerState<Vaccine> createState() => _VaccineState();
}

class _VaccineState extends ConsumerState<Vaccine> {
  late Box<bool> _vaccineBox;
  bool _isInitialized = false;

  final List<VaccinePeriod> _periods = [
    VaccinePeriod('Doğumda', 0, ['Hep B (1. Doz)'], Colors.blue),
    VaccinePeriod('1. Ayın Sonu', 30, ['Hep B (2. Doz)'], Colors.blue),
    VaccinePeriod('2. Ayın Sonu', 60, ['BCG (Verem)', 'DaBT-İPA-Hib (1. Doz)', 'KPA (1. Doz)'], Colors.green),
    VaccinePeriod('4. Ayın Sonu', 120, ['DaBT-İPA-Hib (2. Doz)', 'KPA (2. Doz)'], Colors.orange),
    VaccinePeriod('6. Ayın Sonu', 180, ['Hep B (3. Doz)', 'DaBT-İPA-Hib (3. Doz)', 'KPA (3. Doz)', 'OPA (1. Doz)'], Colors.red),
    VaccinePeriod('12. Ayın Sonu', 365, ['KKK (Kızamık-Kızamıkçık-Kabakulak)', 'KPA (Pekiştirme)', 'Suçiçeği'], Colors.purple),
    VaccinePeriod('18. Ayın Sonu', 540, ['DaBT-İPA-Hib (Pekiştirme)', 'OPA (2. Doz)', 'Hep A (1. Doz)'], Colors.teal),
    VaccinePeriod('24. Ayın Sonu', 730, ['Hep A (2. Doz)'], Colors.cyan),
  ];

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _vaccineBox = await Hive.openBox<bool>('vaccineBox');
    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    final birthDate = ref.watch(babyDateTimeProvider);

    return ValueListenableBuilder(
      valueListenable: _vaccineBox.listenable(),
      builder: (context, Box<bool> box, _) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _periods.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) return _buildDisclaimer();
            if (index == _periods.length + 1) return const SizedBox(height: 80);

            final period = _periods[index - 1];
            DateTime? calculatedDate;
            if (birthDate != null) {
              calculatedDate = birthDate.add(Duration(days: period.daysFromBirth));
            }

            return _buildVaccineCard(period, calculatedDate, box);
          },
        );
      },
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.amber.shade800),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Aşı takvimi üzerine bu bilgiler tamamen bilgilendirme amaçlıdır. Detaylı bilgi için doktorunuza danışınız.',
              style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccineCard(VaccinePeriod period, DateTime? date, Box<bool> box) {
    final dateStr = date != null ? DateFormat('dd/MM/yyyy').format(date) : '---';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: period.color, width: 6)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: period.color.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_month, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            dateStr,
                            style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  _buildProgressBadge(period, box),
                ],
              ),
            ),
            const Divider(),
            ...period.vaccines.map((v) => _buildVaccineTile(v, period.color, box)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildVaccineTile(String vaccineName, Color color, Box<bool> box) {
    final isDone = box.get(vaccineName, defaultValue: false)!;

    return CheckboxListTile(
      value: isDone,
      onChanged: (val) {
        box.put(vaccineName, val ?? false);
      },
      title: Text(
        vaccineName,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          decoration: isDone ? TextDecoration.lineThrough : null,
          color: isDone ? Colors.grey : Colors.black87,
        ),
      ),
      activeColor: color,
      checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      dense: true,
      visualDensity: VisualDensity.compact,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildProgressBadge(VaccinePeriod period, Box<bool> box) {
    int total = period.vaccines.length;
    int done = period.vaccines.where((v) => box.get(v, defaultValue: false)!).length;
    bool allDone = total == done;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: allDone ? Colors.green.shade50 : period.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: allDone ? Colors.green : period.color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$done / $total',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: allDone ? Colors.green : period.color,
        ),
      ),
    );
  }
}

class VaccinePeriod {
  final String title;
  final int daysFromBirth;
  final List<String> vaccines;
  final Color color;

  VaccinePeriod(this.title, this.daysFromBirth, this.vaccines, this.color);
}
