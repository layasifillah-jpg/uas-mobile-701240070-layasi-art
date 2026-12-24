import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/lukisan.dart';
import '../providers/lukisan_provider.dart';

class DetailScreen extends StatelessWidget {
  final Lukisan lukisan;
  const DetailScreen({super.key, required this.lukisan});

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: Text(lukisan.judul), backgroundColor: const Color(0xFF6A1B2A), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(lukisan.imageUrl, width: double.infinity, height: 300, fit: BoxFit.cover,
              errorBuilder: (c,e,s) => Container(height: 300, color: Colors.grey[300], child: const Icon(Icons.image, size: 80))),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lukisan.judul, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('Oleh: ${lukisan.pelukis}', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                  const SizedBox(height: 8),
                  Chip(label: Text(lukisan.kategori), backgroundColor: Colors.amber[100]),
                  const SizedBox(height: 12),
                  Text(format.format(lukisan.harga), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF6A1B2A))),
                  Text('Stok tersedia: ${lukisan.stok}', style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 16),
                  const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(lukisan.deskripsi, style: const TextStyle(fontSize: 15, height: 1.5)),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A1B2A)),
                      onPressed: () {
                        context.read<CartProvider>().tambah(lukisan.id!);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ditambah ke keranjang')));
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.shopping_cart, color: Colors.white),
                      label: const Text('Tambah ke Keranjang', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}