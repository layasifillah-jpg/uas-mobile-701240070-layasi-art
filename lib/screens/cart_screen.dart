import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lukisan.dart';
import '../providers/lukisan_provider.dart';
import '../services/db_helper.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String formatRupiah(double price) {
    final int p = price.toInt();
    return 'Rp ${p.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final lukisanProvider = context.watch<LukisanProvider>();

    double total = 0;
    for (final entry in cart.items.entries) {
      final found = lukisanProvider.list.where((e) => e.id == entry.key).toList();
      if (found.isNotEmpty) {
        total += found.first.harga * entry.value;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: cart.items.isEmpty
          ? const Center(child: Text('Keranjang masih kosong'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.entries.length,
                    itemBuilder: (context, index) {
                      final entry = cart.items.entries.elementAt(index);
                      final found = lukisanProvider.list.where((e) => e.id == entry.key).toList();
                      if (found.isEmpty) {
                        return const ListTile(title: Text('Lukisan tidak ditemukan'));
                      }
                      final Lukisan p = found.first;
                      final int qty = entry.value;
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            p.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 60,
                                height: 60,
                                color: Colors.grey.withValues(alpha: 0.3),
                                child: const Icon(Icons.broken_image),
                              );
                            },
                          ),
                        ),
                        title: Text(p.judul),
                        subtitle: Text('${formatRupiah(p.harga)} x $qty'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => context.read<CartProvider>().kurang(p.id!),
                            ),
                            Text('$qty'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => context.read<CartProvider>().tambah(p.id!),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => context.read<CartProvider>().hapus(p.id!),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(formatRupiah(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final itemsText = cart.items.entries.map((e) {
                              final f = lukisanProvider.list.where((x) => x.id == e.key).toList();
                              if (f.isEmpty) {
                                return '';
                              }
                              return '${f.first.judul} x${e.value}';
                            }).join(', ');
                            await DbHelper.insertTransaksi(
                              DateTime.now().toString(),
                              total,
                              itemsText,
                            );
                            for (final entry in cart.items.entries) {
                              final f = lukisanProvider.list.where((x) => x.id == entry.key).toList();
                              if (f.isNotEmpty) {
                                await DbHelper.updateLukisan(
                                  f.first.copyWith(stok: f.first.stok - entry.value),
                                );
                              }
                            }
                            if (!context.mounted) {
                              return;
                            }
                            context.read<CartProvider>().clear();
                            await context.read<LukisanProvider>().loadData();
                            if (!context.mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Checkout berhasil! Stok berkurang.')),
                            );
                            Navigator.pop(context);
                          },
                          child: const Text('Checkout'),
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