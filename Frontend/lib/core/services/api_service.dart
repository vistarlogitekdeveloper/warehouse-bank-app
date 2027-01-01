import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../constants/api_constants.dart';
import '../models/warehouse_model.dart';
import '../models/dashboard_stats_model.dart';

/// A photo upload that did not happen, in words fit to show the user.
class UploadException implements Exception {
  final String message;
  const UploadException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  final http.Client _client = http.Client();

  // 1. Fetch Warehouses with query filters
  Future<List<WarehouseModel>> getWarehouses({
    String? search,
    String? zone,
    String? state,
    String? district,
    double? minSize,
    double? maxSize,
    double? minAvailable,
    bool? fireNoc,
    bool? craneAvailable,
    bool? suitableForCrane,
    bool? officeSetupAvailable,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (zone != null && zone.isNotEmpty && zone != 'ALL') queryParams['zone'] = zone;
    if (state != null && state.isNotEmpty && state != 'ALL') queryParams['state'] = state;
    if (district != null && district.isNotEmpty && district != 'ALL') queryParams['district'] = district;
    if (minSize != null && minSize > 0) queryParams['minSize'] = minSize.toString();
    if (maxSize != null && maxSize > 0) queryParams['maxSize'] = maxSize.toString();
    if (minAvailable != null && minAvailable > 0) queryParams['minAvailable'] = minAvailable.toString();
    if (fireNoc != null) queryParams['fireNoc'] = fireNoc.toString();
    if (craneAvailable != null) queryParams['craneAvailable'] = craneAvailable.toString();
    if (suitableForCrane != null) queryParams['suitableForCrane'] = suitableForCrane.toString();
    if (officeSetupAvailable != null) queryParams['officeSetupAvailable'] = officeSetupAvailable.toString();

    final uri = Uri.parse(ApiConstants.warehouses).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    try {
      final response = await _client.get(uri);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List list = decoded['data'] ?? [];
        return list.map((item) => WarehouseModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load warehouses: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching warehouses: $e');
      rethrow;
    }
  }

  // 2. Fetch single warehouse
  Future<WarehouseModel> getWarehouseById(String id) async {
    final uri = Uri.parse('${ApiConstants.warehouses}/$id');
    final response = await _client.get(uri);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return WarehouseModel.fromJson(decoded['data']);
    } else {
      throw Exception('Failed to load warehouse: ${response.body}');
    }
  }

  // 3. Create Warehouse
  Future<WarehouseModel> createWarehouse(WarehouseModel warehouse) async {
    final uri = Uri.parse(ApiConstants.warehouses);
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(warehouse.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return WarehouseModel.fromJson(decoded['data']);
    } else {
      final decoded = jsonDecode(response.body);
      final msg = decoded['error'] ?? response.body;
      throw Exception(msg);
    }
  }

  // 4. Update Warehouse
  Future<WarehouseModel> updateWarehouse(String id, WarehouseModel warehouse) async {
    final uri = Uri.parse('${ApiConstants.warehouses}/$id');
    final response = await _client.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(warehouse.toJson()),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return WarehouseModel.fromJson(decoded['data']);
    } else {
      final decoded = jsonDecode(response.body);
      throw Exception(decoded['error'] ?? 'Update failed');
    }
  }

  // 5. Delete Warehouse
  Future<void> deleteWarehouse(String id) async {
    final uri = Uri.parse('${ApiConstants.warehouses}/$id');
    final response = await _client.delete(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to delete warehouse');
    }
  }

  // 6. Upload Photos
  Future<List<String>> uploadPhotos(List<PlatformFile> files) async {
    if (files.isEmpty) return [];

    try {
      final uri = Uri.parse(ApiConstants.uploadPhotos);
      final request = http.MultipartRequest('POST', uri);

      for (final file in files) {
        // The server takes a part only if it says it is an image; left unsaid,
        // it goes as a generic file and the whole upload is refused.
        final type = MediaType.parse(
          lookupMimeType(file.name, headerBytes: file.bytes) ?? 'application/octet-stream',
        );
        if (file.bytes != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'photos',
            file.bytes!,
            filename: file.name,
            contentType: type,
          ));
        } else if (file.path != null && !kIsWeb) {
          request.files.add(await http.MultipartFile.fromPath(
            'photos',
            file.path!,
            filename: file.name,
            contentType: type,
          ));
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List photosList = decoded['photos'] ?? [];
        return photosList.map((p) => p['url'].toString()).toList();
      } else {
        throw UploadException(_uploadRefusal(response));
      }
    } on UploadException {
      rethrow;
    } catch (e) {
      if (kDebugMode) print('Upload failed: $e');
      throw const UploadException('Cannot reach the server. Check your connection and try again.');
    }
  }

  String _uploadRefusal(http.Response response) {
    try {
      return jsonDecode(response.body)['error']['message'] as String;
    } catch (_) {
      return 'The server did not accept the photos (${response.statusCode}). Try again.';
    }
  }

  // 7. Fetch Dashboard Stats
  Future<DashboardStatsModel> getDashboardStats() async {
    final uri = Uri.parse(ApiConstants.dashboardStats);
    final response = await _client.get(uri);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return DashboardStatsModel.fromJson(decoded);
    } else {
      throw Exception('Failed to fetch dashboard stats');
    }
  }

  // 8. Fetch Geo Metadata
  Future<Map<String, dynamic>> getGeoMetadata() async {
    final uri = Uri.parse(ApiConstants.geoMetadata);
    final response = await _client.get(uri);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {};
    }
  }
}
