import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// NotificationService - Gestionează notificările locale
/// 
/// CE SUNT NOTIFICĂRILE LOCALE?
/// Sunt notificări generate de aplicație (nu de un server extern).
/// Apar în Notification Center pe macOS, exact ca notificările de la alte aplicații.

class NotificationService {
  // ========== SINGLETON ==========
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // ========== PLUGIN-UL DE NOTIFICĂRI ==========
  final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();

  // ========== INIȚIALIZARE ==========
  /// Trebuie apelată o singură dată, la pornirea aplicației
  Future<void> initialize() async {
    print('🔔 NotificationService: Initializing...');

    // Configurare pentru macOS
    const DarwinInitializationSettings macOSSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Configurare generală
    const InitializationSettings initSettings = InitializationSettings(
      macOS: macOSSettings,
    );

    // Inițializează plugin-ul
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    print('✅ NotificationService: Initialized successfully');
  }

  // ========== CALLBACK CÂND UTILIZATORUL APASĂ PE NOTIFICARE ==========
  void _onNotificationTapped(NotificationResponse response) {
    print('🔔 Notification tapped: ${response.payload}');
  }

  // ========== DETALII NOTIFICARE (ASPECT VIZUAL) ==========
  NotificationDetails get _notificationDetails {
    return const NotificationDetails(
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  // ========== NOTIFICĂRI SPECIFICE APLICAȚIEI ==========

  /// Notificare când utilizatorul CUMPĂRĂ acțiuni
  Future<void> showPurchaseNotification({
    required String symbol,
    required int quantity,
    required double totalCost,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '✅ Purchase Successful!',
      'You bought $quantity shares of $symbol for \$${totalCost.toStringAsFixed(2)}',
      _notificationDetails,
      payload: 'purchase_$symbol',
    );
    print('🔔 Purchase notification sent: $quantity x $symbol');
  }

  /// Notificare când utilizatorul VINDE acțiuni
  Future<void> showSellNotification({
    required String symbol,
    required int quantity,
    required double saleValue,
    required double profit,
  }) async {
    String profitText = profit >= 0 
        ? 'Profit: +\$${profit.toStringAsFixed(2)}' 
        : 'Loss: -\$${(-profit).toStringAsFixed(2)}';
    
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      profit >= 0 ? '📈 Sale Completed!' : '📉 Sale Completed',
      'Sold $quantity shares of $symbol for \$${saleValue.toStringAsFixed(2)}. $profitText',
      _notificationDetails,
      payload: 'sell_$symbol',
    );
    print('🔔 Sell notification sent: $quantity x $symbol, profit: $profit');
  }

  /// Notificare pentru schimbare semnificativă de preț
  Future<void> showPriceAlertNotification({
    required String symbol,
    required double percentageChange,
    required double currentPrice,
  }) async {
    String direction = percentageChange >= 0 ? '📈 UP' : '📉 DOWN';
    String sign = percentageChange >= 0 ? '+' : '';
    
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '$direction: $symbol ${sign}${percentageChange.toStringAsFixed(2)}%',
      '$symbol is now \$${currentPrice.toStringAsFixed(2)}',
      _notificationDetails,
      payload: 'price_alert_$symbol',
    );
    print('🔔 Price alert sent: $symbol ${sign}${percentageChange.toStringAsFixed(2)}%');
  }

  /// Notificare generică (pentru teste)
  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      _notificationDetails,
    );
    print('🔔 Generic notification sent: $title');
  }

  // ========== ANULARE NOTIFICĂRI ==========
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    print('🔔 All notifications cancelled');
  }
}