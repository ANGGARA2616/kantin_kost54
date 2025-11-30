import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider with ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  bool _isLoading = false;
  bool _isAuthenticated = false;
  User? _currentUser;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  User? get currentUser => _currentUser;

  bool get isAdmin {
    if (_currentUser?.email == null) return false;
    final email = _currentUser!.email!.toLowerCase();
    return email == 'admin@kantin.com' || 
           email == 'admin@gmail.com' ||
           email.contains('admin') ||
           email == 'anggara2616@gmail.com';
  }

  AuthProvider() {
    _checkAuthState();
  }

  void _checkAuthState() {
    _isAuthenticated = _supabase.auth.currentUser != null;
    _currentUser = _supabase.auth.currentUser;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        _isAuthenticated = true;
        _currentUser = response.user;
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ TAMBAH METHOD REGISTER YANG HILANG
  Future<bool> register(String email, String password, String name) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      if (response.user != null) {
        _isAuthenticated = true;
        _currentUser = response.user;
        return true;
      }
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ PERBAIKI METHOD LOGOUT
  Future<void> logout() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Beri delay kecil untuk memberi feedback visual
      await Future.delayed(Duration(milliseconds: 500));
      
      await _supabase.auth.signOut();
      
      _isAuthenticated = false;
      _currentUser = null;
      
    } catch (e) {
      print('Logout error: $e');
      rethrow; // Lempar error ke caller
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}