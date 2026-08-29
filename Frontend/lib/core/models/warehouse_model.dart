class WarehousePhotoModel {
  final String? id;
  final String url;
  final String? caption;
  final bool isCover;
  final int orderIndex;

  WarehousePhotoModel({
    this.id,
    required this.url,
    this.caption,
    this.isCover = false,
    this.orderIndex = 0,
  });

  factory WarehousePhotoModel.fromJson(Map<String, dynamic> json) {
    return WarehousePhotoModel(
      id: json['id'],
      url: json['url'] ?? '',
      caption: json['caption'],
      isCover: json['isCover'] ?? false,
      orderIndex: json['orderIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'url': url,
      if (caption != null) 'caption': caption,
      'isCover': isCover,
      'orderIndex': orderIndex,
    };
  }
}

class WarehouseModel {
  final String? id;
  final String code;
  final String name;
  final String zone; // NRW, WRW, SRW, ERW, CRW

  // 1: State
  final String state;
  // 2: District
  final String district;
  // 3: Detailed Address
  final String detailedAddress;
  // 4: Google Location
  final String googleLocation;

  // 5: Warehouse Photos (minimum 6)
  final List<WarehousePhotoModel> photos;

  // 6: Total W/H size (sq. ft.)
  final double totalSize;
  // 7: Available space (sq. ft.)
  final double availableSpace;

  // 8: Owner Contact
  final String ownerName;
  final String ownerContact;

  // 9: Broker Contact
  final String? brokerName;
  final String? brokerContact;

  // 10: Fire NOC
  final bool fireNoc;

  // 11: Crane Available
  final bool craneAvailable;
  final double? craneCapacityTons;

  // 12: Suitable for Crane
  final bool suitableForCrane;

  // 13: No. of Shutters
  final int noOfShutters;

  // 14: No. of Docks
  final int noOfDocks;

  // 15: No. of Dock Levelers
  final int noOfDockLevelers;

  // Floor Load Capacity (Tons/sq.m)
  final double? floorLoadCapacity;

  // 16: Office setup Available
  final bool officeSetupAvailable;
  final double? officeAreaSqFt;

  final String? notes;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  WarehouseModel({
    this.id,
    required this.code,
    required this.name,
    required this.zone,
    required this.state,
    required this.district,
    required this.detailedAddress,
    required this.googleLocation,
    required this.photos,
    required this.totalSize,
    required this.availableSpace,
    required this.ownerName,
    required this.ownerContact,
    this.brokerName,
    this.brokerContact,
    this.fireNoc = false,
    this.craneAvailable = false,
    this.craneCapacityTons,
    this.suitableForCrane = false,
    this.noOfShutters = 0,
    this.noOfDocks = 0,
    this.noOfDockLevelers = 0,
    this.floorLoadCapacity,
    this.officeSetupAvailable = false,
    this.officeAreaSqFt,
    this.notes,
    this.status = 'ACTIVE',
    this.createdAt,
    this.updatedAt,
  });

  // Derived properties
  double get occupiedSpace => (totalSize - availableSpace).clamp(0, totalSize);
  double get occupancyPercentage => totalSize > 0 ? (occupiedSpace / totalSize) * 100 : 0.0;
  String get coverPhotoUrl => photos.isNotEmpty
      ? (photos.firstWhere((p) => p.isCover, orElse: () => photos.first).url)
      : '';

  factory WarehouseModel.fromJson(Map<String, dynamic> json) {
    return WarehouseModel(
      id: json['id'],
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      zone: json['zone'] ?? 'NRW',
      state: json['state'] ?? '',
      district: json['district'] ?? '',
      detailedAddress: json['detailedAddress'] ?? '',
      googleLocation: json['googleLocation'] ?? '',
      photos: (json['photos'] as List<dynamic>? ?? [])
          .map((p) => WarehousePhotoModel.fromJson(p as Map<String, dynamic>))
          .toList(),
      totalSize: (json['totalSize'] as num?)?.toDouble() ?? 0.0,
      availableSpace: (json['availableSpace'] as num?)?.toDouble() ?? 0.0,
      ownerName: json['ownerName'] ?? '',
      ownerContact: json['ownerContact'] ?? '',
      brokerName: json['brokerName'],
      brokerContact: json['brokerContact'],
      fireNoc: json['fireNoc'] ?? false,
      craneAvailable: json['craneAvailable'] ?? false,
      craneCapacityTons: (json['craneCapacityTons'] as num?)?.toDouble(),
      suitableForCrane: json['suitableForCrane'] ?? false,
      noOfShutters: (json['noOfShutters'] as num?)?.toInt() ?? 0,
      noOfDocks: (json['noOfDocks'] as num?)?.toInt() ?? 0,
      noOfDockLevelers: (json['noOfDockLevelers'] as num?)?.toInt() ?? 0,
      floorLoadCapacity: (json['floorLoadCapacity'] as num?)?.toDouble(),
      officeSetupAvailable: json['officeSetupAvailable'] ?? false,
      officeAreaSqFt: (json['officeAreaSqFt'] as num?)?.toDouble(),
      notes: json['notes'],
      status: json['status'] ?? 'ACTIVE',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'zone': zone,
      'state': state,
      'district': district,
      'detailedAddress': detailedAddress,
      'googleLocation': googleLocation,
      'photos': photos.map((p) => p.toJson()).toList(),
      'totalSize': totalSize,
      'availableSpace': availableSpace,
      'ownerName': ownerName,
      'ownerContact': ownerContact,
      if (brokerName != null) 'brokerName': brokerName,
      if (brokerContact != null) 'brokerContact': brokerContact,
      'fireNoc': fireNoc,
      'craneAvailable': craneAvailable,
      if (craneCapacityTons != null) 'craneCapacityTons': craneCapacityTons,
      'suitableForCrane': suitableForCrane,
      'noOfShutters': noOfShutters,
      'noOfDocks': noOfDocks,
      'noOfDockLevelers': noOfDockLevelers,
      if (floorLoadCapacity != null) 'floorLoadCapacity': floorLoadCapacity,
      'officeSetupAvailable': officeSetupAvailable,
      if (officeAreaSqFt != null) 'officeAreaSqFt': officeAreaSqFt,
      if (notes != null) 'notes': notes,
      'status': status,
    };
  }
}
