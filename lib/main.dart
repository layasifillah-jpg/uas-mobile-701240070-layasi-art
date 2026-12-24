import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/lukisan_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LukisanProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Layasi Art',
        theme: ThemeData(primarySwatch: Colors.brown, useMaterial3: false),
        home: const HomeScreen(),
      ),
    );
  }
}