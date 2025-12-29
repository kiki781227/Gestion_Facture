import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/factures_page.dart';
import 'pages/compare_page.dart';
import 'pages/synthesis_page.dart';



void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FacturizerApp());
}

class FacturizerApp extends StatelessWidget {
  const FacturizerApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Facturizer',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,

        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontSize: 22, 
            fontWeight: FontWeight.bold
          ),
          titleLarge: TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.w600
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
          ),
        ),

        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(vertical: 16),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ),

        cardTheme: CardThemeData(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 1,
          surfaceTintColor: Colors.transparent,
        ),
      ),

      routes: {
        "/factures": (context) => const FacturesPage(),
        "/compare": (context) => const ComparePage(),
        "/synthesis": (context) => const SynthesisPage(),
      },
      
      home: const HomePage(),
    );
  }
}
