import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/glass_theme.dart';
import 'core/l10n/app_localizations.dart';
import 'features/home/screens/main_tab_screen.dart';
import 'services/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive before running the app
  await HiveService.init();
  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  
  runApp(const ProviderScope(child: BataqatiApp()));
}

class BataqatiApp extends ConsumerStatefulWidget {
  const BataqatiApp({super.key});
  
  @override
  ConsumerState<BataqatiApp> createState() => _BataqatiAppState();
}

class _BataqatiAppState extends ConsumerState<BataqatiApp> with WidgetsBindingObserver {
  Locale _locale = Locale(HiveService.locale);
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  
  void _toggleLocale() {
    setState(() {
      _locale = _locale.languageCode == 'ar' 
        ? const Locale('en')
        : const Locale('ar');
    });
    // Save locale preference
    HiveService.setLocale(_locale.languageCode);
  }
  
  @override
  Widget build(BuildContext context) {
    final isArabic = _locale.languageCode == 'ar';
    
    return MaterialApp(
      title: 'Bataqati - بطاقاتي',
      debugShowCheckedModeBanner: false,
      theme: GlassTheme.lightTheme,
      darkTheme: GlassTheme.darkTheme,
      themeMode: ThemeMode.light,
      locale: _locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox(),
        );
      },
      home: MainTabScreen(toggleLocale: _toggleLocale, isArabic: isArabic),
    );
  }
}
