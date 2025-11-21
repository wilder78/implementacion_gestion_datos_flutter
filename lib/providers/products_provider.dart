// lib/providers/products_provider.dart

import 'package:flutter/material.dart';
import '../models/product.dart';
import '../data/mock_data.dart'; // Para obtener los datos mock de productos

/// Define las opciones de ordenamiento para la lista de productos.
enum SortOption { name, priceAsc, priceDesc, popularity }

class ProductsProvider with ChangeNotifier {
  // 1. Array de productos (datos fuente)
  List<Product> _allProducts = [];

  // 2. Lista de productos a mostrar (aplicando filtros/ordenamiento)
  List<Product> _displayedProducts = [];

  // 3. Estado de carga (loading)
  bool _isLoading = false;

  // 4. Filtros y Ordenamiento (Estado interno)
  String _currentSearchQuery = '';
  String _currentCategoryFilter = 'all';
  SortOption _currentSortOption = SortOption.popularity;

  // Getters públicos
  List<Product> get displayedProducts => _displayedProducts;
  bool get isLoading => _isLoading;
  String get currentCategoryFilter => _currentCategoryFilter;
  SortOption get currentSortOption => _currentSortOption;

  ProductsProvider() {
    // Cargar los productos al inicializar el provider
    fetchProducts();
  }

  /// Simula la carga de productos de una API de forma asíncrona.
  /// (Requisito: Simular respuestas asíncronas con setTimeout [cite: 65])
  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    // Simular el tiempo de espera de la API
    await Future.delayed(const Duration(seconds: 1));

    try {
      // Convertir los mapas de mock data a objetos Product
      _allProducts = MockData.products
          .map((data) => Product.fromMap(data))
          .toList();

      // Aplicar filtros iniciales (generalmente ninguno)
      _applyFiltersAndSorting();
    } catch (e) {
      // Manejo adecuado de errores (ej. mostrar un mensaje en la UI) [cite: 73]
      print('Error al cargar productos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Funcionalidades de Filtrado y Ordenamiento ---

  /// 1. Función para aplicar filtros de búsqueda (search query) [cite: 14]
  void setSearchQuery(String query) {
    _currentSearchQuery = query.toLowerCase();
    _applyFiltersAndSorting();
  }

  /// 2. Función para aplicar filtros de categorización [cite: 14]
  void setCategoryFilter(String category) {
    _currentCategoryFilter = category;
    _applyFiltersAndSorting();
  }

  /// 3. Función para aplicar ordenamiento (por precio, nombre, popularidad) [cite: 15]
  void setSortOption(SortOption option) {
    _currentSortOption = option;
    _applyFiltersAndSorting();
  }

  /// Lógica central para aplicar todos los filtros y el ordenamiento.
  void _applyFiltersAndSorting() {
    List<Product> results = _allProducts;

    // A. Aplicar Filtro de Categoría
    if (_currentCategoryFilter != 'all') {
      results = results
          .where((p) => p.category == _currentCategoryFilter)
          .toList();
    }

    // B. Aplicar Filtro de Búsqueda
    if (_currentSearchQuery.isNotEmpty) {
      results = results
          .where(
            (p) =>
                p.name.toLowerCase().contains(_currentSearchQuery) ||
                p.description.toLowerCase().contains(_currentSearchQuery),
          )
          .toList();
    }

    // C. Aplicar Ordenamiento
    results.sort((a, b) {
      switch (_currentSortOption) {
        case SortOption.name:
          return a.name.compareTo(b.name);
        case SortOption.priceAsc:
          return a.price.compareTo(b.price);
        case SortOption.priceDesc:
          return b.price.compareTo(a.price);
        case SortOption.popularity:
        default:
          // Simular popularidad basándose en el rating
          return b.rating.compareTo(a.rating);
      }
    });

    _displayedProducts = results;

    // Aquí es donde se implementaría la lógica de Paginación o Scroll Infinito [cite: 17]
    // Por simplicidad, se omite esa lógica inicial, pero debe estar contemplada aquí.

    notifyListeners();
  }
}
