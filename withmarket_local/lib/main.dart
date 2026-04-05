import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cartStore = CartStore();
  await cartStore.load();
  runApp(WithMarketLocalApp(cartStore: cartStore));
}

class WithMarketLocalApp extends StatelessWidget {
  const WithMarketLocalApp({super.key, required this.cartStore});

  final CartStore cartStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WITHMARKET Local',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C47FF),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
      ),
      home: MainShell(cartStore: cartStore),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.cartStore});

  final CartStore cartStore;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(cartStore: widget.cartStore),
      CartScreen(cartStore: widget.cartStore),
      const MyScreen(),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        height: 72,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: '홈'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_rounded), label: '장바구니'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: '마이'),
        ],
        onDestinationSelected: (index) => setState(() => currentIndex = index),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.cartStore});

  final CartStore cartStore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';
  String selectedCategory = '전체';

  @override
  Widget build(BuildContext context) {
    final filtered = products.where((item) {
      final matchesQuery = item.name.toLowerCase().contains(query.trim().toLowerCase());
      final matchesCategory = selectedCategory == '전체' || item.category == selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'WITHMARKET',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
                      ),
                      const Spacer(),
                      ListenableBuilder(
                        listenable: widget.cartStore,
                        builder: (context, _) {
                          return Badge(
                            label: Text('${widget.cartStore.totalCount}'),
                            isLabelVisible: widget.cartStore.totalCount > 0,
                            child: const Icon(Icons.shopping_bag_outlined, size: 28),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _MainBanner(),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      hintText: '원하는 상품을 검색해보세요',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) => setState(() => query = value),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, index) {
                        final category = categories[index];
                        final selected = category == selectedCategory;
                        return ChoiceChip(
                          selected: selected,
                          label: Text(category),
                          onSelected: (_) => setState(() => selectedCategory = category),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '추천 상품 ${filtered.length}개',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final product = filtered[index];
                  return _ProductCard(
                    product: product,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(
                            product: product,
                            cartStore: widget.cartStore,
                          ),
                        ),
                      );
                    },
                    onAdd: () async {
                      await widget.cartStore.add(product.id);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${product.name} 장바구니에 추가됨')),
                      );
                    },
                  );
                },
                childCount: filtered.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MainBanner extends StatelessWidget {
  const _MainBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF6C47FF), Color(0xFF8A6CFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '오늘의 특가',
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                Text(
                  '최대 70% 할인\n로컬 쇼핑 체험',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Text('🛍️', style: TextStyle(fontSize: 54)),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x11000000), blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: product.bgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(product.emoji, style: const TextStyle(fontSize: 44)),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.tag,
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(product.category, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    '${product.price.toStringAsFixed(0)}원',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onAdd,
                    borderRadius: BorderRadius.circular(8),
                    child: Ink(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEE9FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.cartStore,
  });

  final Product product;
  final CartStore cartStore;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('상품 상세')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                color: product.bgColor,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(product.emoji, style: const TextStyle(fontSize: 96)),
            ),
            const SizedBox(height: 16),
            Text(product.category, style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 6),
            Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              '${product.price.toStringAsFixed(0)}원',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900, color: const Color(0xFF6C47FF)),
            ),
            const SizedBox(height: 12),
            Text(product.description),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await cartStore.add(product.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('장바구니에 담았습니다.')),
                      );
                    },
                    child: const Text('장바구니'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await cartStore.add(product.id);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    child: const Text('바로 담기'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cartStore});

  final CartStore cartStore;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: cartStore,
        builder: (_, __) {
          final entries = cartStore.items.entries.toList();
          final totalPrice = entries.fold<double>(
            0,
            (sum, entry) => sum + (productById(entry.key)?.price ?? 0) * entry.value,
          );

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.receipt_long_rounded),
                    const SizedBox(width: 8),
                    Text('총 ${cartStore.totalCount}개'),
                    const Spacer(),
                    Text(
                      '${totalPrice.toStringAsFixed(0)}원',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? const Center(child: Text('장바구니가 비어있습니다.'))
                    : ListView.builder(
                        itemCount: entries.length,
                        itemBuilder: (_, index) {
                          final entry = entries[index];
                          final product = productById(entry.key);
                          if (product == null) return const SizedBox.shrink();

                          return Container(
                            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: product.bgColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(product.emoji, style: const TextStyle(fontSize: 26)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 4),
                                      Text('${product.price.toStringAsFixed(0)}원'),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => cartStore.decrease(product.id),
                                      icon: const Icon(Icons.remove_circle_outline),
                                    ),
                                    Text('${entry.value}'),
                                    IconButton(
                                      onPressed: () => cartStore.increase(product.id),
                                      icon: const Icon(Icons.add_circle_outline),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: entries.isEmpty
                        ? null
                        : () {
                            showDialog<void>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('주문 완료'),
                                content: const Text('실제 결제 없이 로컬 주문만 처리되었습니다.'),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      cartStore.clear();
                                      Navigator.pop(context);
                                    },
                                    child: const Text('확인'),
                                  ),
                                ],
                              ),
                            );
                          },
                    child: const Text('주문하기'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('내 로컬 상점', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                SizedBox(height: 8),
                Text('로그인 없이 이 기기에서만 사용하는 쇼핑앱입니다.'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _MyMenuTile(icon: Icons.inventory_2_outlined, title: '주문 내역 (로컬)'),
          const _MyMenuTile(icon: Icons.favorite_border, title: '찜 목록 (추가 가능)'),
          const _MyMenuTile(icon: Icons.settings_outlined, title: '앱 설정'),
        ],
      ),
    );
  }
}

