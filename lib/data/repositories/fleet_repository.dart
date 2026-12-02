import '''../../core/constants/api_endpoints.dart''';
import '''../../core/network/api_client.dart''';
import '''../models/vehicle_model.dart''';

class FleetRepository {
  final ApiClient _apiClient;

  FleetRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<VehicleModel>> getVehicles({
    String? category,
    bool? availableOnly,
  }) async {
    final Map<String, dynamic> params = {};
    if (category != null && category != '''all''') {
      params['''category'''] = category;
    }
    if (availableOnly == true) {
      params['''available'''] = 1;
    }

    final response = await _apiClient.get(
      ApiEndpoints.vehicles,
      queryParameters: params.isNotEmpty ? params : null,
    );

    if (response is Map<String, dynamic> && response['''vehicles'''] is List) {
      return (response['''vehicles'''] as List)
          .map((v) => VehicleModel.fromJson(v as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<VehicleModel>> getActiveFleet() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.activeFleet);
      if (response is Map<String, dynamic> && response['activeFleet'] is List) {
        final list = (response['activeFleet'] as List)
            .map((v) => VehicleModel.fromJson(v as Map<String, dynamic>))
            .where(
              (v) =>
                  !v.regNo.toUpperCase().contains('ZIP') && v.regNo.isNotEmpty,
            )
            .toList();
        if (list.isNotEmpty) return list;
      }
    } catch (_) {}
    return [];
  }

  Future<VehicleModel?> getVehicleDetail(String regNo) async {
    final Map<String, dynamic> qp = int.tryParse(regNo) != null
        ? {'id': regNo, 'regNo': regNo}
        : {'regNo': regNo};
    final response = await _apiClient.get(
      ApiEndpoints.vehicleDetail,
      queryParameters: qp,
    );

    if (response is Map<String, dynamic> && response['''vehicle'''] != null) {
      return VehicleModel.fromJson(
        response['''vehicle'''] as Map<String, dynamic>,
      );
    }
    return null;
  }
}
