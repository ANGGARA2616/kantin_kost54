import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/cart_provider.dart';
import 'providers/auth_provider.dart';
import 'pages/admin/admin_dashboard.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  
  await Supabase.initialize(
    url: 'https://qrielynkxjnddygxzgsi.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFyaWVseW5reGpuZGR5Z3h6Z3NpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ0OTAzMDYsImV4cCI6MjA4MDA2NjMwNn0.OVurRNOfQiSNQCby1WBjLIMhM3OSGJlwsoOtim81huA',
  );
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Kantin Kost 54',
        theme: ThemeData(
          primaryColor: Colors.blue[800],
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: Colors.blue,
          ).copyWith(
            secondary: Colors.orange,
          ),
          fontFamily: 'Poppins',
        ),
        home: AuthWrapper(),
        debugShowCheckedModeBanner: false,
        routes: {
          '/admin': (context) => AdminDashboard(),}
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    if (authProvider.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    return authProvider.isAuthenticated ? HomePage() : LoginPage();
  }
}