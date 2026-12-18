import 'package:bebek_takip/models/baby_models.dart';
import 'package:bebek_takip/screens/add_baby.dart';
import 'package:bebek_takip/screens/update_baby.dart';
import 'package:bebek_takip/screens/index_page.dart';
import 'package:bebek_takip/screens/settings_page.dart';
import 'package:bebek_takip/screens/analiz_page.dart';
import 'package:bebek_takip/screens/grafik_page.dart';
import 'package:bebek_takip/screens/shopping_list_page.dart';
import 'package:bebek_takip/screens/vaccine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/analiz',
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return IndexPage(child: child);
        },
        routes: [
          GoRoute(
            path: '/analiz',
            builder: (context, state) => const AnalizPage(),
          ),
          GoRoute(
            path: '/grafik',
            builder: (context, state) => const GrafikPage(),
          ),
          GoRoute(
            path: '/shopping',
            builder: (context, state) => const ShoppingListPage(),
          ),
          GoRoute(
            path: '/vaccine',
            builder: (context, state) => const Vaccine(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/add-baby',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AddBaby(),
      ),
      GoRoute(
        path: '/update-baby',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final baby = state.extra as Baby;
          return UpdateBaby(baby: baby);
        },
      ),
    ],
  );
}
