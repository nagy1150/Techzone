import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Created on your computer by: flutterfire configure
import 'firebase_options.dart';

late final FirebaseAuth auth;
late final FirebaseFirestore db;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  if (firebaseOptions.apiKey.startsWith('YOUR_')) {
    runApp(const FirebaseSetupApp());
    return;
  }
  try {
    await Firebase.initializeApp(options: firebaseOptions);
    auth = FirebaseAuth.instance;
    db = FirebaseFirestore.instance;
    runApp(const TechZoneApp());
  } catch (error) {
    runApp(FirebaseSetupApp(error: '$error'));
  }
}

class FirebaseSetupApp extends StatefulWidget {
  final String? error;
  const FirebaseSetupApp({super.key, this.error});

  @override
  State<FirebaseSetupApp> createState() => _FirebaseSetupAppState();
}

class _FirebaseSetupAppState extends State<FirebaseSetupApp> {
  bool demoMode = false;

  @override
  Widget build(BuildContext context) {
    if (demoMode) return const DemoTechZoneApp();
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TECHZONE Setup',
        home: Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 64, color: Colors.orange),
                    const SizedBox(height: 16),
                    Text('Firebase configuration required',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 12),
                    const Text(
                      'Run "flutterfire configure" to generate lib/firebase_options.dart '
                      'for your Firebase project, then restart the app.',
                    ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => setState(() => demoMode = true),
                          icon: const Icon(Icons.storefront),
                          label: const Text('Continue in demo mode'),
                        ),
                      ),
                      if (widget.error != null) ...[
                      const SizedBox(height: 16),
                        Text(widget.error!, style: const TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  }
}

class DemoTechZoneApp extends StatefulWidget {
  const DemoTechZoneApp({super.key});
  @override
  State<DemoTechZoneApp> createState() => _DemoTechZoneAppState();
}

class _DemoTechZoneAppState extends State<DemoTechZoneApp> {
  bool signedIn = false;
  String displayName = 'Demo User';

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TECHZONE Demo',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2056D9)),
          scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        ),
        home: signedIn
            ? DemoStoreShell(
                displayName: displayName,
                onSignOut: () => setState(() => signedIn = false),
              )
            : DemoAuthPage(onSignedIn: (name) => setState(() {
                  displayName = name;
                  signedIn = true;
                })),
      );
}

class DemoAuthPage extends StatefulWidget {
  final ValueChanged<String> onSignedIn;
  const DemoAuthPage({super.key, required this.onSignedIn});
  @override
  State<DemoAuthPage> createState() => _DemoAuthPageState();
}

class _DemoAuthPageState extends State<DemoAuthPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false;
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    setState(() => busy = true);
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      widget.onSignedIn(register ? name.text.trim() : 'Demo User');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.devices, size: 74, color: Color(0xFF2056D9)),
                    const SizedBox(height: 12),
                    Text('TECHZONE',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Demo mode - no Firebase account required',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 30),
                    if (register)
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(labelText: 'Full name'),
                        validator: (value) => (value ?? '').trim().length < 2 ? 'Enter your name' : null,
                      ),
                    if (register) const SizedBox(height: 12),
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch((value ?? '').trim())
                          ? null
                          : 'Enter a valid email',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                      validator: (value) => (value ?? '').length < 6 ? 'At least 6 characters' : null,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(register ? 'Sign up' : 'Log in'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => register = !register),
                      child: Text(register
                          ? 'Already have an account? Log in'
                          : 'New here? Create account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class DemoProduct {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String description;
  final String imageUrl;
  final num price;
  final int stock;

  const DemoProduct({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.stock,
  });
}

class DemoStoreShell extends StatefulWidget {
  final String displayName;
  final VoidCallback onSignOut;
  const DemoStoreShell({super.key, required this.displayName, required this.onSignOut});
  @override
  State<DemoStoreShell> createState() => _DemoStoreShellState();
}

class _DemoStoreShellState extends State<DemoStoreShell> {
  int selected = 0;
  List<DemoProduct> products = [];
  final Map<String, int> cart = {};
  final Set<String> favorites = {};
  final List<Map<String, dynamic>> orders = [];
  bool loading = true;
  String profileName = '';

