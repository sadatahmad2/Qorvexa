import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:brandsip/theme/app_theme.dart';
import 'package:brandsip/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://gbyjwnjvvctpgditgutm.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdieWp3bmp2dmN0cGdkaXRndXRtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkxMDc0MzgsImV4cCI6MjA5NDY4MzQzOH0.uDNQS7xrWEMGQo5RHgK0_CxTg__6jovNe-o8dxSVirE',
  );

  runApp(const QorvexaApp());
}

class QorvexaApp extends StatelessWidget {
  const QorvexaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qorvexa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
