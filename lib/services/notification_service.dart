import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _channelId = 'bebek_takip_reminders';
  static const _channelName = 'Bebek Takip Bildirimleri';

  static const String taskName = "bebekTakipNotificationTask";

  static const List<String> _vaccineNames = [
    'Hepatit B (1. doz)',
    'Hepatit B (2. doz)',
    'BCG, DaBT-İPA-Hib (1. doz), KPA (1. doz)',
    'DaBT-İPA-Hib (2. doz), KPA (2. doz)',
    'Hepatit B (3. doz), DaBT-İPA-Hib (3. doz), KPA (3. doz)',
    'KPA (4. doz), KKK (1. doz), Suçiçeği (1. doz)',
    'DaBT-İPA-Hib (4. doz), KKK (2. doz)',
    'Hepatit A (1. doz)',
    'Hepatit A (2. doz)',
    'DaBT-İPA (5. doz)',
  ];

  static const List<int> _vaccineDays = [
    0, 30, 60, 120, 180, 365, 540, 730, 900, 1440,
  ];

  static Future<void> init() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      settings: InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
  }

  // Workmanager için top-level callback'ten çağrılacak fonksiyon
  static Future<void> checkAndShowNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final isEnabled = prefs.getBool('notifications_enabled') ?? true;
    if (!isEnabled) return;

    final birthDateStr = prefs.getString('date');
    if (birthDateStr == null) return;
    final birthDate = DateTime.parse(birthDateStr);
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // 1. Aşı Kontrolü
    for (int i = 0; i < _vaccineDays.length; i++) {
      final vaccineDate = birthDate.add(Duration(days: _vaccineDays[i]));
      final vDay = DateTime(vaccineDate.year, vaccineDate.month, vaccineDate.day);
      
      if (vDay.isAtSameMomentAs(today)) {
        await _showImmediate(
          1000 + i,
          '💉 Aşı Günü Hatırlatması',
          'Bugün: ${_vaccineNames[i]} — Bebeğinizin sağlığı için aşı vaktini unutmayın!',
        );
      }
    }

    // 2. Doğum Günü Kontrolü
    for (int year = 0; year <= 5; year++) {
      final birthday = DateTime(birthDate.year + year, birthDate.month, birthDate.day);
      if (birthday.isAtSameMomentAs(today)) {
        String title = year == 0 ? '👶 Hoş Geldin Bebek!' : '🎂 Mutlu Yıllar!';
        String body = year == 0 
            ? 'Bebeğinizin dünyamıza geldiği bu güzel günü kutlarız!' 
            : 'Bebeğiniz bugün $year yaşında! Nice mutlu ve sağlıklı yıllara.';
            
        await _showImmediate(2000 + year, title, body);
      }
    }
  }

  static Future<void> _showImmediate(int id, String title, String body) async {
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details(),
    );
  }

  static Future<void> scheduleAll(DateTime birthDate) async {
    // Tüm mevcut planlı bildirimleri temizle (platform limiti için)
    await cancelAll();

    final prefs = await SharedPreferences.getInstance();
    final isEnabled = prefs.getBool('notifications_enabled') ?? true;
    if (!isEnabled) return;

    // Workmanager periyodik görevini başlat (Günlük kontrol)
    await Workmanager().registerPeriodicTask(
      "1",
      taskName,
      frequency: const Duration(hours: 12),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );

    // İlk kontrolü hemen yap (Eğer bugün bir şey varsa kaçırmamak için)
    await checkAndShowNotifications();
  }

  static NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Bebek takvimi ve aşı bildirimleri',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/launcher_icon',
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
    await Workmanager().cancelAll();
  }
}
