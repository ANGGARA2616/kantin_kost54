import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/menu_model.dart';

class AdminService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Create new menu
  Future<Menu> createMenu(Menu menu) async {
    try {
      final response = await _supabase
          .from('menus')
          .insert(menu.toJson())
          .select()
          .single();

      return Menu.fromJson(response);
    } catch (e) {
      print('Error creating menu: $e');
      throw Exception('Failed to create menu');
    }
  }

  // Update menu
  Future<Menu> updateMenu(Menu menu) async {
    try {
      final response = await _supabase
          .from('menus')
          .update(menu.toJson())
          .eq('id', menu.id)
          .select()
          .single();

      return Menu.fromJson(response);
    } catch (e) {
      print('Error updating menu: $e');
      throw Exception('Failed to update menu');
    }
  }

  // Delete menu
  Future<void> deleteMenu(String menuId) async {
    try {
      await _supabase
          .from('menus')
          .delete()
          .eq('id', menuId);
    } catch (e) {
      print('Error deleting menu: $e');
      throw Exception('Failed to delete menu');
    }
  }

  // Toggle menu availability
  Future<void> toggleMenuAvailability(String menuId, bool isAvailable) async {
    try {
      await _supabase
          .from('menus')
          .update({'is_available': isAvailable})
          .eq('id', menuId);
    } catch (e) {
      print('Error toggling menu availability: $e');
      throw Exception('Failed to update menu availability');
    }
  }

  // Get all orders for admin
  Future<List<dynamic>> getAllOrders() async {
    try {
      final response = await _supabase
          .from('orders')
          .select('''
            *,
            order_items (
              quantity,
              price,
              menus (*)
            ),
            profiles:user_id (
              name,
              email
            )
          ''')
          .order('created_at', ascending: false);

      return response;
    } catch (e) {
      print('Error fetching all orders: $e');
      return [];
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _supabase
          .from('orders')
          .update({'status': status})
          .eq('id', orderId);
    } catch (e) {
      print('Error updating order status: $e');
      throw Exception('Failed to update order status');
    }
  }
}