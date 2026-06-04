import 'dart:convert';
import 'dart:io';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/ecommerce_home.dart';
import 'package:ddtransfer_test/Interfaces/Home/services_home.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/Operations/transfer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'Constants/Theme.dart';
// import 'Interfaces/Chat/auth_chat_wrapper.dart';
// import 'Interfaces/Ecommerce/Pro/Home/Maps/cubit/map_cubit.dart';
import 'Interfaces/Home/start.dart';
import 'Interfaces/Auth/login.dart';
import 'Models/taxiClient/cubit/map_cubit.dart';
import 'Services/OtherServices.dart';
import 'Tools/tools.dart';
import 'package:provider/provider.dart';
import 'Interfaces/Pages/auth_cubit.dart';


import 'Interfaces/Home/services_home.dart';


class AppInitializer {
  static final Logger _logger = Logger();
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    await _initFlutter();
    await _initFirebase();
    await _initHive();
    await _initNotifications();
    await _setupFirebaseMessaging();
  }

  static Future<void> _initFlutter() async {
    WidgetsFlutterBinding.ensureInitialized();
  }

  static Future<void> _initFirebase() async {
    await Firebase.initializeApp();
    _logger.i("Firebase initialized");
  }

  static Future<void> _initHive() async {
    await Hive.initFlutter();
    // await Hive.openBox('notifications');
    await Future.wait([
      Hive.openBox("login"),
      Hive.openBox("login_data"),
      Hive.openBox("account_data"),
      Hive.openBox("state"),
      Hive.openBox("fmc_token"),
      Hive.openBox("discussions"),
      Hive.openBox("contacts"),
      Hive.openBox("groups"),
    ]);
    _logger.i("Hive boxes initialized");
  }

  static Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    await _notificationsPlugin.initialize(
      const InitializationSettings(android: androidSettings),
    );
  }

  static Future<void> _setupFirebaseMessaging() async {
    await requestNotificationPermissions();
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
    FirebaseMessaging.instance.onTokenRefresh.listen(_handleTokenRefresh);
  }

  static Future<void> requestNotificationPermissions() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      _logger.i("Notification permissions granted");
    } else {
      _logger.w("Notification permissions denied");
    }
  }

  static Future<void> _handleTokenRefresh(String fcmToken) async {
    try {
      final isLoggedIn = Hive.box("login").get("loginStatus") ?? false;
      if (isLoggedIn) {
        await _updateDeviceToken(fcmToken);
      }
    } catch (e) {
      _logger.e("Token refresh error", error: e);
    }
  }

  static Future<void> _updateDeviceToken(String token) async {
    final accountNumber = Hive.box("account_data").get("account_number");
    if (accountNumber == null || token.isEmpty) return;

    try {
      final response = await OtherService.sendDeviceToken(token, accountNumber);
      _logger.d("Token updated: ${response.statusCode}");
    } catch (e) {
      _logger.e("Token update failed", error: e);
    }
  }

  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    await Firebase.initializeApp();
    _logger.d("Background message: ${message.messageId}");
    _showNotification(message);
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    _logger.d("Foreground message: ${message.notification?.title}");
    _showNotification(message);
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    if (message.notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'dd_transfert_channel',
      'DD Transfer Notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _notificationsPlugin.show(
      0,
      message.notification!.title,
      message.notification!.body,
      const NotificationDetails(android: androidDetails),
      payload: json.encode(message.data),
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  try {
    // applique la règle à toute l'app
    HttpOverrides.global = MyHttpOverrides();

    await Hive.initFlutter();

    await AppInitializer.initialize();

    WidgetsFlutterBinding.ensureInitialized();
    await FlutterDownloader.initialize(
      debug: true, // désactiver en prod
    );

    runApp(const DinngDonngApp());
  } catch (e) {
    Logger().e("Initialization failed", error: e);
  }
}

class DinngDonngApp extends StatelessWidget {
  const DinngDonngApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MultiProvider(
        providers: [
          Provider<AuthCubit>(
            create: (_) => AuthCubit(),
          ),
        ],
        child:  GetMaterialApp(
          debugShowCheckedModeBanner: false,
          // theme: _buildAppTheme(),
          home: const Start(),
        ),
        );
  }

  ThemeData _buildAppTheme() {
    return ThemeData(
      fontFamily: 'Segoe UI',
      colorScheme: ColorScheme.fromSeed(
        seedColor: ArgonColors.primary,
        brightness: Brightness.light,
      ),
      primaryColor: const Color.fromARGB(230, 1, 51, 26),
      secondaryHeaderColor: const Color.fromARGB(167, 1, 51, 26),
      useMaterial3: true,
      textTheme: TextTheme(
        displayLarge: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.oswald(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: GoogleFonts.roboto(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: GoogleFonts.merriweather(),
        displaySmall: GoogleFonts.pacifico(),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        titleTextStyle: GoogleFonts.roboto(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
