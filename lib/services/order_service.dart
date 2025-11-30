import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

class OrderService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> createOrder(Order order) async {
    try {
      // Insert order
      final orderResponse = await _supabase
          .from('orders')
          .insert(order.toJson())
          .select()
          .single();

      final orderId = orderResponse['id'] as String;

      // Insert order items
      final orderItems = order.items.map((item) => {
        'order_id': orderId,
        'menu_id': item.menu.id,
        'quantity': item.quantity,
        'price': item.menu.price,
      }).toList();

      await _supabase.from('order_items').insert(orderItems);

      return orderId;
    } catch (e) {
      print('Error creating order: $e');
      throw Exception('Failed to create order');
    }
  }

  Future<List<Order>> getUserOrders(String userId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('''
            *,
            order_items (
              quantity,
              price,
              menus (*)
            )
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Order.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  Future<Order?> getOrderById(String orderId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('''
            *,
            order_items (
              quantity,
              price,
              menus (*)
            )
          ''')
          .eq('id', orderId)
          .single();

      return Order.fromJson(response);
    } catch (e) {
      print('Error fetching order: $e');
      return null;
    }
  }
}