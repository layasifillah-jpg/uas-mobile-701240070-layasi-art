import 'package:flutter/material.dart';
import '../models/lukisan.dart';
import '../services/db_helper.dart';

class LukisanProvider with ChangeNotifier {
  List<Lukisan> _list = [];
  List<Lukisan> get list => _list;

  String _kategori = 'Semua';
  String get kategori => _kategori;

  String _search = '';
  String get search => _search;

  Future<void> loadData() async {
    _list = await DbHelper.getAllLukisan();
    notifyListeners();
  }

  void setKategori(String k) {
    _kategori = k;
    notifyListeners();
  }

  void setSearch(String s) {
    _search = s;
    notifyListeners();
  }

  List<Lukisan> get filtered {
    return _list.where((e) {
      final cocokKategori = _kategori == 'Semua' || e.kategori == _kategori;
      final cocokSearch = e.judul.toLowerCase().contains(_search.toLowerCase()) ||
          e.pelukis.toLowerCase().contains(_search.toLowerCase());
      return cocokKategori && cocokSearch;
    }).toList();
  }

  Future<void> tambah(Lukisan l) async {
    await DbHelper.insertLukisan(l);
    await loadData();
  }

  Future<void> edit(Lukisan l) async {
    await DbHelper.updateLukisan(l);
    await loadData();
  }

  Future<void> hapus(int id) async {
    await DbHelper.deleteLukisan(id);
    await loadData();
  }
}

class CartProvider with ChangeNotifier {
  final Map<int, int> _items = {};
  Map<int, int> get items => _items;

  void tambah(int id) {
    _items[id] = (_items[id] ?? 0) + 1;
    notifyListeners();
  }

  void kurang(int id) {
    if (_items.containsKey(id)) {
      _items[id] = _items[id]! - 1;
      if (_items[id]! <= 0) _items.remove(id);
      notifyListeners();
    }
  }

  void hapus(int id) {
    _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  int get totalItems => _items.values.fold(0, (a, b) => a + b);
}