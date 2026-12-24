import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/lukisan_provider.dart';
import '../widgets/lukisan_card.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';
import 'admin_screen.dart';
import 'transaksi_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<LukisanProvider>().loadData());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LukisanProvider>();
    final cart = context.watch<CartProvider>();
    final list = provider.filtered;
    final kategoriList = ['Semua', 'Pemandangan', 'Kaligrafi', 'Abstrak'];

    return Scaffold(
      backgroundColor: const Color(0xFFFBF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A1B2A),
        title: const Text('LAYASI ART', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransaksiScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen())),
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              ),
              if (cart.totalItems > 0)
                Positioned(
                  right: 6, top: 6,
                  child: CircleAvatar(radius: 9, backgroundColor: Colors.amber, child: Text('${cart.totalItems}', style: const TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.bold))),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => provider.setSearch(v),
              decoration: InputDecoration(
                hintText: 'Cari lukisan...',
                prefixIcon: const Icon(Icons.search),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: kategoriList.length,
              itemBuilder: (c, i) {
                final k = kategoriList[i];
                final aktif = provider.kategori == k;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(k),
                    selected: aktif,
                    selectedColor: const Color(0xFF6A1B2A),
                    labelStyle: TextStyle(color: aktif ? Colors.white : Colors.black),
                    onSelected: (_) => provider.setKategori(k),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('Lukisan tidak ditemukan'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.72, crossAxisSpacing: 10, mainAxisSpacing: 10),
                    itemCount: list.length,
                    itemBuilder: (c, i) {
                      final l = list[i];
                      return LukisanCard(
                        lukisan: l,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(lukisan: l))),
                        onAdd: () {
                          cart.tambah(l.id!);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${l.judul} ditambah ke keranjang')));
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}