import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'utils/app_colors.dart';

void main() => runApp(const AirbnbApp());

class AirbnbApp extends StatelessWidget {
  const AirbnbApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Airbnb',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.coral,
        primary: AppColors.coral,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.white,
      ),
    ),
    home: const AirbnbHome(),
  );
}
