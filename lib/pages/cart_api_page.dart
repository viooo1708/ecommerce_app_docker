import 'package:flutter/material.dart';
import '../services/cart_service.dart';

class CartApiPage extends StatefulWidget {
  const CartApiPage({super.key});

  @override
  State<CartApiPage> createState() => _CartApiPageState();
}

class _CartApiPageState extends State<CartApiPage> {
  late Future<List<dynamic>> _cartFuture;

  @override
  void initState() {
    super.initState();
    _cartFuture = CartService.fetchCart();
  }

  void refreshCart() {
    setState(() {
      _cartFuture = CartService.fetchCart();
    });
  }

  Future<void> _confirmDelete(int id) async {
    final bool? result = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Hapus Item"),
          content: const Text("Apakah kamu yakin ingin menghapus item ini?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Batal"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Hapus", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await CartService.deleteCartItem(id);
      refreshCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart API')),
      body: FutureBuilder(
        future: _cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text("Error: ${snapshot.error}"),
            );
          }

          final carts = snapshot.data! as List;

          // Jika cart kosong
          if (carts.isEmpty) {
            return const Center(
              child: Text(
                "Keranjang masih kosong",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => refreshCart(),
            child: ListView.builder(
              itemCount: carts.length,
              itemBuilder: (context, index) {
                final c = carts[index];

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(c['qty'].toString()),
                    ),
                    title: Text("Product ID: ${c['product_id']}"),
                    subtitle: Text("Quantity: ${c['qty']}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(c['id']),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
