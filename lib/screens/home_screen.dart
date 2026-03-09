import 'package:flutter/material.dart';
import 'package:newrelic_mobile/newrelic_mobile.dart';
import '../services/analytics_service.dart';
import '../models/cart.dart';

class HomeScreen extends StatefulWidget {
  final Cart cart;
  const HomeScreen({super.key, required this.cart});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Product> _products = [
    Product(
      id: '1',
      name: 'プレミアムコーヒー',
      price: 1200,
      imageUrl:
          'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=200',
    ),
    Product(
      id: '2',
      name: 'オーガニックティー',
      price: 800,
      imageUrl:
          'https://images.unsplash.com/photo-1597481499750-3e6b22637e12?w=200',
    ),
    Product(
      id: '3',
      name: 'ハンドメイドクッキー',
      price: 500,
      imageUrl:
          'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=200',
    ),
  ];

  void _addToCart(Product product) {
    setState(() {
      widget.cart.addItem(product);
    });

    // かごに追加アクションを記録
    AnalyticsService.instance.logEvent(
      'ecommerce',
      eventName: 'add_to_cart',
      attributes: {
        'product_id': product.id,
        'product_name': product.name,
        'price': product.price,
      },
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} をかごに追加しました'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _logout() {
    // ログアウトアクションを記録
    AnalyticsService.instance.logEvent('auth', eventName: 'logout');
    Navigator.of(context).pushReplacementNamed('/');
  }

  void _triggerCrash() {
    NewrelicMobile.instance.crashNow(name: "Test Crash Button");
  }

  void _triggerException() {
    throw Exception("テスト用の例外エラーが発生しました");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ECストア'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  // カート画面へ
                },
              ),
              if (widget.cart.totalCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${widget.cart.totalCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'ログアウト',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _triggerCrash,
                  icon: const Icon(Icons.bug_report),
                  label: const Text('クラッシュ'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _triggerException,
                  icon: const Icon(Icons.error_outline),
                  label: const Text('例外発生'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.image),
                                ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '¥${product.price.toInt()}',
                              style: TextStyle(
                                color: Colors.blue.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => _addToCart(product),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade700,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                ),
                                child: const Text('かごに追加'),
                              ),
                            ),
                          ],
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
    );
  }
}
