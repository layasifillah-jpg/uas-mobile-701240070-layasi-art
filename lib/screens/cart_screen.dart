import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/lukisan_provider.dart';
import '../services/db_helper.dart';
import '../models/lukisan.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final lukisanProvider = context.watch<LukisanProvider>();
    final format = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    List<Map<String, dynamic>> items = [];
    int total = 0;
    cart.items.forEach((id, qty) {
      final lukisan = lukisanProvider.list.firstWhere((e) => e.id == id, orElse: () => Lukisan(judul: 'Dihapus', pelukis: '', kategori: '', harga: 0, stok: 0, deskripsi: '', imageUrl: ''));
      items.add({'lukisan': lukisan, 'qty': qty, 'id': id});
      total += lukisan.harga.toInt() * qty;
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang'), backgroundColor: const Color(0xFF6A1B2A), foregroundColor: Colors.white),
      body: items.isEmpty
          ? const Center(child: Text('Keranjang masih kosong'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (c, i) {
                      final lukisan = items[i]['lukisan'] as Lukisan;
                      final qty = items[i]['qty'] as int;
                      final id = items[i]['id'] as int;
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(lukisan.imageUrl, width: 60, height: 60, fit: BoxFit.cover,
                              errorBuilder: (c,e,s) => Container(width: 60, height: 60, color: Colors.grey[300], child: const Icon(Icons.image))),
                          ),
                          title: Text(lukisan.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(format.format(lukisan.harga)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.remove_circle, color: Colors.red), onPressed: () => cart.kurang(id)),
                              Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              IconButton(icon: const Icon(Icons.add_circle, color: Colors.green), onPressed: () => cart.tambah(id)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)]),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(format.format(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6A1B2A)))]),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity, height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A1B2A)),
                          onPressed: () async {
                            String itemsStr = items.map((e) => '${(e['lukisan'] as Lukisan).judul} x${e['qty']}').join(', ');
                            await DbHelper.insertTransaksi(DateTime.now().toString().substring(0, 19), total.toDouble(), itemsStr);
                            for (var item in items) {
                              final lukisan = item['lukisan'] as Lukisan;
                              final qty = item['qty'] as int;
                              await DbHelper.updateLukisan(lukisan.copyWith(stok: lukisan.stok - qty));
                            }
                            await lukisanProvider.loadData();
                            cart.clear();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checkout berhasil! Transaksi tersimpan.')));
                              Navigator.pop(context);
                            }
                          },
                          child: const Text('Checkout', style: TextStyle(color: Colors.white, fontSize: 16)),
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