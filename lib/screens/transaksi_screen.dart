import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/db_helper.dart';

class TransaksiScreen extends StatelessWidget {
  const TransaksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi'), backgroundColor: const Color(0xFF6A1B2A), foregroundColor: Colors.white),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DbHelper.getAllTransaksi(),
        builder: (c, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Belum ada transaksi'));
          final list = snapshot.data!;
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (c, i) {
              final t = list[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFF6A1B2A), child: Icon(Icons.receipt, color: Colors.white)),
                  title: Text('Transaksi #${t['id']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${t['tanggal']}'),
                  trailing: Text(format.format(t['total'] ?? 0), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A1B2A))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}