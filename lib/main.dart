import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/quote_provider.dart';
import 'screens/quote_form_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProductQuoteApp());
}

class ProductQuoteApp extends StatelessWidget {
  const ProductQuoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => QuoteProvider()..loadSavedQuotes(),
      child: Consumer<QuoteProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Product Quote Builder',
            theme: ThemeData(
              brightness: provider.appBrightness,
              scaffoldBackgroundColor: provider.appBrightness == Brightness.dark
                  ? const Color(0xFF0B0B0B)
                  : const Color(0xFFF4F8FB),
              appBarTheme: AppBarTheme(
                backgroundColor: provider.appBrightness == Brightness.dark
                    ? const Color(0xFF121212)
                    : const Color(0xFF0A62A7),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              useMaterial3: false,
            ),
            home: const QuoteFormScreen(),
          );
        },
      ),
    );
  }
}
