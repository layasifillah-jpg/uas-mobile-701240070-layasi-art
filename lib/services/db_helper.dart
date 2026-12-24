import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/lukisan.dart';

class DbHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'layasi_art.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE lukisan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT,
            pelukis TEXT,
            harga REAL,
            kategori TEXT,
            deskripsi TEXT,
            imageUrl TEXT,
            stok INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE transaksi(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tanggal TEXT,
            total REAL,
            items TEXT
          )
        ''');

        // Data awal
        await db.insert('lukisan', {
          'judul': 'Senja di Jambi',
          'pelukis': 'Layasi',
          'harga': 1500000,
          'kategori': 'Pemandangan',
          'deskripsi': 'Lukisan senja di tepian Sungai Batanghari, Jambi.',
          'imageUrl': 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
          'stok': 5,
        });
        await db.insert('lukisan', {
          'judul': 'Kaligrafi Cinta',
          'pelukis': 'Layasi',
          'harga': 2500000,
          'kategori': 'Kaligrafi',
          'deskripsi': 'Kaligrafi Arab dengan sentuhan emas.',
          'imageUrl': 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=800',
          'stok': 3,
        });
        await db.insert('lukisan', {
          'judul': 'Jiwa yang Merdeka',
          'pelukis': 'Layasi',
          'harga': 3500000,
          'kategori': 'Abstrak',
          'deskripsi': 'Lukisan abstrak tentang kebebasan jiwa.',
          'imageUrl': 'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=800',
          'stok': 2,
        });
      },
    );
  }

  static Future<List<Lukisan>> getAllLukisan() async {
    final db = await database;
    final result = await db.query('lukisan');
    return result.map((e) => Lukisan.fromMap(e)).toList();
  }

  static Future<int> insertLukisan(Lukisan l) async {
    final db = await database;
    return await db.insert('lukisan', l.toMap());
  }

  static Future<int> updateLukisan(Lukisan l) async {
    final db = await database;
    return await db.update('lukisan', l.toMap(), where: 'id = ?', whereArgs: [l.id]);
  }

  static Future<int> deleteLukisan(int id) async {
    final db = await database;
    return await db.delete('lukisan', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> insertTransaksi(String tanggal, double total, String items) async {
    final db = await database;
    return await db.insert('transaksi', {'tanggal': tanggal, 'total': total, 'items': items});
  }

  static Future<List<Map<String, dynamic>>> getAllTransaksi() async {
    final db = await database;
    return await db.query('transaksi', orderBy: 'id DESC');
  }
}