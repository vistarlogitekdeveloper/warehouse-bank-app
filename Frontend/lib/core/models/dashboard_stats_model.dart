class DashboardSummary {
  final int totalWarehouses;
  final int activeWarehouses;
  final int leasedWarehouses;
  final double totalAreaSqFt;
  final double availableAreaSqFt;
  final double occupiedAreaSqFt;
  final double occupancyRate;
  final int fireNocCount;
  final int fireNocPercentage;
  final int craneAvailableCount;
  final int craneSuitableCount;
  final int officeSetupCount;
  final int totalDocksCount;
  final int totalShuttersCount;

  DashboardSummary({
    required this.totalWarehouses,
    required this.activeWarehouses,
    required this.leasedWarehouses,
    required this.totalAreaSqFt,
    required this.availableAreaSqFt,
    required this.occupiedAreaSqFt,
    required this.occupancyRate,
    required this.fireNocCount,
    required this.fireNocPercentage,
    required this.craneAvailableCount,
    required this.craneSuitableCount,
    required this.officeSetupCount,
    required this.totalDocksCount,
    required this.totalShuttersCount,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalWarehouses: json['totalWarehouses'] ?? 0,
      activeWarehouses: json['activeWarehouses'] ?? 0,
      leasedWarehouses: json['leasedWarehouses'] ?? 0,
      totalAreaSqFt: (json['totalAreaSqFt'] as num?)?.toDouble() ?? 0.0,
      availableAreaSqFt: (json['availableAreaSqFt'] as num?)?.toDouble() ?? 0.0,
      occupiedAreaSqFt: (json['occupiedAreaSqFt'] as num?)?.toDouble() ?? 0.0,
      occupancyRate: (json['occupancyRate'] as num?)?.toDouble() ?? 0.0,
      fireNocCount: json['fireNocCount'] ?? 0,
      fireNocPercentage: json['fireNocPercentage'] ?? 0,
      craneAvailableCount: json['craneAvailableCount'] ?? 0,
      craneSuitableCount: json['craneSuitableCount'] ?? 0,
      officeSetupCount: json['officeSetupCount'] ?? 0,
      totalDocksCount: json['totalDocksCount'] ?? 0,
      totalShuttersCount: json['totalShuttersCount'] ?? 0,
    );
  }
}

class ZoneStat {
  final String zone;
  final int count;
  final double totalArea;
  final double availableArea;

  ZoneStat({
    required this.zone,
    required this.count,
    required this.totalArea,
    required this.availableArea,
  });

  factory ZoneStat.fromJson(Map<String, dynamic> json) {
    return ZoneStat(
      zone: json['zone'] ?? '',
      count: json['count'] ?? 0,
      totalArea: (json['totalArea'] as num?)?.toDouble() ?? 0.0,
      availableArea: (json['availableArea'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class StateStat {
  final String state;
  final int count;
  final double totalArea;
  final double availableArea;

  StateStat({
    required this.state,
    required this.count,
    required this.totalArea,
    required this.availableArea,
  });

  factory StateStat.fromJson(Map<String, dynamic> json) {
    return StateStat(
      state: json['state'] ?? '',
      count: json['count'] ?? 0,
      totalArea: (json['totalArea'] as num?)?.toDouble() ?? 0.0,
      availableArea: (json['availableArea'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DistrictStat {
  final String district;
  final String state;
  final int count;
  final double totalArea;

  DistrictStat({
    required this.district,
    required this.state,
    required this.count,
    required this.totalArea,
  });

  factory DistrictStat.fromJson(Map<String, dynamic> json) {
    return DistrictStat(
      district: json['district'] ?? '',
      state: json['state'] ?? '',
      count: json['count'] ?? 0,
      totalArea: (json['totalArea'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DashboardStatsModel {
  final DashboardSummary summary;
  final List<ZoneStat> zoneBreakdown;
  final List<StateStat> stateDistribution;
  final List<DistrictStat> topDistricts;

  DashboardStatsModel({
    required this.summary,
    required this.zoneBreakdown,
    required this.stateDistribution,
    required this.topDistricts,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      summary: DashboardSummary.fromJson(json['summary'] ?? {}),
      zoneBreakdown: (json['zoneBreakdown'] as List<dynamic>? ?? [])
          .map((z) => ZoneStat.fromJson(z as Map<String, dynamic>))
          .toList(),
      stateDistribution: (json['stateDistribution'] as List<dynamic>? ?? [])
          .map((s) => StateStat.fromJson(s as Map<String, dynamic>))
          .toList(),
      topDistricts: (json['topDistricts'] as List<dynamic>? ?? [])
          .map((d) => DistrictStat.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}
