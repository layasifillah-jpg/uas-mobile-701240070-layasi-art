import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lukisan.dart';
import '../providers/lukisan_provider.dart';
import 'admin_screen.dart';
import 'cart_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) {
        return;
      }
      context.read<LukisanProvider>().loadData();
    });
  }

  String formatRupiah(double price) {
    final int p = price.toInt();
    return 'Rp ${p.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LukisanProvider>();
    final cart = context.watch<CartProvider>();
    final list = provider.filtered;
    const kategoris = ['Semua', 'Pemandangan', 'Kaligrafi', 'Abstrak'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Layasi Art'),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminScreen()),
              );
            },
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
              ),
              if (cart.totalItems > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.red,
                    child: Text(
                      '${cart.totalItems}',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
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
              onChanged: (v) => context.read<LukisanProvider>().setSearch(v),
              decoration: const InputDecoration(
                hintText: 'Cari lukisan / pelukis...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: kategoris.length,
              itemBuilder: (context, index) {
                final k = kategoris[index];
                final selected = provider.kategori == k;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(k),
                    selected: selected,
                    onSelected: (_) => context.read<LukisanProvider>().setKategori(k),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('Lukisan tidak ditemukan'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final Lukisan p = list[index];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => DetailScreen(lukisan: p)),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                child: Image.network(
                                  p.imageUrl,
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 200,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.broken_image, size: 50),
                                    );
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text('${p.pelukis} - ${p.kategori}'),
                                    const SizedBox(height: 4),
                                    Text(p.deskripsi, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(formatRupiah(p.harga), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                        Text('Stok: ${p.stok}'),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: p.stok > 0 && p.id != null
                                            ? () {
                                                context.read<CartProvider>().tambah(p.id!);
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Ditambah ke keranjang')),
                                                );
                                              }
                                            : null,
                                        child: Text(p.stok > 0 ? 'Tambah Keranjang' : 'Habis'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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