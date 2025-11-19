import 'package:http/http.dart' as http;
import 'dart:convert';

class CartService {
  static const baseUrl = "http://192.168.18.65:8000"; // URL Cart Microservice Lumen

  // ===============================
  // GET ALL CART
  // ===============================
  static Future<List<dynamic>> fetchCart() async {
    final response = await http.get(Uri.parse('$baseUrl/cart'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Gagal memuat data cart (${response.statusCode})");
    }
  }

  // ===============================
  // ADD TO CART
  // ===============================
  static Future<bool> addToCart(int productId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/cart'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        "product_id": productId,
        "user_id": 1,
        "qty": 1,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return true;
    } else {
      print("Error addToCart: ${response.body}");
      return false;
    }
  }

  // ===============================
  // GET CART DETAIL
  // ===============================
  static Future<Map<String, dynamic>> fetchCartDetail(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/cart/$id'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Gagal memuat detail cart (${response.statusCode})");
    }
  }

  // ===============================
  // DELETE CART ITEM
  // ===============================
  static Future<bool> deleteCartItem(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/cart/$id'));

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      print("Error deleteCartItem: ${response.body}");
      return false;
    }
  }
}
