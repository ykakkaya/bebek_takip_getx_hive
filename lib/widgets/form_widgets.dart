import 'package:material_ui/material_ui.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';

class DatePickerCard extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const DatePickerCard(
      {super.key, required this.selectedDate, required this.onDateSelected});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          DatePicker.showDatePicker(
            context,
            minTime: DateTime(2021),
            maxTime: DateTime.now(),
            currentTime: selectedDate,
            locale: LocaleType.tr,
            onConfirm: onDateSelected,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.calendar_month,
                    color: Colors.teal.shade600, size: 24),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ölçüm Tarihi',
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(
                    '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Spacer(),
              Icon(Icons.edit_calendar_outlined,
                  color: Colors.teal.shade400),
            ],
          ),
        ),
      ),
    );
  }
}

class MeasurementFormCard extends StatelessWidget {
  final TextEditingController heightController;
  final TextEditingController weightController;
  final TextEditingController headController;
  final TextEditingController noteController;
  final String? heightError;
  final String? weightError;
  final String? headError;

  const MeasurementFormCard({
    super.key,
    required this.heightController,
    required this.weightController,
    required this.headController,
    required this.noteController,
    this.heightError,
    this.weightError,
    this.headError,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ölçüm Bilgileri',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            MeasurementField(
              controller: heightController,
              label: 'Boy',
              hint: 'ör: 65.5',
              unit: 'cm',
              icon: Icons.height,
              color: Colors.green,
              errorText: heightError,
            ),
            const SizedBox(height: 12),
            MeasurementField(
              controller: weightController,
              label: 'Kilo (Gram)',
              hint: 'ör: 3500',
              unit: 'gr',
              icon: Icons.monitor_weight_outlined,
              color: Colors.blue,
              errorText: weightError,
            ),
            const SizedBox(height: 12),
            MeasurementField(
              controller: headController,
              label: 'Baş Çevresi',
              hint: 'ör: 42.0',
              unit: 'cm',
              icon: Icons.circle_outlined,
              color: Colors.orange,
              errorText: headError,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Not (isteğe bağlı)',
                hintText: 'Doktor notu, gözlem...',
                prefixIcon:
                    const Icon(Icons.notes, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        BorderSide(color: Colors.grey.shade200)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: Colors.teal, width: 1.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MeasurementField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String unit;
  final IconData icon;
  final Color color;
  final String? errorText;

  const MeasurementField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.unit,
    required this.icon,
    required this.color,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        suffixText: unit,
        prefixIcon: Icon(icon, color: color, size: 20),
        filled: true,
        fillColor: errorText != null
            ? Colors.red.shade50
            : color.withValues(alpha: 0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
                color: errorText != null
                    ? Colors.red.shade300
                    : Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: color, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.red.shade300)),
      ),
    );
  }
}
