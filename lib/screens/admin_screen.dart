import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lukisan.dart';
import '../providers/lukisan_provider.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  Future<void> showForm(BuildContext context, {Lukisan? lukisan}) async {
    final judulCtrl = TextEditingController(text: lukisan?.judul ?? '');
    final pelukisCtrl = TextEditingController(text: lukisan?.pelukis ?? '');
    final hargaCtrl = TextEditingController(text: lukisan != null ? lukisan.harga.toStringAsFixed(0) : '');
    final kategoriCtrl = TextEditingController(text: lukisan?.kategori ?? '');
    final descCtrl = TextEditingController(text: lukisan?.deskripsi ?? '');
    final imageCtrl = TextEditingController(text: lukisan?.imageUrl ?? '');
    final stokCtrl = TextEditingController(text: lukisan != null ? lukisan.stok.toString() : '');

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(lukisan == null ? 'Tambah Lukisan' : 'Edit Lukisan'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: judulCtrl, decoration: const InputDecoration(labelText: 'Judul')),
                TextField(controller: pelukisCtrl, decoration: const InputDecoration(labelText: 'Pelukis')),
                TextField(controller: hargaCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga')),
                TextField(controller: kategoriCtrl, decoration: const InputDecoration(labelText: 'Kategori')),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Deskripsi')),
                TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'URL Gambar')),
                TextField(controller: stokCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
            ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Simpan')),
          ],
        );
      },
    );

    if (result == true) {
      if (judulCtrl.text.isEmpty) {
        return;
      }
      final data = Lukisan(
        id: lukisan?.id,
        judul: judulCtrl.text,
        pelukis: pelukisCtrl.text,
        harga: double.tryParse(hargaCtrl.text) ?? 0,
        kategori: kategoriCtrl.text.isEmpty ? 'Abstrak' : kategoriCtrl.text,
        deskripsi: descCtrl.text,
        imageUrl: imageCtrl.text,
        stok: int.tryParse(stokCtrl.text) ?? 0,
      );
      if (!context.mounted) {
        return;
      }
      if (lukisan == null) {
        await context.read<LukisanProvider>().tambah(data);
      } else {
        await context.read<LukisanProvider>().edit(data);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LukisanProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Admin - Kelola Lukisan')),
      body: ListView.builder(
        itemCount: provider.list.length,
        itemBuilder: (context, index) {
          final p = provider.list[index];
          return ListTile(
            leading: Image.network(
              p.imageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.broken_image);
              },
            ),
            title: Text(p.judul),
            subtitle: Text('Stok: ${p.stok} - Rp ${p.harga.toInt()}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit), onPressed: () => showForm(context, lukisan: p)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    if (p.id != null) {
                      await context.read<LukisanProvider>().hapus(p.id!);
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}