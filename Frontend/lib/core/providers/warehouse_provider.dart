import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../constants/india_geo_data.dart';
import '../models/warehouse_model.dart';
import '../services/api_service.dart';

class WarehouseProvider with ChangeNotifier {
  final ApiService _apiService;

  // A request can finish after sign-out has thrown this provider away.
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  List<WarehouseModel> _warehouses = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Active filters
  String _searchQuery = '';
  String _selectedZone = 'ALL';
  String _selectedState = 'ALL';
  String _selectedDistrict = 'ALL';
  double? _minSize;
  double? _maxSize;
  double? _minAvailable;
  bool? _fireNocFilter;
  bool? _craneFilter;
  bool? _suitableForCraneFilter;
  bool? _officeFilter;

  // Geo metadata - Pre-populated with complete India Geo Data (36 states & UTs, 750+ districts)
  List<String> _states = IndiaGeoData.allStates;
  Map<String, List<String>> _districtsByState = Map.from(IndiaGeoData.statesAndDistricts);
  List<Map<String, dynamic>> _zones = [];

  // Getters
  List<WarehouseModel> get warehouses => _warehouses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  String get selectedZone => _selectedZone;
  String get selectedState => _selectedState;
  String get selectedDistrict => _selectedDistrict;
  double? get minSize => _minSize;
  double? get maxSize => _maxSize;
  double? get minAvailable => _minAvailable;
  bool? get fireNocFilter => _fireNocFilter;
  bool? get craneFilter => _craneFilter;
  bool? get suitableForCraneFilter => _suitableForCraneFilter;
  bool? get officeFilter => _officeFilter;

  // Filter aliases
  bool? get filterFireNoc => _fireNocFilter;
  bool? get filterCrane => _craneFilter;
  bool? get filterSuitableForCrane => _suitableForCraneFilter;
  bool? get filterOffice => _officeFilter;

  List<String> get states => _states;
  List<String> get districtsForSelectedState => _selectedState != 'ALL' && _districtsByState.containsKey(_selectedState)
      ? _districtsByState[_selectedState]!
      : [];
  List<Map<String, dynamic>> get zones => _zones;

  bool get hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedZone != 'ALL' ||
      _selectedState != 'ALL' ||
      _selectedDistrict != 'ALL' ||
      _minSize != null ||
      _maxSize != null ||
      _minAvailable != null ||
      _fireNocFilter != null ||
      _craneFilter != null ||
      _suitableForCraneFilter != null ||
      _officeFilter != null;

  WarehouseProvider([ApiService? apiService]) : _apiService = apiService ?? ApiService() {
    loadGeoMetadata();
    loadWarehouses();
  }

  Future<void> loadGeoMetadata() async {
    try {
      final data = await _apiService.getGeoMetadata();
      if (data.isNotEmpty) {
        _states = List<String>.from(data['states'] ?? []);
        final dists = data['districtsByState'] as Map<String, dynamic>? ?? {};
        _districtsByState = dists.map((k, v) => MapEntry(k, List<String>.from(v ?? [])));
        _zones = List<Map<String, dynamic>>.from(data['zones'] ?? []);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> loadWarehouses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _warehouses = await _apiService.getWarehouses(
        search: _searchQuery,
        zone: _selectedZone,
        state: _selectedState,
        district: _selectedDistrict,
        minSize: _minSize,
        maxSize: _maxSize,
        minAvailable: _minAvailable,
        fireNoc: _fireNocFilter,
        craneAvailable: _craneFilter,
        suitableForCrane: _suitableForCraneFilter,
        officeSetupAvailable: _officeFilter,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadWarehouses();
  }

  void setZoneFilter(String zone) {
    _selectedZone = zone;
    loadWarehouses();
  }

  void setStateFilter(String state) {
    _selectedState = state;
    _selectedDistrict = 'ALL';
    loadWarehouses();
  }

  void setDistrictFilter(String district) {
    _selectedDistrict = district;
    loadWarehouses();
  }

  void setAdvancedFilters({
    double? minSize,
    double? maxSize,
    double? minAvailable,
    bool? fireNoc,
    bool? crane,
    bool? suitableForCrane,
    bool? office,
  }) {
    _minSize = minSize;
    _maxSize = maxSize;
    _minAvailable = minAvailable;
    _fireNocFilter = fireNoc;
    _craneFilter = crane;
    _suitableForCraneFilter = suitableForCrane;
    _officeFilter = office;
    loadWarehouses();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedZone = 'ALL';
    _selectedState = 'ALL';
    _selectedDistrict = 'ALL';
    _minSize = null;
    _maxSize = null;
    _minAvailable = null;
    _fireNocFilter = null;
    _craneFilter = null;
    _suitableForCraneFilter = null;
    _officeFilter = null;
    loadWarehouses();
  }

  Future<WarehouseModel> getWarehouseById(String id) async {
    return await _apiService.getWarehouseById(id);
  }

  Future<List<String>> uploadPhotos(List<PlatformFile> files) async {
    return await _apiService.uploadPhotos(files);
  }

  Future<WarehouseModel> createWarehouse(WarehouseModel warehouse) async {
    final created = await _apiService.createWarehouse(warehouse);
    _warehouses.insert(0, created);
    notifyListeners();
    return created;
  }

  Future<WarehouseModel> updateWarehouse(String id, WarehouseModel warehouse) async {
    final updated = await _apiService.updateWarehouse(id, warehouse);
    final idx = _warehouses.indexWhere((w) => w.id == id);
    if (idx != -1) {
      _warehouses[idx] = updated;
      notifyListeners();
    }
    return updated;
  }

  Future<void> deleteWarehouse(String id) async {
    await _apiService.deleteWarehouse(id);
    _warehouses.removeWhere((w) => w.id == id);
    notifyListeners();
  }
}
