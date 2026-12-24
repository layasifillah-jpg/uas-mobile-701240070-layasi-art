import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/lukisan.dart';
import '../providers/lukisan_provider.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LukisanProvider>();
    final format = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin - Kelola Lukisan'), backgroundColor: const Color(0xFF6A1B2A), foregroundColor: Colors.white),
      body: ListView.builder(
        itemCount: provider.list.length,
        itemBuilder: (c, i) {
          final l = provider.list[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: Image.network(l.imageUrl, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(width: 60, height: 60, color: Colors.grey[300], child: const Icon(Icons.image))),
              title: Text(l.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${format.format(l.harga)} • Stok: ${l.stok} • ${l.kategori}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showForm(context, lukisan: l)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async {
                    final yakin = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Hapus?'), content: Text('Hapus ${l.judul}?'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus'))]));
                    if (yakin == true) await provider.hapus(l.id!);
                  }),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6A1B2A),
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showForm(BuildContext context, {Lukisan? lukisan}) {
    final judulC = TextEditingController(text: lukisan?.judul ?? '');
    final pelukisC = TextEditingController(text: lukisan?.pelukis ?? '');
    final hargaC = TextEditingController(text: lukisan != null ? lukisan.harga.toInt().toString() : '');
    final stokC = TextEditingController(text: lukisan != null ? lukisan.stok.toString() : '');
    final deskripsiC = TextEditingController(text: lukisan?.deskripsi ?? '');
    final imageC = TextEditingController(text: lukisan?.imageUrl ?? '');
    String kategori = lukisan?.kategori ?? 'Pemandangan';

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(lukisan == null ? 'Tambah Lukisan' : 'Edit Lukisan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: judulC, decoration: const InputDecoration(labelText: 'Judul')),
              TextField(controller: pelukisC, decoration: const InputDecoration(labelText: 'Pelukis')),
              TextField(controller: hargaC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga')),
              TextField(controller: stokC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
              TextField(controller: deskripsiC, decoration: const InputDecoration(labelText: 'Deskripsi')),
              TextField(controller: imageC, decoration: const InputDecoration(labelText: 'Link Gambar (URL)')),
              DropdownButton<String>(
                value: kategori, isExpanded: true,
                items: ['Pemandangan', 'Kaligrafi', 'Abstrak'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) { if (v != null) kategori = v; },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final data = Lukisan(
                id: lukisan?.id,
                judul: judulC.text,
                pelukis: pelukisC.text,
                harga: double.tryParse(hargaC.text) ?? 0,
                kategori: kategori,
                deskripsi: deskripsiC.text,
                imageUrl: imageC.text.isEmpty ? 'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=800' : imageC.text,
                stok: int.tryParse(stokC.text) ?? 0,
              );
              if (lukisan == null) await context.read<LukisanProvider>().tambah(data);
              else await context.read<LukisanProvider>().edit(data);
              if (context.mounted) Navigator.pop(c);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}