  @override
  void initState() {
    super.initState();
    profileName = widget.displayName;
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      final json = await rootBundle.loadString('sample_products.json');
      final rows = jsonDecode(json) as List<dynamic>;
      products = rows.map((row) {
        final data = Map<String, dynamic>.from(row as Map);
        return DemoProduct(
          id: '${data['id']}',
          name: '${data['name']}',
          brand: '${data['brand']}',
          category: '${data['category']}',
          description: '${data['description']}',
          imageUrl: '${data['imageUrl']}',
          price: asNum(data['price']),
          stock: asNum(data['stock']).toInt(),
        );
      }).toList();
    } catch (_) {
      products = [];
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  DemoProduct? findProduct(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  void addToCart(DemoProduct product) {
    final quantity = cart[product.id] ?? 0;
    if (quantity >= product.stock) {
      notice(context, 'Maximum available quantity reached');
      return;
    }
    setState(() => cart[product.id] = quantity + 1);
    notice(context, '${product.name} added to cart');
  }

  void toggleFavorite(DemoProduct product) {
    setState(() {
      if (favorites.contains(product.id)) {
        favorites.remove(product.id);
      } else {
        favorites.add(product.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final pages = [
      DemoShopPage(products: products, cart: cart, onAdd: addToCart),
      DemoFavoritesPage(
        products: products,
        favorites: favorites,
        onToggle: toggleFavorite,
        onAdd: addToCart,
      ),
      DemoCartPage(
        products: products,
        cart: cart,
        onChange: (id, quantity) => setState(() {
          if (quantity <= 0) {
            cart.remove(id);
          } else {
            cart[id] = quantity;
          }
        }),
        onCheckout: () => setState(() {
          num total = 0;
          final items = <Map<String, dynamic>>[];
          cart.forEach((id, quantity) {
            final product = findProduct(id);
            if (product != null) {
              total += product.price * quantity;
              items.add({
                'name': product.name,
                'quantity': quantity,
                'price': product.price,
              });
            }
          });
          if (items.isNotEmpty) {
            orders.insert(0, {'items': items, 'total': total});
            cart.clear();
          }
        }),
      ),
      DemoOrdersPage(orders: orders),
      DemoProfilePage(
        name: profileName,
        email: 'demo@techzone.local',
        onNameChanged: (name) => setState(() => profileName = name),
        onSignOut: widget.onSignOut,
      ),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: selected, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (index) => setState(() => selected = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class DemoShopPage extends StatefulWidget {
  final List<DemoProduct> products;
  final Map<String, int> cart;
  final ValueChanged<DemoProduct> onAdd;
  const DemoShopPage({super.key, required this.products, required this.cart, required this.onAdd});
  @override
  State<DemoShopPage> createState() => _DemoShopPageState();
}

class _DemoShopPageState extends State<DemoShopPage> {
  String query = '';
  String category = 'All';
  String sort = 'Featured';

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All',
      ...{for (final product in widget.products) product.category},
    ];
    final shown = widget.products.where((product) {
      final matchesCategory = category == 'All' || product.category == category;
      final haystack =
          '${product.name} ${product.brand} ${product.category} ${product.description}'.toLowerCase();
      return matchesCategory && haystack.contains(query.toLowerCase());
    }).toList();
    if (sort == 'Price: low to high') {
      shown.sort((a, b) => a.price.compareTo(b.price));
    } else if (sort == 'Price: high to low') {
      shown.sort((a, b) => b.price.compareTo(a.price));
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TECHZONE',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                const Text('Phones, gaming gear & smart tech'),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) => setState(() => query = value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search tech products...',
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories
                        .map((value) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(value),
                                selected: category == value,
                                onSelected: (_) => setState(() => category = value),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: DropdownButton<String>(
                    value: sort,
                    items: ['Featured', 'Price: low to high', 'Price: high to low']
                        .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                        .toList(),
                    onChanged: (value) => setState(() => sort = value!),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (shown.isEmpty)
          const SliverFillRemaining(child: Center(child: Text('No products found')))
        else
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.crossAxisExtent > 900
                    ? 4
                    : constraints.crossAxisExtent > 580
                        ? 3
                        : 2;
                return SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    childAspectRatio: 0.65,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = shown[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: Center(child: productImage(product.imageUrl))),
                              Text('${product.category} • ${product.brand}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              Text(product.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(money(product.price),
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2056D9))),
                              const SizedBox(height: 6),
                              FilledButton.tonal(
                                onPressed: product.stock <= 0 ? null : () => widget.onAdd(product),
                                child: const Text('Add to cart'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: shown.length,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class DemoFavoritesPage extends StatelessWidget {
  final List<DemoProduct> products;
  final Set<String> favorites;
  final ValueChanged<DemoProduct> onToggle;
  final ValueChanged<DemoProduct> onAdd;
  const DemoFavoritesPage({
    super.key,
    required this.products,
    required this.favorites,
    required this.onToggle,
    required this.onAdd,
  });
  @override
  Widget build(BuildContext context) {
    final saved = products.where((product) => favorites.contains(product.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: saved.isEmpty
          ? const Center(child: Text('Your wishlist is empty'))
          : ListView.builder(
              itemCount: saved.length,
              itemBuilder: (context, index) {
                final product = saved[index];
                return ListTile(
                  leading: SizedBox(width: 60, child: productImage(product.imageUrl)),
                  title: Text(product.name),
                  subtitle: Text(money(product.price)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined),
                        onPressed: () => onAdd(product),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => onToggle(product),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class DemoCartPage extends StatelessWidget {
  final List<DemoProduct> products;
  final Map<String, int> cart;
  final void Function(String id, int quantity) onChange;
  final VoidCallback onCheckout;
  const DemoCartPage({
    super.key,
    required this.products,
    required this.cart,
    required this.onChange,
    required this.onCheckout,
  });
  @override
  Widget build(BuildContext context) {
    final entries = cart.entries.toList();
    num total = 0;
    for (final entry in entries) {
      for (final product in products) {
        if (product.id == entry.key) total += product.price * entry.value;
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping cart')),
      body: entries.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final product = products.firstWhere((item) => item.id == entry.key);
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: SizedBox(width: 60, child: productImage(product.imageUrl)),
                          title: Text(product.name),
                          subtitle: Text(money(product.price)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => onChange(entry.key, entry.value - 1),
                              ),
                              Text('${entry.value}'),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => onChange(entry.key,
                                    entry.value + 1 > product.stock ? product.stock : entry.value + 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text(money(total),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Place demo order?'),
                                content: Text('Total: ${money(total)}\nPayment: Cash on delivery'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogContext, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(dialogContext, true),
                                    child: const Text('Confirm'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) onCheckout();
                          },
                          child: const Text('Place order'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class DemoOrdersPage extends StatelessWidget {
  final List<Map<String, dynamic>> orders;
  const DemoOrdersPage({super.key, required this.orders});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Order history')),
        body: orders.isEmpty
            ? const Center(child: Text('No orders yet'))
            : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final items = order['items'] as List<Map<String, dynamic>>;
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: ExpansionTile(
                      title: Text('Demo order ${index + 1} • ${money(asNum(order['total']))}'),
                      subtitle: const Text('Placed • Cash on delivery'),
                      children: items
                          .map((item) => ListTile(
                                title: Text('${item['name']} × ${item['quantity']}'),
                                trailing: Text(money(asNum(item['price']) * asNum(item['quantity']))),
                              ))
                          .toList(),
                    ),
                  );
                },
              ),
      );
}

class DemoProfilePage extends StatefulWidget {
  final String name;
  final String email;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onSignOut;
  const DemoProfilePage({
    super.key,
    required this.name,
    required this.email,
    required this.onNameChanged,
    required this.onSignOut,
  });
  @override
  State<DemoProfilePage> createState() => _DemoProfilePageState();
}

class _DemoProfilePageState extends State<DemoProfilePage> {
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My profile')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 46)),
              const SizedBox(height: 18),
              Text('Name: ${widget.name}', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              Text('Email: ${widget.email}', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  final controller = TextEditingController(text: widget.name);
                  final newName = await showDialog<String>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Update profile'),
                      content: TextField(
                        controller: controller,
                        decoration: const InputDecoration(labelText: 'Name'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  );
                  controller.dispose();
                  if (newName != null && newName.length >= 2) {
                    widget.onNameChanged(newName);
                  }
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit name'),
              ),
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ],
          ),
        ),
      );
}

class TechZoneApp extends StatelessWidget {
  const TechZoneApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TECHZONE',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2056D9)),
          scaffoldBackgroundColor: const Color(0xFFF7F8FC),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF7F8FC)),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          ),
        ),
        home: StreamBuilder<User?>(
          stream: auth.authStateChanges(),
          builder: (context, snap) {
            if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            return snap.data == null ? const AuthPage() : const StoreShell();
          },
        ),
      );
}

String money(num value) => '${value.toStringAsFixed(2)} EGP';
num asNum(dynamic value) => value is num ? value : num.tryParse('$value') ?? 0;

void notice(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

// ---------- Input validation helpers ----------
final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9._%+\-]*[A-Za-z0-9])?@(?:[A-Za-z0-9](?:[A-Za-z0-9\-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$');

String? validateName(String? value) {
  final name = (value ?? '').trim();
  if (name.length < 2) return 'Enter your full name (at least 2 characters)';
  if (name.length > 50) return 'Name is too long (max 50 characters)';
  return null;
}

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Email is required';
  if (email.length > 254) return 'Email is too long';
  if (email.contains(' ')) return 'Email cannot contain spaces';
  if (!email.contains('@')) return 'Email must contain @';
  if (email.contains('..')) return 'Email cannot contain two dots in a row';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email like name@example.com';
  return null;
}

// Used when logging in: only check that something was typed.
String? validateLoginPassword(String? value) {
  if ((value ?? '').isEmpty) return 'Password is required';
  return null;
}

// Used when creating an account: enforce a strong password.
String? validateNewPassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Password is required';
  if (password.length < 8) return 'Use at least 8 characters';
  if (password.length > 64) return 'Use at most 64 characters';
  if (password.contains(RegExp(r'\s'))) return 'Password cannot contain spaces';
  if (!password.contains(RegExp(r'[A-Z]'))) return 'Add an uppercase letter (A-Z)';
  if (!password.contains(RegExp(r'[a-z]'))) return 'Add a lowercase letter (a-z)';
  if (!password.contains(RegExp(r'[0-9]'))) return 'Add a number (0-9)';
  return null;
}

String authErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'email-already-in-use':
      return 'This email is already registered. Try logging in.';
    case 'invalid-email':
      return 'That email address is not valid.';
    case 'weak-password':
      return 'That password is too weak. Choose a stronger one.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Incorrect email or password.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a moment and try again.';
    case 'network-request-failed':
      return 'Network error. Check your internet connection.';
    case 'operation-not-allowed':
      return 'Email/Password sign-in is not enabled in Firebase.';
    default:
      return e.message ?? 'Authentication failed.';
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool register = false;
  bool busy = false;
  bool showPassword = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      if (register) {
        final credential = await auth.createUserWithEmailAndPassword(
          email: email.text.trim(), password: password.text,
        );
        await db.collection('users').doc(credential.user!.uid).set({
          'name': name.text.trim(),
          'email': email.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        await credential.user!.updateDisplayName(name.text.trim());
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.text.trim(), password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) notice(context, authErrorMessage(e));
    } catch (e) {
      if (mounted) notice(context, 'Unable to complete request: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.devices, size: 74, color: Color(0xFF2056D9)),
                    const SizedBox(height: 12),
                    Text('TECHZONE', textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(register ? 'Create your account' : 'Welcome back', textAlign: TextAlign.center),
                    const SizedBox(height: 30),
                    if (register) ...[
                      TextFormField(
                        controller: name,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Full name'),
                        validator: validateName,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: validateEmail,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: password,
                      obscureText: !showPassword,
                      textInputAction: register ? TextInputAction.next : TextInputAction.done,
                      onFieldSubmitted: register ? null : (_) { if (!busy) submit(); },
                      decoration: InputDecoration(
                        labelText: 'Password',
                        helperText: register ? 'At least 8 characters with upper and lower case letters and a number' : null,
                        helperMaxLines: 2,
                        suffixIcon: IconButton(
                          tooltip: showPassword ? 'Hide password' : 'Show password',
                          icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => showPassword = !showPassword),
                        ),
                      ),
                      validator: register ? validateNewPassword : validateLoginPassword,
                    ),
                    if (register) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: confirm,
                        obscureText: !showPassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) { if (!busy) submit(); },
                        decoration: const InputDecoration(labelText: 'Confirm password'),
                        validator: (value) {
                          if ((value ?? '').isEmpty) return 'Confirm your password';
                          if (value != password.text) return 'Passwords do not match';
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(busy ? 'Please wait...' : register ? 'Sign up' : 'Log in'),
                      ),
                    ),
                    TextButton(
                      onPressed: busy ? null : () => setState(() { register = !register; confirm.clear(); }),
                      child: Text(register ? 'Already have an account? Log in' : 'New here? Create account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

CollectionReference<Map<String, dynamic>> userCollection(String collection) =>
    db.collection('users').doc(auth.currentUser!.uid).collection(collection);

class StoreShell extends StatefulWidget {
  const StoreShell({super.key});
  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int selected = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [const ShopPage(), const FavoritesPage(), const CartPage(), const OrdersPage(), const ProfilePage()];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: selected, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (index) => setState(() => selected = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String description;
  final String imageUrl;
  final num price;
  final int stock;

  Product.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc)
      : id = doc.id,
        name = '${doc.data()['name'] ?? ''}',
        brand = '${doc.data()['brand'] ?? ''}',
        category = '${doc.data()['category'] ?? 'Other'}',
        description = '${doc.data()['description'] ?? ''}',
        imageUrl = '${doc.data()['imageUrl'] ?? ''}',
        price = asNum(doc.data()['price']),
        stock = (asNum(doc.data()['stock'])).toInt();
}

Widget productImage(String url, {double? width, double? height}) {
  if (url.isEmpty) {
    return SizedBox(
        width: width,
        height: height,
        child: const ColoredBox(
            color: Color(0xFFE5E9F4),
            child: Icon(Icons.devices_other, size: 52)));
  }
  if (url.startsWith('assets/')) {
    return Image.asset(url, width: width, height: height, fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const Icon(Icons.devices, size: 55));
  }
  return Image.network(url, width: width, height: height, fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const Icon(Icons.devices, size: 55));
}

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  String query = '';
  String brand = 'All';
  String category = 'All';
  String sort = 'Featured';

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('products').snapshots(),
        builder: (context, snap) {
          final products = (snap.data?.docs ?? []).map(Product.fromDoc).toList();
          final brands = ['All', ...{for (final p in products) p.brand}];
          final categories = ['All', ...{for (final p in products) p.category}];
          final shown = products.where((p) =>
            (brand == 'All' || p.brand == brand) &&
            (category == 'All' || p.category == category) &&
            ('${p.name} ${p.brand} ${p.category} ${p.description}'.toLowerCase().contains(query.toLowerCase()))
          ).toList();
          if (sort == 'Price: low to high') shown.sort((a, b) => a.price.compareTo(b.price));
          if (sort == 'Price: high to low') shown.sort((a, b) => b.price.compareTo(a.price));
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('TECHZONE', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const Text('Phones, gaming gear & smart tech'),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF152F70),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(children: [
                      Icon(Icons.bolt, color: Colors.white, size: 38),
                      SizedBox(width: 14),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Upgrade your setup',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19, color: Colors.white)),
                          SizedBox(height: 4),
                          Text('Discover electronics and gaming essentials',
                            style: TextStyle(color: Colors.white70)),
                        ],
                      )),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    onChanged: (value) => setState(() => query = value),
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search tech products...'),
                  ),
                  const SizedBox(height: 14),
                  const Text('Shop by category', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: categories.map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(label: Text(c),
                        selected: category == c, onSelected: (_) => setState(() => category = c)),
                    )).toList()),
                  ),
                  const SizedBox(height: 12),
                  const Text('Filter by brand', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: brands.map((b) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(label: Text(b.isEmpty ? 'Other' : b),
                          selected: brand == b, onSelected: (_) => setState(() => brand = b)),
                    )).toList()),
                  ),
                  Align(alignment: Alignment.centerRight, child: DropdownButton<String>(
                    value: sort,
                    items: ['Featured', 'Price: low to high', 'Price: high to low']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (value) => setState(() => sort = value!),
                  )),
                  Row(children: [
                    Expanded(child: Text('${shown.length} products', style: const TextStyle(fontWeight: FontWeight.bold))),
                    OutlinedButton.icon(
                      onPressed: products.length < 2 ? null : () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => ComparePage(products: products))),
                      icon: const Icon(Icons.compare_arrows), label: const Text('Compare'),
                    ),
                  ]),
                ]),
              )),
              if (snap.hasError)
                SliverFillRemaining(child: Center(child: Text('Error: ${snap.error}')))
              else if (!snap.hasData)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (shown.isEmpty)
                const SliverFillRemaining(child: Center(child: Text('No products found. Add products to Firestore.')))
              else
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverLayoutBuilder(builder: (context, constraints) {
                    final columns = constraints.crossAxisExtent > 900 ? 4 :
                        constraints.crossAxisExtent > 580 ? 3 : 2;
                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns, childAspectRatio: 0.65,
                        mainAxisSpacing: 12, crossAxisSpacing: 12),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => ProductCard(product: shown[index]), childCount: shown.length),
                    );
                  }),
                ),
            ],
          );
        },
      );
}

