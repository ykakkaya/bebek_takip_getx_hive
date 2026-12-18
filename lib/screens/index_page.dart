import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:bebek_takip/providers/baby_datetime_provider.dart';
import 'package:bebek_takip/widgets/add_baby_dialog.dart';
import 'package:bebek_takip/widgets/myappbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class IndexPage extends ConsumerWidget {
  final Widget child;
  const IndexPage({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/analiz')) return 0;
    if (location.startsWith('/grafik')) return 1;
    if (location.startsWith('/shopping')) return 2;
    if (location.startsWith('/vaccine')) return 3;
    return -1; // For /settings, no icon will be highlighted
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      extendBody: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: MyAppbar(title: _getAppbarName(context)),
      ),
      body: SafeArea(child: child),
      bottomNavigationBar: AnimatedBottomNavigationBar(
        backgroundColor: ref.watch(themeProvider),
        icons: const [
          Icons.file_present_outlined,
          Icons.auto_graph_outlined,
          Icons.shopping_bag_outlined,
          Icons.vaccines_outlined,
        ],
        activeIndex: selectedIndex,
        activeColor: Colors.white,
        inactiveColor: Colors.white.withAlpha(140),
        gapLocation: GapLocation.center,
        notchSmoothness: NotchSmoothness.verySmoothEdge,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/analiz');
              break;
            case 1:
              context.go('/grafik');
              break;
            case 2:
              context.go('/shopping');
              break;
            case 3:
              context.go('/vaccine');
              break;
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final birthDate = ref.read(babyDateTimeProvider);
          if (birthDate != null) {
            showDialog(
              context: context,
              barrierDismissible: true,
              builder: (context) => const AddBabyDialog(),
            );
          } else {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => const _BirthDateDialog(),
            );
          }
        },
        shape: const CircleBorder(),
        backgroundColor: ref.watch(themeProvider),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  String _getAppbarName(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/analiz')) return "Bebek Gelişim Analizi";
    if (location.startsWith('/grafik')) return "Gelişim Grafikleri";
    if (location.startsWith('/shopping')) return "Yenidoğan Alışveriş Listesi";
    if (location.startsWith('/vaccine')) return "Aşı Takvimi";
    if (location.startsWith('/settings')) return "Ayarlar";
    return "Bebek Takibi";
  }
}

class _BirthDateDialog extends ConsumerStatefulWidget {
  const _BirthDateDialog();

  @override
  ConsumerState<_BirthDateDialog> createState() => _BirthDateDialogState();
}

class _BirthDateDialogState extends ConsumerState<_BirthDateDialog> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: const Center(
              child: Icon(Icons.cake_rounded, color: Colors.white, size: 48),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  "Hoş Geldin Bebek!",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Lütfen bebeğinizin doğum tarihini seçin.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    DatePicker.showDatePicker(
                      context,
                      minTime: DateTime(2021),
                      maxTime: DateTime.now(),
                      locale: LocaleType.tr,
                      onConfirm: (time) {
                        setState(() => _selected = time);
                      },
                    );
                  },
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: Text(
                    _selected != null
                        ? "${_selected!.day}/${_selected!.month}/${_selected!.year}"
                        : "Tarih Seçiniz",
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selected == null
                        ? null
                        : () async {
                            await ref.read(babyDateTimeProvider.notifier).write(_selected!);
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            showDialog(
                              context: context,
                              builder: (context) => const AddBabyDialog(),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ref.watch(themeProvider),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Devam Et", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
