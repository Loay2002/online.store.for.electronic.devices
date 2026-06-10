import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'shop_provider.dart';
import 'categories_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // استدعاء جلب البيانات من الـ API فور بدء التطبيق (تلبية لتمرين 1)
    Future.delayed(Duration.zero, () {
      Provider.of<ShopProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final shop = Provider.of<ShopProvider>(context);

    final List<Widget> screens = [
      const ProductGrid(),
      const CategoriesScreen(),
      const FavoriteScreen(),
      const CartScreen()
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ELECTRONICS STORE'),
        centerTitle: true,
        elevation: 0,
        // زر لتحديث البيانات يدوياً وإعادة الاتصال بالـ API
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => shop.fetchProducts(),
          )
        ],
      ),
      body: Column(
        children: [
          // إظهار شريط تحذيري عند العمل في وضع الأوفلاين (تلبية لتمرين 3)
          if (shop.isOffline)
            Container(
              width: double.infinity,
              color: Colors.orange.withOpacity(0.9),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, size: 18, color: Colors.black),
                  SizedBox(width: 8),
                  Text(
                    'Offline Mode - Showing cached data',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),

          // عرض المحتوى الأساسي أو مؤشر التحميل (تلبية لتمرين 1)
          Expanded(
            child: shop.isLoading
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.deepPurpleAccent),
                  SizedBox(height: 16),
                  Text('Fetching fresh products...', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
                : screens[_index],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepPurpleAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
        ],
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = Provider.of<ShopProvider>(context);

    if (shop.items.isEmpty) {
      return const Center(child: Text('No products available.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: shop.items.length,
      itemBuilder: (ctx, i) {
        final p = shop.items[i];
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  // جلب الصورة الحية القادمة من رابط الـ API بشكل ديناميكي
                  child: Image.network(
                    p.image,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              const SizedBox(height: 4),
              Text('\$${p.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(p.isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                    onPressed: () => shop.toggleFavorite(p.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_shopping_cart, color: Colors.blue),
                    onPressed: () => shop.addToCart(p),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = Provider.of<ShopProvider>(context);
    final favs = shop.favorites;

    return favs.isEmpty
        ? const Center(child: Text('No Favorites Saved'))
        : ListView.builder(
      itemCount: favs.length,
      itemBuilder: (ctx, i) => ListTile(
        leading: Image.network(favs[i].image, width: 50, height: 50, fit: BoxFit.contain),
        title: Text(favs[i].name),
        subtitle: Text('\$${favs[i].price.toStringAsFixed(2)}'),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.redAccent),
          onPressed: () => shop.toggleFavorite(favs[i].id),
        ),
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = Provider.of<ShopProvider>(context);
    return Column(
      children: [
        Expanded(
          child: shop.cart.isEmpty
              ? const Center(child: Text('Your Cart is Empty'))
              : ListView.builder(
            itemCount: shop.cart.length,
            itemBuilder: (ctx, i) {
              final item = shop.cart[i];
              return ListTile(
                leading: Image.network(item.image, width: 50, height: 50, fit: BoxFit.contain),
                title: Text(item.name),
                subtitle: Text('\$${(item.price * item.quantity).toStringAsFixed(2)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.orange),
                      onPressed: () => shop.decreaseQuantity(item),
                    ),
                    Text(
                      '${item.quantity}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                      onPressed: () => shop.increaseQuantity(item),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => shop.removeFromCart(item),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Colors.white12, width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Account:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('\$${shop.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}