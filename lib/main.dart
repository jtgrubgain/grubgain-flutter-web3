import 'package:app/datasource/remote/dio/dio_client.dart';
import 'package:app/datasource/remote/dio/logging_interceptor.dart';
import 'package:app/firebase_options.dart';
import 'package:app/provider/account_provider.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/provider/location_provider.dart';
import 'package:app/provider/restaurants_provider.dart';
import 'package:app/provider/user_provider.dart';
import 'package:app/ui/screens/splash/splash.dart';
import 'package:app/utils/app_constants.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final sharedPreferences = await SharedPreferences.getInstance();
  final dio = Dio();
  final loggingInterceptor = LoggingInterceptor();
  final dioClient = DioClient(AppConstants.baseUrl, dio, loggingInterceptor: loggingInterceptor, sharedPreferences: sharedPreferences);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocationServiceProvider(dio: dioClient)),
        ChangeNotifierProvider(create: (_) => AuthProvider(dio: dioClient)),
        ChangeNotifierProvider(create: (_) => UserProvider(dio: dioClient)),
        ChangeNotifierProvider(create: (_) => RestaurantsProvider(dio: dioClient)),
        ChangeNotifierProvider(create: (_) => AccountProvider(dio: dioClient)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: AppConstants.appFontPopins),
      home: const SplashScreen(),
    );
  }
}