class _MyMenuTile extends StatelessWidget {
  const _MyMenuTile({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.emoji,
    required this.category,
    required this.tag,
    required this.bgColor,
  });

  final String id;
  final String name;
  final double price;
  final String description;
  final String emoji;
  final String category;
  final String tag;
  final Color bgColor;
}

class CartStore extends ChangeNotifier {
  static const _storageKey = 'cart_items';

  final Map<String, int> _items = {};

  Map<String, int> get items => Map.unmodifiable(_items);

  int get totalCount => _items.values.fold(0, (sum, count) => sum + count);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _items
      ..clear()
      ..addEntries(decoded.entries.map((e) => MapEntry(e.key, e.value as int)));
    notifyListeners();
  }

  Future<void> add(String productId) async {
    _items.update(productId, (old) => old + 1, ifAbsent: () => 1);
    await _save();
    notifyListeners();
  }

  Future<void> increase(String productId) async {
    _items.update(productId, (old) => old + 1, ifAbsent: () => 1);
    await _save();
    notifyListeners();
  }

  Future<void> decrease(String productId) async {
    final current = _items[productId] ?? 0;
    if (current <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = current - 1;
    }
    await _save();
    notifyListeners();
  }

  Future<void> clear() async {
    _items.clear();
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_items));
  }
}

const categories = ['전체', '의류', '신발', '가방', '리빙', '디지털'];

const products = [
  Product(
    id: 'p1',
    name: '데일리 맨투맨',
    price: 29000,
    description: '부드러운 소재의 기본 맨투맨입니다. 가벼운 외출룩으로 좋아요.',
    emoji: '👕',
    category: '의류',
    tag: 'BEST',
    bgColor: Color(0xFFFFF0D9),
  ),
  Product(
    id: 'p2',
    name: '와이드 팬츠',
    price: 39000,
    description: '편안한 핏의 와이드 팬츠입니다. 허리 밴딩으로 착용감이 좋아요.',
    emoji: '👖',
    category: '의류',
    tag: 'NEW',
    bgColor: Color(0xFFE8F5FF),
  ),
  Product(
    id: 'p3',
    name: '러닝 스니커즈',
    price: 69000,
    description: '가볍고 쿠션감 좋은 운동화입니다. 데일리와 러닝 모두 추천!',
    emoji: '👟',
    category: '신발',
    tag: 'HOT',
    bgColor: Color(0xFFEFEAFF),
  ),
  Product(
    id: 'p4',
    name: '미니 크로스백',
    price: 35000,
    description: '가볍게 들고 다니기 좋은 미니백입니다. 수납 포켓이 있어 실용적입니다.',
    emoji: '👜',
    category: '가방',
    tag: '추천',
    bgColor: Color(0xFFFFEBF1),
  ),
  Product(
    id: 'p5',
    name: '캠핑 머그컵',
    price: 12000,
    description: '집/야외 어디서나 쓰기 좋은 머그컵입니다. 선물용으로도 좋아요.',
    emoji: '☕',
    category: '리빙',
    tag: '가성비',
    bgColor: Color(0xFFE9FFF5),
  ),
  Product(
    id: 'p6',
    name: '무선 블루투스 이어폰',
    price: 59000,
    description: '가벼운 생활방수 지원 이어폰입니다. 통화/음악 모두 선명해요.',
    emoji: '🎧',
    category: '디지털',
    tag: '인기',
    bgColor: Color(0xFFFFF6E8),
  ),
];

Product? productById(String id) {
  for (final p in products) {
    if (p.id == id) return p;
  }
  return null;
}
