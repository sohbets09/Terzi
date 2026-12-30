import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_localizations.dart';
import 'settings_service.dart';
 
class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();
 
  final _plugin = FlutterLocalNotificationsPlugin();
 
  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ashgabat'));
 
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true, requestBadgePermission: true, requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(android: androidSettings, iOS: darwinSettings, macOS: darwinSettings);
 
    await _plugin.initialize(initSettings, onDidReceiveNotificationResponse: (response) {});
 
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }
 
  /// Teslimden bir gün önce, sabah 09:00'da hatırlatır.
  Future<void> teslimHatirlaticisiPlanla({
    required int id, required String kisiIsim, required String kiyafetIsim, required DateTime teslimTarihi,
  }) async {
    await _plugin.cancel(id); // eski planı temizle (tarih/isim değişmiş olabilir)
 
    final bildirimZamani = DateTime(teslimTarihi.year, teslimTarihi.month, teslimTarihi.day - 1, 9, 0);
    if (bildirimZamani.isBefore(DateTime.now())) return;
 
    final l10n = AppLocalizations.forLocale(SettingsService.instance.locale);
    final ad = kisiIsim.isEmpty ? kiyafetIsim : '$kisiIsim - $kiyafetIsim';
 
    await _plugin.zonedSchedule(
      id,
      l10n.notifTitle,
      l10n.notifBodyFor(ad),
      tz.TZDateTime.from(bildirimZamani, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails('teslim_kanali', l10n.notifChannelName, channelDescription: l10n.notifChannelDesc, importance: Importance.max, priority: Priority.high),
        iOS: const DarwinNotificationDetails(),
      ),
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
 
  Future<void> bildirimiIptalEt(int id) async {
    await _plugin.cancel(id);
  }
}