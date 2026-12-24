import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/lukisan.dart';

class LukisanCard extends StatelessWidget {
  final Lukisan lukisan;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  const LukisanCard({super.key, required this.lukisan, required this.onTap, required this.onAdd});
  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(lukisan.imageUrl, width: double.infinity, height: 140, fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(width: double.infinity, height: 140, color: Colors.grey[300], child: const Icon(Icons.image, size: 40, color: Colors.grey))),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lukisan.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(lukisan.pelukis, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(format.format(lukisan.harga), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF6A1B2A)))),
                      InkWell(
                        onTap: onAdd,
                        child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF6A1B2A), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add, color: Colors.white, size: 18)),
                      ),
                    ],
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