class ComparePage extends StatefulWidget {
  final List<Product> products;
  const ComparePage({super.key, required this.products});
  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  String? firstId;
  String? secondId;

  @override
  Widget build(BuildContext context) {
    final products = widget.products;
    final first = products.where((p) => p.id == (firstId ?? products.first.id)).first;
    final second = products.where((p) => p.id == (secondId ?? products[1].id)).first;
    Widget selector(String? chosen, ValueChanged<String?> changed) =>
      DropdownButtonFormField<String>(
        initialValue: chosen,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Choose product'),
        items: products.map((p) => DropdownMenuItem(value: p.id,
          child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: changed,
      );
    Widget comparisonCell(Product p) => Expanded(child: Card(child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 130, child: Center(child: productImage(p.imageUrl))),
        const SizedBox(height: 12),
        Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(money(p.price), style: const TextStyle(color: Color(0xFF2056D9), fontWeight: FontWeight.bold)),
        const Divider(),
        Text('Category: ${p.category}'),
        Text('Brand: ${p.brand}'),
        Text('Available: ${p.stock}'),
        const Divider(),
        Text(p.description),
      ]),
    )));
    return Scaffold(
      appBar: AppBar(title: const Text('Compare products')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(12), child: Column(children: [
        Row(children: [
          Expanded(child: selector(first.id, (value) => setState(() => firstId = value))),
          const SizedBox(width: 8),
          Expanded(child: selector(second.id, (value) => setState(() => secondId = value))),
        ]),
        const SizedBox(height: 16),
        if (first.id == second.id) const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text('Choose two different products to compare.',
            style: TextStyle(color: Colors.deepOrange)),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          comparisonCell(first), comparisonCell(second),
        ]),
      ])),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});
  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetails(product: product))),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Center(child: productImage(product.imageUrl))),
              Text('${product.category} • ${product.brand}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(money(product.price), style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2056D9))),
              const SizedBox(height: 6),
              FilledButton.tonal(
                onPressed: product.stock <= 0 ? null : () => addToCart(context, product),
                child: const Text('Add to cart', maxLines: 1),
              ),
            ]),
          ),
        ),
      );
}

