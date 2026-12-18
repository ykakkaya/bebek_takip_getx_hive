import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class MyAppbar extends ConsumerWidget {
  final String title;
  const MyAppbar({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final isSettingsPage = location == '/settings';
    final themeColor = ref.watch(themeProvider);

    return AppBar(
      title: Text(
        title,
        style: GoogleFonts.quicksand(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      centerTitle: true,
      backgroundColor: themeColor,
      actions: [
        if (!isSettingsPage)
          IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            tooltip: 'Ayarlar',
          ),
      ],
    );
  }
}
