import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'env.dart';
import 'products_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: Env.supabaseUrl, // ✅ https://wunlqosgqjbcbkcxpcjt.supabase.co
    anonKey: Env
        .supabaseAnonKey, // ✅ Public anon key (eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Ind1bmxxb3NncWpiY2JrY3hwY2p0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIwMTE4NjUsImV4cCI6MjA3NzU4Nzg2NX0.hq9gSGi_SDZ22i1-AMhhYzhzZj6AGv8N8zNe4BVLCUg)
  );

  runApp(MadrasiApp());
}

class MadrasiApp extends StatelessWidget {
  const MadrasiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Madrasi Store',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      home: const ProductsScreen(),
    );
  }
}