Future<void> addToCart(BuildContext context, Product product) async {
  if (product.stock <= 0) { notice(context, 'Out of stock'); return; }
  try {
    final ref = userCollection('cart').doc(product.id);
    await db.runTransaction((tx) async {
      final current = await tx.get(ref);
      final quantity = (asNum(current.data()?['quantity'])).toInt();
      if (quantity >= product.stock) throw StateError('Maximum available quantity reached');
      tx.set(ref, {
        'productId': product.id,
        'quantity': quantity + 1,
      });
    });
    if (context.mounted) notice(context, '${product.name} added to cart');
  } catch (e) {
    if (context.mounted) notice(context, '$e');
  }
}

class ProductDetails extends StatelessWidget {
  final Product product;
  const ProductDetails({super.key, required this.product});
  @override
  Widget build(BuildContext context) {
    final favoriteRef = userCollection('favorites').doc(product.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: SizedBox(height: 270, child: productImage(product.imageUrl))),
          const SizedBox(height: 24),
          Text('${product.category.toUpperCase()}  •  ${product.brand.toUpperCase()}', style: const TextStyle(color: Colors.grey)),
          Text(product.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(money(product.price), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: const Color(0xFF2056D9))),
          const SizedBox(height: 18),
          Text(product.description.isEmpty ? 'No description available.' : product.description),
          const SizedBox(height: 14),
          Text(product.stock > 0 ? '${product.stock} in stock' : 'Out of stock'),
          const SizedBox(height: 25),
          Row(children: [
            Expanded(child: FilledButton.icon(
              onPressed: product.stock > 0 ? () => addToCart(context, product) : null,
              icon: const Icon(Icons.add_shopping_cart), label: const Text('Add to cart'),
            )),
            const SizedBox(width: 8),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: favoriteRef.snapshots(),
              builder: (context, snapshot) => IconButton.filledTonal(
                tooltip: 'Toggle favorite',
                onPressed: () async {
                  try {
                    if (snapshot.data?.exists == true) {
                      await favoriteRef.delete();
                    } else {
                      await favoriteRef.set({'productId': product.id, 'addedAt': FieldValue.serverTimestamp()});
                    }
                  } catch (e) { if (context.mounted) notice(context, '$e'); }
                },
                icon: Icon(snapshot.data?.exists == true ? Icons.favorite : Icons.favorite_border),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Wishlist')),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: userCollection('favorites').snapshots(),
      builder: (context, favorites) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('products').snapshots(),
        builder: (context, products) {
          if (favorites.hasError || products.hasError) return const Center(child: Text('Failed to load favorites'));
          if (!favorites.hasData || !products.hasData) return const Center(child: CircularProgressIndicator());
          final ids = favorites.data!.docs.map((e) => e.id).toSet();
          final saved = products.data!.docs.where((e) => ids.contains(e.id)).map(Product.fromDoc).toList();
          if (saved.isEmpty) return const Center(child: Text('Your wishlist is empty'));
          return ListView.builder(itemCount: saved.length, itemBuilder: (context, i) => ListTile(
            leading: SizedBox(width: 60, child: productImage(saved[i].imageUrl)),
            title: Text(saved[i].name), subtitle: Text(money(saved[i].price)),
            trailing: IconButton(icon: const Icon(Icons.delete_outline),
              onPressed: () => userCollection('favorites').doc(saved[i].id).delete()),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetails(product: saved[i]))),
          ));
        },
      ),
    ),
  );
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> changeQuantity(BuildContext context, String id, int quantity, int stock) async {
    if (quantity > stock) { notice(context, 'Only $stock available'); return; }
    try {
      final ref = userCollection('cart').doc(id);
      if (quantity <= 0) { await ref.delete(); }
      else { await ref.update({'quantity': quantity}); }
    } catch (e) { if (context.mounted) notice(context, '$e'); }
  }

  Future<void> _checkout(BuildContext context, List<_CartItem> items) async {
    if (items.isEmpty) return;
    final valid = items.every((item) => item.product != null &&
        item.product!.stock >= item.quantity && item.quantity > 0);
    if (!valid) { notice(context, 'Some items are unavailable or have insufficient stock'); return; }
    final total = items.fold<num>(0, (accumulator, item) =>
        accumulator + item.product!.price * item.quantity);
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Place order?'),
      content: Text('Total: ${money(total)}\nPayment: Cash on delivery how'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Confirm')),
      ],
    ));
    if (confirmed != true) return;
    try {
      // Atomic demo checkout: verify cart/products, save order, clear cart.
      // Production inventory deduction needs a trusted backend (Cloud Functions).
      final userId = auth.currentUser!.uid;
      final orderRef = db.collection('users').doc(userId).collection('orders').doc();
      await db.runTransaction((tx) async {
        final cartRefs = items.map((i) => userCollection('cart').doc(i.id)).toList();
        final productRefs = items.map((i) => db.collection('products').doc(i.id)).toList();
        final cartDocs = <DocumentSnapshot<Map<String, dynamic>>>[];
        final productDocs = <DocumentSnapshot<Map<String, dynamic>>>[];
        for (final ref in cartRefs) { cartDocs.add(await tx.get(ref)); }
        for (final ref in productRefs) { productDocs.add(await tx.get(ref)); }
        final orderItems = <Map<String, dynamic>>[];
        num currentTotal = 0;
        for (var i = 0; i < items.length; i++) {
          final cart = cartDocs[i].data();
          final product = productDocs[i].data();
          final quantity = (asNum(cart?['quantity'])).toInt();
          final stock = (asNum(product?['stock'])).toInt();
          if (cart == null || product == null || quantity < 1 || stock < quantity) {
            throw StateError('Cart changed or an item is out of stock. Please review your cart.');
          }
          final price = asNum(product['price']);
          final name = '${product['name'] ?? ''}';
          orderItems.add({'productId': items[i].id, 'name': name, 'quantity': quantity, 'price': price});
          currentTotal += price * quantity;
        }
        for (var i = 0; i < items.length; i++) {
          final qty = asNum(cartDocs[i].data()?['quantity']).toInt();
          final currentStock = asNum(productDocs[i].data()?['stock']).toInt();
          tx.update(productRefs[i], {'stock': currentStock - qty});
          tx.delete(cartRefs[i]);
        }
        tx.set(orderRef, {
          'items': orderItems,
          'total': currentTotal,
          'status': 'Placed',
          'paymentMethod': 'Cash on delivery',
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
      if (context.mounted) notice(context, 'Order placed successfully!');
    } catch (e) {
      if (context.mounted) notice(context, 'Checkout failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Shopping cart')),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: userCollection('cart').snapshots(),
      builder: (context, cart) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('products').snapshots(),
        builder: (context, products) {
          if (cart.hasError || products.hasError) return const Center(child: Text('Failed to load cart'));
          if (!cart.hasData || !products.hasData) return const Center(child: CircularProgressIndicator());
          final byId = {for (final d in products.data!.docs) d.id: Product.fromDoc(d)};
          final items = cart.data!.docs.map((d) => _CartItem(d.id, (asNum(d.data()['quantity'])).toInt(), byId[d.id])).toList();
          if (items.isEmpty) return const Center(child: Text('Your cart is empty'));
          final total = items.fold<num>(0, (accumulator, i) =>
              accumulator + (i.product?.price ?? 0) * i.quantity);
          return Column(children: [
            Expanded(child: ListView.builder(itemCount: items.length, itemBuilder: (context, index) {
              final item = items[index];
              final p = item.product;
              return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(children: [
                  SizedBox(width: 70, height: 80, child: productImage(p?.imageUrl ?? '')),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p?.name ?? 'Product unavailable', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(money(p?.price ?? 0)),
                    if (p != null && p.stock < item.quantity)
                      const Text('Not enough stock', style: TextStyle(color: Colors.red)),
                  ])),
                  IconButton(onPressed: () => changeQuantity(context, item.id, item.quantity - 1, p?.stock ?? 0),
                      icon: const Icon(Icons.remove_circle_outline)),
                  Text('${item.quantity}'),
                  IconButton(onPressed: () => changeQuantity(context, item.id, item.quantity + 1, p?.stock ?? 0),
                      icon: const Icon(Icons.add_circle_outline)),
                ]),
              ));
            })),
            Padding(padding: const EdgeInsets.all(18), child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(money(total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: FilledButton(
                onPressed: () => _checkout(context, items), child: const Text('Place order'),
              )),
            ])),
          ]);
        },
      ),
    ),
  );
}

