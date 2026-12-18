import 'package:bebek_takip/models/baby_models.dart';
import 'package:bebek_takip/project_settings/project_color.dart';
import 'package:bebek_takip/services/notification_service.dart';
import 'package:bebek_takip/project_settings/app_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:workmanager/workmanager.dart';
import 'package:upgrader/upgrader.dart';
import 'package:google_fonts/google_fonts.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == NotificationService.taskName) {
      await NotificationService.checkAndShowNotifications();
    }
    return Future.value(true);
  });
}

Future<void> setupHive() async {
  await Hive.initFlutter();
  Hive.registerAdapter(BabyAdapter());
  await Hive.openBox<Baby>('babyBox');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Workmanager başlatma
  await Workmanager().initialize(
    callbackDispatcher,
  );

  await setupHive();
  await NotificationService.init();
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeColor = ref.watch(themeProvider);
    
    // ProjectColors statik alanlarını güncelle (ConsumerWidget olmayan yerler için)
    ProjectColors.appbarColor = themeColor;
    ProjectColors.bottomNavigatorColor = themeColor;
    ProjectColors.fabButtonColor = themeColor;
    ProjectColors.iconColor = themeColor;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Bebek Takip',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: themeColor),
        useMaterial3: true,
        textTheme: GoogleFonts.quicksandTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: themeColor,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.quicksand(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: themeColor.withAlpha(51),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return IconThemeData(color: themeColor);
            }
            return const IconThemeData(color: Colors.grey);
          }),
        ),
      ),
      routerConfig: AppRouter.router,
      builder: (context, child) => UpgradeAlert(
        navigatorKey: AppRouter.rootNavigatorKey,
        upgrader: Upgrader(languageCode: 'tr'),
        child: child!,
      ),
    );
  }
}
