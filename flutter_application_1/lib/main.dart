import 'package:flutter/material.dart';
import 'pages/dashboard_page.dart';
import 'pages/host/edit_page.dart'; 
import 'pages/data_absen_page.dart'; 

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi Host',
      theme: ThemeData.dark(),
      initialRoute: '/',
      routes: {
        '/': (context) => const DashboardPage(),
        '/edit-host': (context) => const EditHostPage(),
        '/data_absen_page': (context) => const DataAbsenPage(),
      },
    );
  }
}
