import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_text_styles.dart';
import 'modules/home/controller/home_controller.dart';
import 'modules/home/view/home_view.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeController()..loadPdfPages(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Kitabul Fitan',
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            secondary: AppColors.secondary,
            surface: AppColors.surface,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: AppTextStyles.appBarTitle,
          ),
          textTheme: const TextTheme(
            headlineMedium: AppTextStyles.heading,
            bodyLarge: AppTextStyles.subheading,
            bodyMedium: AppTextStyles.body,
            titleMedium: AppTextStyles.cardTitle,
          ),
          useMaterial3: true,
        ),
        supportedLocales: const [
          Locale('en'),
          Locale('ur'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomeView(),
      ),
    );
  }
}
