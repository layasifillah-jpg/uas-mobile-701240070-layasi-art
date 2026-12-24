class Lukisan {
  final int? id;
  final String judul;
  final String pelukis;
  final double harga;
  final String kategori;
  final String deskripsi;
  final String imageUrl;
  final int stok;

  Lukisan({this.id, required this.judul, required this.pelukis, required this.harga, required this.kategori, required this.deskripsi, required this.imageUrl, required this.stok});

  Map<String, dynamic> toMap() {
    return {'id': id, 'judul': judul, 'pelukis': pelukis, 'harga': harga, 'kategori': kategori, 'deskripsi': deskripsi, 'imageUrl': imageUrl, 'stok': stok};
  }

  factory Lukisan.fromMap(Map<String, dynamic> map) {
    return Lukisan(id: map['id'], judul: map['judul'], pelukis: map['pelukis'], harga: (map['harga'] as num).toDouble(), kategori: map['kategori'], deskripsi: map['deskripsi'], imageUrl: map['imageUrl'], stok: map['stok']);
  }

  Lukisan copyWith({int? id, String? judul, String? pelukis, double? harga, String? kategori, String? deskripsi, String? imageUrl, int? stok}) {
    return Lukisan(id: id ?? this.id, judul: judul ?? this.judul, pelukis: pelukis ?? this.pelukis, harga: harga ?? this.harga, kategori: kategori ?? this.kategori, deskripsi: deskripsi ?? this.deskripsi, imageUrl: imageUrl ?? this.imageUrl, stok: stok ?? this.stok);
  }
}