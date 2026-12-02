class VehicleModel {
  final int id;
  final String? carId;
  final String regNo;
  final String brand;
  final String model;
  final int year;
  final String category;
  final String transmission;
  final String fuel;
  final int seats;
  final int bags;
  final double priceDay;
  final double priceHour;
  final double driverPrice;
  final double securityDeposit;
  final int freeKm;
  final double extraKm;
  final String location;
  final bool isAvailable;
  final String status;
  final String? imageUrl;
  final List<String> gallery;
  final String? acquisitionType;
  final String? ownerName;
  final String? acquisitionDate;
  final bool? isActiveFleet;

  const VehicleModel({
    required this.id,
    this.carId,
    required this.regNo,
    required this.brand,
    required this.model,
    required this.year,
    required this.category,
    required this.transmission,
    required this.fuel,
    required this.seats,
    required this.bags,
    required this.priceDay,
    required this.priceHour,
    required this.driverPrice,
    required this.securityDeposit,
    required this.freeKm,
    required this.extraKm,
    required this.location,
    required this.isAvailable,
    required this.status,
    this.imageUrl,
    this.gallery = const [],
    this.acquisitionType,
    this.ownerName,
    this.acquisitionDate,
    this.isActiveFleet,
  });

  String get fullName => '$brand $model';
  String get title => fullName;
  String get registrationNumber => regNo;
  double get driverPriceDay => driverPrice;
  double get driverPriceHour => driverPrice > 0 ? driverPrice / 24.0 : 83.33;

  String get categoryDisplay => switch (category.toLowerCase()) {
    'suv' => 'SUV',
    'mpv' => 'MPV / 7-Seater',
    'luxury' => 'Luxury',
    'sedan' => 'Premium Sedan',
    _ => 'Economy Hatchback',
  };

  static double _parseDouble(dynamic val, [double fallback = 0.0]) => switch (val) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s) ?? fallback,
    _ => fallback,
  };

  static int _parseInt(dynamic val, [int fallback = 0]) => switch (val) {
    final int i => i,
    final num n => n.toInt(),
    final String s => int.tryParse(s) ?? fallback,
    _ => fallback,
  };

  static bool _parseBool(dynamic val) => switch (val) {
    true || 1 || '1' || 'true' => true,
    _ => false,
  };

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    final parsedGallery = switch (json['gallery']) {
      final List list => list.map((e) => e.toString()).toList(),
      _ => <String>[],
    };

    final priceDay = _parseDouble(json['priceDay'] ?? json['price_day']);
    final priceHour = _parseDouble(
      json['priceHour'] ?? json['price_hour'],
      priceDay / 24,
    );

    final rawModel = (json['model'] ?? '').toString();
    final cleanModel = rawModel
        .replaceAll(RegExp(r'\s*\(?\b[Ss]unroof\b\)?', caseSensitive: false), '')
        .trim();

    return VehicleModel(
      id: _parseInt(json['id']),
      carId: json['carId']?.toString() ?? json['car_id']?.toString(),
      regNo: (json['regNo'] ?? json['reg_no'] ?? '').toString(),
      brand: (json['brand'] ?? '').toString(),
      model: cleanModel.isNotEmpty ? cleanModel : rawModel,
      year: _parseInt(json['year'], 2026),
      category: (json['category'] ?? 'economy').toString(),
      transmission: (json['transmission'] ?? 'Manual').toString(),
      fuel: (json['fuel'] ?? 'Petrol').toString(),
      seats: _parseInt(json['seats'], 5),
      bags: _parseInt(json['bags'], 2),
      priceDay: priceDay,
      priceHour: priceHour,
      driverPrice: _parseDouble(json['driverPrice'] ?? json['driver_price'], 2000.0),
      securityDeposit: _parseDouble(json['securityDeposit'] ?? json['security_deposit'], 3000.0),
      freeKm: _parseInt(json['freeKm'] ?? json['free_km'], 250),
      extraKm: _parseDouble(json['extraKm'] ?? json['extra_km'], 15.0),
      location: (json['hub'] ?? json['hubName'] ?? json['hub_name'] ?? json['location'] ?? 'Gavson Business Park, Ghansoli').toString(),
      isAvailable: _parseBool(
        json['available'] ?? json['isAvailable'] ?? json['is_available'],
      ),
      status: (json['status'] ?? 'available').toString(),
      imageUrl: json['imageUrl']?.toString() ?? json['image']?.toString(),
      gallery: parsedGallery,
      acquisitionType: (json['acquisitionType'] ?? json['acquisition_type'])?.toString(),
      ownerName: (json['ownerName'] ?? json['owner_name'])?.toString(),
      acquisitionDate: (json['acquisitionDate'] ?? json['acquisition_date'])?.toString(),
      isActiveFleet: _parseBool(json['isActiveFleet'] ?? json['is_active_fleet']),
    );
  }

  VehicleModel copyWith({
    int? id,
    String? carId,
    String? regNo,
    String? brand,
    String? model,
    int? year,
    String? category,
    String? transmission,
    String? fuel,
    int? seats,
    int? bags,
    double? priceDay,
    double? priceHour,
    double? driverPrice,
    double? securityDeposit,
    int? freeKm,
    double? extraKm,
    String? location,
    bool? isAvailable,
    String? status,
    String? imageUrl,
    List<String>? gallery,
    String? acquisitionType,
    String? ownerName,
    String? acquisitionDate,
    bool? isActiveFleet,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      regNo: regNo ?? this.regNo,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      category: category ?? this.category,
      transmission: transmission ?? this.transmission,
      fuel: fuel ?? this.fuel,
      seats: seats ?? this.seats,
      bags: bags ?? this.bags,
      priceDay: priceDay ?? this.priceDay,
      priceHour: priceHour ?? this.priceHour,
      driverPrice: driverPrice ?? this.driverPrice,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      freeKm: freeKm ?? this.freeKm,
      extraKm: extraKm ?? this.extraKm,
      location: location ?? this.location,
      isAvailable: isAvailable ?? this.isAvailable,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      gallery: gallery ?? this.gallery,
      acquisitionType: acquisitionType ?? this.acquisitionType,
      ownerName: ownerName ?? this.ownerName,
      acquisitionDate: acquisitionDate ?? this.acquisitionDate,
      isActiveFleet: isActiveFleet ?? this.isActiveFleet,
    );
  }
}
