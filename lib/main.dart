import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/constants/app_brand.dart';
import 'core/localization/app_translations.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bindings/auth_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyDbrUhgp4EpnsHKbs-eZVlV5j9ZOkKAVdg',
        authDomain: 'revoitech-1bbb2.firebaseapp.com',
        projectId: 'revoitech-1bbb2',
        storageBucket: 'revoitech-1bbb2.firebasestorage.app',
        messagingSenderId: '1096338885360',
        appId: '1:1096338885360:web:5d4c37937733c262cc5035',
        measurementId: 'G-X4WE5PH1CZ',
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  runApp(const RevoiAdminApp());
}

class RevoiAdminApp extends StatelessWidget {
  const RevoiAdminApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppBrand.adminTitle,
      translations: AppTranslations(),
      locale: const Locale('ar', 'SA'),
      fallbackLocale: const Locale('en', 'US'),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      initialBinding: AuthBinding(),
      initialRoute: AppRoutes.login,
      getPages: AppPages.pages,
    );
  }
}
