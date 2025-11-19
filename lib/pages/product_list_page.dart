import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';
import 'product_detail_page.dart';
import 'cart_api_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Product>> _futureProducts;

  @override
  void initState() {
    super.initState();
    _futureProducts = ProductService.fetchProducts();
  }

  // ===== ADD TO CART API =====
  Future<void> _addToCart(Product product) async {
    try {
      await CartService.addToCart(product.id);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${product.name} ditambahkan ke keranjang (API)")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menambah ke cart: $e")),
      );
    }
  }

  // ===== OPEN CART PAGE =====
  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartApiPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: _openCart,
          ),
        ],
      ),

      body: FutureBuilder<List<Product>>(
        future: _futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final products = snapshot.data ?? [];

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  title: Text(p.name),
                  subtitle: Text("Rp ${p.price.toStringAsFixed(0)}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // === DETAIL BUTTON ===
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailPage(productId: p.id),
                            ),
                          );
                        },
                        child: const Text('Detail'),
                      ),

                      const SizedBox(width: 8),

                      // === ADD TO CART BUTTON ===
                      ElevatedButton(
                        onPressed: () => _addToCart(p),
                        child: const Text('Tambah'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
