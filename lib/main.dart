import 'package:flutter/material.dart';
import 'package:newrelic_mobile/newrelic_mobile.dart';
import 'package:newrelic_mobile/config.dart';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'models/cart.dart';
import 'services/analytics_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  String appToken = "";
  if (Platform.isAndroid) {
    appToken = dotenv.env['NEW_RELIC_ANDROID_TOKEN'] ?? "";
  } else if (Platform.isIOS) {
    appToken = dotenv.env['NEW_RELIC_IOS_TOKEN'] ?? "";
  }

  Config config = Config(
    accessToken: appToken,
    analyticsEventEnabled: true,
    networkErrorRequestEnabled: true,
    networkRequestEnabled: true,
    crashReportingEnabled: true,
    interactionTracingEnabled: true,
    httpResponseBodyCaptureEnabled: true,
    loggingEnabled: true,
    offlineStorageEnabled: true,
    webViewInstrumentation: true,
  );

  NewrelicMobile.instance.start(config, () {
    AnalyticsService.instance.processQueue(); // 起動時にオフライン中に保存されたイベントを送信
    runApp(MyApp());
  });
}

class MyApp extends StatelessWidget {
  final Cart _cart = Cart();
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EC Demo App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/home': (context) => HomeScreen(cart: _cart),
      },
    );
  }
}
