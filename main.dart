import 'package:flutter/material.dart';

void main() {
  runApp(const FreshCart());
}

class FreshCart extends StatelessWidget {
  const FreshCart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FreshCart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

// Product data
class Product {
  final String name;
  final String category;
  final String emoji;
  final int price;
  final String unit;

  const Product(this.name, this.category, this.emoji, this.price, this.unit);
}

// All products
const List<Product> products = [
  Product('Apple', 'Fruits', '🍎', 350, 'kg'),
  Product('Banana', 'Fruits', '🍌', 180, 'dozen'),
  Product('Orange', 'Fruits', '🍊', 250, 'kg'),
  Product('Mango', 'Fruits', '🥭', 300, 'kg'),
  Product('Grapes', 'Fruits', '🍇', 400, 'kg'),
  Product('Guava', 'Fruits', '🍐', 200, 'kg'),
  Product('Potato', 'Vegetables', '🥔', 100, 'kg'),
  Product('Tomato', 'Vegetables', '🍅', 120, 'kg'),
  Product('Onion', 'Vegetables', '🧅', 130, 'kg'),
  Product('Carrot', 'Vegetables', '🥕', 150, 'kg'),
  Product('Cucumber', 'Vegetables', '🥒', 100, 'kg'),
  Product('Cabbage', 'Vegetables', '🥬', 120, 'kg'),
  Product('Milk', 'Dairy', '🥛', 250, 'litre'),
  Product('Yogurt', 'Dairy', '🥣', 180, 'kg'),
  Product('Butter', 'Dairy', '🧈', 350, 'pack'),
  Product('Cheese', 'Dairy', '🧀', 450, 'pack'),
  Product('Cream', 'Dairy', '🍶', 200, 'pack'),
  Product('Eggs', 'Dairy', '🥚', 320, 'dozen'),
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int page = 0;
  String category = 'All';
  Map<String, int> cart = {};

  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  int get totalItems {
    int total = 0;
    cart.forEach((key, value) {
      total += value;
    });
    return total;
  }

  int get totalPrice {
    int total = 0;
    for (var p in products) {
      total += p.price * (cart[p.name] ?? 0);
    }
    return total;
  }

  void addProduct(Product p) {
    setState(() {
      cart[p.name] = (cart[p.name] ?? 0) + 1;
    });
  }

  void changeQuantity(Product p, int amount) {
    setState(() {
      int quantity = (cart[p.name] ?? 0) + amount;
      if (quantity <= 0) {
        cart.remove(p.name);
      } else {
        cart[p.name] = quantity;
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text(
          '🛒 FreshCart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                page = 2;
              });
            },
            icon: Badge(
              label: Text('$totalItems'),
              child: const Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: page,
        children: [
          homePage(),
          productsPage(),
          cartPage(),
          checkoutPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (index) {
          setState(() {
            page = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.store), label: 'Products'),
          NavigationDestination(
              icon: Icon(Icons.shopping_cart), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.payment), label: 'Checkout'),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fresh Groceries!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Fresh products at best prices.',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Shop Categories',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: ['Fruits', 'Vegetables', 'Dairy'].map((c) {
            return ActionChip(
              avatar: const Icon(Icons.shopping_basket),
              label: Text(c),
              onPressed: () {
                setState(() {
                  category = c;
                  page = 1;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        const Text(
          'Popular Products',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        ...products.take(4).map(productCard),
      ],
    );
  }

  Widget productsPage() {
    List<Product> filtered = [];
    for (var p in products) {
      if (category == 'All' || p.category == category) {
        filtered.add(p);
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: DropdownButtonFormField<String>(
            value: category,
            decoration: const InputDecoration(
              labelText: 'Select Category',
              border: OutlineInputBorder(),
            ),
            items: ['All', 'Fruits', 'Vegetables', 'Dairy'].map((c) {
              return DropdownMenuItem(value: c, child: Text(c));
            }).toList(),
            onChanged: (value) {
              setState(() {
                category = value ?? 'All';
              });
            },
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: filtered.map(productCard).toList(),
          ),
        ),
      ],
    );
  }

  Widget productCard(Product p) {
    return Card(
      child: ListTile(
        leading: Text(p.emoji, style: const TextStyle(fontSize: 30)),
        title: Text(p.name),
        subtitle: Text('Rs. ${p.price} / ${p.unit}'),
        trailing: FilledButton(
          onPressed: () {
            addProduct(p);
          },
          child: const Text('Add'),
        ),
      ),
    );
  }

  Widget cartPage() {
    if (cart.isEmpty) {
      return const Center(child: Text('Your cart is empty!'));
    }

    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const Text(
          'My Shopping Cart',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        ...cart.entries.map((entry) {
          Product p =
              products.firstWhere((item) => item.name == entry.key);
          return Card(
            child: ListTile(
              leading: Text(p.emoji, style: const TextStyle(fontSize: 28)),
              title: Text(p.name),
              subtitle: Text('Rs. ${p.price} × ${entry.value}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      changeQuantity(p, -1);
                    },
                    icon: const Icon(Icons.remove_circle),
                  ),
                  Text('${entry.value}'),
                  IconButton(
                    onPressed: () {
                      changeQuantity(p, 1);
                    },
                    icon: const Icon(Icons.add_circle),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 15),
        Text(
          'Total: Rs. $totalPrice',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 15),
        FilledButton(
          onPressed: () {
            setState(() {
              page = 3;
            });
          },
          child: const Text('Proceed to Checkout'),
        ),
      ],
    );
  }

  Widget checkoutPage() {
    if (cart.isEmpty) {
      return const Center(
        child: Text('Please add products to your cart first.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Checkout',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Customer Name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 15),
        TextField(
          controller: addressController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Delivery Address',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Total Bill: Rs. $totalPrice',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (nameController.text.trim().isEmpty ||
                addressController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enter name and address first.'),
                ),
              );
              return;
            }

            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: const Text('Order Successful!'),
                  content: Text('Thank you ${nameController.text}!'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('OK'),
                    ),
                  ],
                );
              },
            ).then((value) {
              setState(() {
                cart.clear();
                nameController.clear();
                addressController.clear();
                page = 0;
              });
            });
          },
          child: const Text('Place Order'),
        ),
      ],
    );
  }
}
