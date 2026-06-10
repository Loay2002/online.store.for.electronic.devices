import 'package:flutter/material.dart';

class CategoryItem {
  final String title;
  final IconData icon;
  final Color color;

  const CategoryItem({
    required this.title,
    required this.icon,
    required this.color,
  });
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // قائمة التصنيفات المصححة بأيقونات متوفرة في فلاتر
    final List<CategoryItem> categories = [
      const CategoryItem(title: 'Electronics', icon: Icons.devices, color: Colors.blue),
      const CategoryItem(title: 'Fashion', icon: Icons.checkroom, color: Colors.pink),
      const CategoryItem(title: 'Sports', icon: Icons.sports_soccer, color: Colors.green),
      const CategoryItem(title: 'Perfumes', icon: Icons.opacity, color: Colors.purple), // تم تصحيح الأيقونة هنا
      const CategoryItem(title: 'Makeup', icon: Icons.face, color: Colors.orange),
      const CategoryItem(title: 'Devices', icon: Icons.laptop_mac, color: Colors.teal),
    ];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemBuilder: (ctx, i) {
                  final cat = categories[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                      // تم تصحيح طريقة كتابة الحدود هنا باستخدام Border.all
                      border: Border.all(
                        color: cat.color.withOpacity(0.4),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cat.icon, size: 40, color: cat.color),
                        const SizedBox(height: 12),
                        Text(
                          cat.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}