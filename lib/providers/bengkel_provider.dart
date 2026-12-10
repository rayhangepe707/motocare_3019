import 'package:flutter/foundation.dart';

import '../models/bengkel_model.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import '../services/preferences_service.dart';

class BengkelProvider extends ChangeNotifier {
  final BengkelApiService _apiService;
  final DatabaseHelper? _dbHelper;
  final PreferencesService _prefsService;

  BengkelProvider({
    BengkelApiService? apiService,
    DatabaseHelper? databaseHelper,
    PreferencesService? preferencesService,
    bool enableLocalDb = true,
  })  : _apiService = apiService ?? BengkelApiService(),
        _dbHelper =
            enableLocalDb ? (databaseHelper ?? DatabaseHelper.instance) : null,
        _prefsService = preferencesService ?? PreferencesService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Bengkel> _bengkelList = [];
  String _searchQuery = '';
  String _selectedKategori = 'Semua';
  final List<Bengkel> _favoritList = [];
  bool _isDarkMode = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Bengkel> get bengkelList => List.unmodifiable(_bengkelList);
  String get searchQuery => _searchQuery;
  String get selectedKategori => _selectedKategori;
  List<Bengkel> get favoritList => List.unmodifiable(_favoritList);
  bool get isDarkMode => _isDarkMode;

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

  Future<void> loadThemePreference() async {
    _isDarkMode = await _prefsService.getDarkMode();
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    await _prefsService.setDarkMode(value);
  }

  Future<void> loadFavorit() async {
    if (_dbHelper == null) return;
    final items = await _dbHelper.getAllFavorit();
    _favoritList
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  bool isFavorit(String id) {
    return _favoritList.any((b) => b.id == id);
  }

  Future<void> toggleFavorit(Bengkel bengkel) async {
    final index = _favoritList.indexWhere((b) => b.id == bengkel.id);
    if (index >= 0) {
      _favoritList.removeAt(index);
      await _dbHelper?.deleteFavorit(bengkel.id);
    } else {
      _favoritList.add(bengkel);
      await _dbHelper?.insertFavorit(bengkel);
    }
    notifyListeners();
  }

  Future<void> removeFavorit(String id) async {
    _favoritList.removeWhere((b) => b.id == id);
    await _dbHelper?.deleteFavorit(id);
    notifyListeners();
  }
}
