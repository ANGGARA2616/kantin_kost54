import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/menu_model.dart';

class MenuService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Menu>> getMenus() async {
    try {
      final response = await _supabase
          .from('menus')
          .select('*')
          .eq('is_available', true)
          .order('name');

      return (response as List).map((json) => Menu.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching menus: $e');
      return [];
    }
  }

  Future<Menu?> getMenuById(String id) async {
    try {
      final response = await _supabase
          .from('menus')
          .select('*')
          .eq('id', id)
          .single();

      return Menu.fromJson(response);
    } catch (e) {
      print('Error fetching menu: $e');
      return null;
    }
  }

  Future<List<Menu>> searchMenus(String query) async {
    try {
      final response = await _supabase
          .from('menus')
          .select('*')
          .ilike('name', '%$query%')
          .eq('is_available', true);

      return (response as List).map((json) => Menu.fromJson(json)).toList();
    } catch (e) {
      print('Error searching menus: $e');
      return [];
    }
  }
}