class _CartItem {
  final String id;
  final int quantity;
  final Product? product;
  _CartItem(this.id, this.quantity, this.product);
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order history')),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: userCollection('orders').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Unable to load orders: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        if (snap.data!.docs.isEmpty) return const Center(child: Text('No orders yet'));
        return ListView.builder(itemCount: snap.data!.docs.length, itemBuilder: (context, index) {
          final doc = snap.data!.docs[index];
          final data = doc.data();
          final items = (data['items'] as List<dynamic>? ?? []);
          final when = (data['createdAt'] as Timestamp?)?.toDate().toLocal();
          return Card(margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: ExpansionTile(
            title: Text('Order ${doc.id.substring(0, 7)} • ${money(asNum(data['total']))}'),
            subtitle: Text('${data['status'] ?? 'Placed'} • ${when == null ? 'Just now' : '${when.day}/${when.month}/${when.year}'}'),
            children: items.map((item) {
              final m = Map<String, dynamic>.from(item as Map);
              return ListTile(title: Text('${m['name']} × ${m['quantity']}'),
                trailing: Text(money(asNum(m['price']) * asNum(m['quantity']))));
            }).toList(),
          ));
        });
      },
    ),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My profile')),
    body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: db.collection('users').doc(auth.currentUser!.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Profile unavailable: ${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data?.data() ?? {};
        return Padding(padding: const EdgeInsets.all(24), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 46)),
            const SizedBox(height: 18),
            Text('Name: ${data['name'] ?? auth.currentUser?.displayName ?? ''}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Email: ${auth.currentUser?.email ?? ''}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            OutlinedButton.icon(onPressed: () async {
              final controller = TextEditingController(text: '${data['name'] ?? ''}');
              final newName = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
                title: const Text('Update profile'),
                content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Name')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save')),
                ],
              ));
              controller.dispose();
              if (newName != null && newName.length >= 2) {
                try {
                  await db.collection('users').doc(auth.currentUser!.uid).set({'name': newName}, SetOptions(merge: true));
                  await auth.currentUser!.updateDisplayName(newName);
                } catch (e) { if (context.mounted) notice(context, '$e'); }
              }
            }, icon: const Icon(Icons.edit), label: const Text('Edit name')),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(onPressed: () async => auth.signOut(),
              icon: const Icon(Icons.logout), label: const Text('Log out')),
          ],
        ));
      },
    ),
  );
}
