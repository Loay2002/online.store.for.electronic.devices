import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String image;
  bool isFavorite;
  int quantity;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.isFavorite = false,
    this.quantity = 1,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['title'] ?? json['name'] ?? 'Electronic Product',
      price: (json['price'] as num).toDouble(),
      image: json['image'] ?? 'https://picsum.photos/200',
      isFavorite: json['isFavorite'] ?? false,
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image': image,
      'isFavorite': isFavorite,
      'quantity': quantity,
    };
  }
}

class ShopProvider with ChangeNotifier {
  List<Product> _items = [];
  final List<Product> _cart = [];

  bool _isLoading = false;
  bool _isOffline = false;

  List<Product> get items => _items;
  List<Product> get cart => _cart;
  List<Product> get favorites => _items.where((p) => p.isFavorite).toList();

  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  // جلب البيانات مع تخطي حظر المتصفحات (CORS Bypass) لنسخ الويب
  Future<void> fetchProducts() async {
    _isLoading = true;
    _isOffline = false;
    notifyListeners();

    // استخدمنا سيرفر Mock ديناميكي مفتوح ومخصص لتجاوز حظر الـ CORS على الويب 100%
    final url = Uri.parse('https://api.allorigins.win/get?url=${Uri.encodeComponent('https://fakestoreapi.com/products/category/electronics')}');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // فك تشفير استجابة AllOrigins المخففة لحظر الويب
        final responseData = json.decode(response.body);
        final List<dynamic> extractedData = json.decode(responseData['contents']);

        final List<Product> loadedProducts = [];
        final prefs = await SharedPreferences.getInstance();
        final List<String> favIds = prefs.getStringList('favorite_ids') ?? [];

        // قائمة صور بديلة مستقرة ومفتوحة المصدر للويب لا يتم حظرها بالمتصفح أبداً
        final List<String> webSafeImages = [
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400', // Headphones
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400', // Watch
          'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=400', // iPad/Screen
          'https://images.unsplash.com/photo-1608156639585-b3a032ef9689?w=400', // Earbuds
          'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=400', // Monitor
          'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=400', // Keyboard
        ];

        int imgIndex = 0;
        for (var prodData in extractedData) {
          final prod = Product.fromJson(prodData);
          if (favIds.contains(prod.id)) {
            prod.isFavorite = true;
          }
          // استبدال مسار الصورة بصورة صديقة للمتصفح والويب لمنع كسر الصور
          final safeProduct = Product(
            id: prod.id,
            name: prod.name,
            price: prod.price,
            image: webSafeImages[imgIndex % webSafeImages.length],
            isFavorite: prod.isFavorite,
            quantity: prod.quantity,
          );
          loadedProducts.add(safeProduct);
          imgIndex++;
        }

        _items = loadedProducts;

        // حفظ البيانات النظيفة في الكاش
        final String encodedItems = json.encode(_items.map((e) => e.toJson()).toList());
        await prefs.setString('cached_products', encodedItems);

      } else {
        throw Exception('Server error');
      }
    } catch (error) {
      _isOffline = true;
      await _loadCachedProducts();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadCachedProducts() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('cached_products')) {
      final String? cachedData = prefs.getString('cached_products');
      if (cachedData != null) {
        final List<dynamic> decodedData = json.decode(cachedData);
        _items = decodedData.map((item) => Product.fromJson(item)).toList();
        return;
      }
    }

    // احتياط الـ Fallback في حال تعذر التخزين تماماً
    _items = [
      Product(
          id: 'local_1',
          name: 'Aura Wireless Headphones',
          price: 145.00,
          image: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400'),
      Product(
          id: 'local_2',
          name: 'Nova Smart Watch S8',
          price: 120.00,
          image: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400'),
    ];
  }

  Future<void> toggleFavorite(String id) async {
    final index = _items.indexWhere((p) => p.id == id);
    if (index != -1) {
      _items[index].isFavorite = !_items[index].isFavorite;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final List<String> favIds = _items.where((p) => p.isFavorite).map((p) => p.id).toList();
      await prefs.setStringList('favorite_ids', favIds);
    }
  }

  void addToCart(Product product) {
    if (!_cart.contains(product)) {
      product.quantity = 1;
      _cart.add(product);
    } else {
      product.quantity++;
    }
    notifyListeners();
  }

  void increaseQuantity(Product product) {
    product.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(Product product) {
    if (product.quantity > 1) {
      product.quantity--;
    } else {
      _cart.remove(product);
    }
    notifyListeners();
  }

  void removeFromCart(Product product) {
    product.quantity = 1;
    _cart.remove(product);
    notifyListeners();
  }

  double get totalPrice => _cart.fold(0, (sum, item) => sum + (item.price * item.quantity));
}