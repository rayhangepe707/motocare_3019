import 'package:flutter/foundation.dart';

import '../models/bengkel_model.dart';
import '../services/api_service.dart';

class BengkelProvider extends ChangeNotifier {
  final BengkelApiService _apiService;

  BengkelProvider({BengkelApiService? apiService})
      : _apiService = apiService ?? BengkelApiService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Bengkel> _bengkelList = [];
  String _searchQuery = '';
  String _selectedKategori = 'Semua';
  final List<Bengkel> _favoritList = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Bengkel> get bengkelList => List.unmodifiable(_bengkelList);
  String get searchQuery => _searchQuery;
  String get selectedKategori => _selectedKategori;
  List<Bengkel> get favoritList => List.unmodifiable(_favoritList);

  List<String> get kategoriList {
    final kategoriSet = _bengkelList.map((b) => b.kategori).toSet().toList();
    kategoriSet.sort();
    return ['Semua', ...kategoriSet];
  }

  List<Bengkel> get filteredList {
    return _bengkelList.where((bengkel) {
      final matchesKategori =
          _selectedKategori == 'Semua' || bengkel.kategori == _selectedKategori;
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch = query.isEmpty ||
          bengkel.nama.toLowerCase().contains(query) ||
          bengkel.alamat.toLowerCase().contains(query) ||
          bengkel.kategori.toLowerCase().contains(query);
      return matchesKategori && matchesSearch;
    }).toList();
  }

  Future<void> fetchBengkel() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bengkelList = await _apiService.fetchBengkel();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setKategori(String kategori) {
    _selectedKategori = kategori;
    notifyListeners();
  }

  bool isFavorit(String id) {
    return _favoritList.any((b) => b.id == id);
  }

  void toggleFavorit(Bengkel bengkel) {
    final index = _favoritList.indexWhere((b) => b.id == bengkel.id);
    if (index >= 0) {
      _favoritList.removeAt(index);
    } else {
      _favoritList.add(bengkel);
    }
    notifyListeners();
  }

  void removeFavorit(String id) {
    _favoritList.removeWhere((b) => b.id == id);
    notifyListeners();
  }
}
