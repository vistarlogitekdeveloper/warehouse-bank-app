import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/providers/dashboard_provider.dart';
import '../../core/providers/warehouse_provider.dart';
import '../../core/theme/vistar_tokens.dart';
import '../../core/widgets/vistar_components.dart';
import 'widgets/kpi_card.dart';
import 'widgets/zone_pie_chart.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int)? onNavigateToTab;

  const DashboardScreen({super.key, this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final dashboardProv = context.watch<DashboardProvider>();
    final numFormat = NumberFormat('#,##,###');

    if (dashboardProv.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(VistarTokens.pink),
        ),
      );
    }

    final stats = dashboardProv.stats;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: VistarTokens.getSurface(context),
                borderRadius: BorderRadius.circular(VistarTokens.rSm),
                border: Border.all(color: VistarTokens.getLine(context), width: 1),
              ),
              child: Image.asset(
                VistarTokens.logoMark,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.warehouse_rounded,
                  color: VistarTokens.pink,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Warehouse Bank',
                    style: VistarTokens.display(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: VistarTokens.getText(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Analytics & Portfolio',
                    style: VistarTokens.body(
                      fontSize: 11,
                      color: VistarTokens.getText3(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Dashboard',
            icon: Icon(Icons.refresh_rounded, color: VistarTokens.getText2(context)),
            onPressed: () {
              dashboardProv.loadStats();
              context.read<WarehouseProvider>().loadWarehouses();
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: stats == null
          ? Center(
              child: VistarCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 48, color: VistarTokens.bad),
                    const SizedBox(height: 14),
                    Text(
                      dashboardProv.errorMessage ?? 'Unable to connect to Warehouse API',
                      style: VistarTokens.body(color: VistarTokens.getText2(context)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    VistarButton(
                      label: 'Retry Connection',
                      icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                      onPressed: () => dashboardProv.loadStats(),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => dashboardProv.loadStats(),
              color: VistarTokens.pink,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1) Highlights Banner with Signature Gradient & S Swoosh
                    LayoutBuilder(
                      builder: (context, bannerConstraints) {
                        final isDesktopBanner = bannerConstraints.maxWidth > 650;
                        return VistarCard(
                          padding: const EdgeInsets.all(18),
                          showCornerS: true,
                          hasGlow: true,
                          child: isDesktopBanner
                              ? Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            crossAxisAlignment: WrapCrossAlignment.center,
                                            children: [
                                              const VistarPill(
                                                label: 'PORTFOLIO OVERVIEW',
                                                color: VistarTokens.pink,
                                              ),
                                              Text(
                                                'Live Synchronized',
                                                style: VistarTokens.body(
                                                  fontSize: 11,
                                                  color: VistarTokens.getText3(context),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            'Warehouse Bank Network',
                                            style: VistarTokens.display(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w800,
                                              color: VistarTokens.getText(context),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Managing ${stats.summary.totalWarehouses} verified industrial properties across India.',
                                            style: VistarTokens.body(
                                              fontSize: 13,
                                              color: VistarTokens.getText2(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    VistarButton(
                                      label: 'Explore Bank',
                                      icon: const Icon(Icons.explore_rounded, size: 16, color: Colors.white),
                                      onPressed: () {
                                        if (onNavigateToTab != null) {
                                          onNavigateToTab!(1);
                                        }
                                      },
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        const VistarPill(
                                          label: 'PORTFOLIO OVERVIEW',
                                          color: VistarTokens.pink,
                                        ),
                                        Text(
                                          'Live Synchronized',
                                          style: VistarTokens.body(
                                            fontSize: 11,
                                            color: VistarTokens.getText3(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Warehouse Bank Network',
                                      style: VistarTokens.display(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: VistarTokens.getText(context),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Managing ${stats.summary.totalWarehouses} verified industrial properties across India.',
                                      style: VistarTokens.body(
                                        fontSize: 12,
                                        color: VistarTokens.getText2(context),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: VistarButton(
                                        label: 'Explore Bank',
                                        icon: const Icon(Icons.explore_rounded, size: 16, color: Colors.white),
                                        onPressed: () {
                                          if (onNavigateToTab != null) {
                                            onNavigateToTab!(1);
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // 2) Section Header: Core Metrics
                    const VistarSectionTitle(
                      title: 'Core Portfolio Metrics',
                      subtitle: 'Real-time area, occupancy & registration totals',
                    ),
                    const SizedBox(height: 14),

                    // Primary KPI Cards Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth > 950
                            ? 4
                            : constraints.maxWidth > 600
                                ? 2
                                : 1;
                        return GridView.count(
                          crossAxisCount: crossAxisCount,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: constraints.maxWidth > 950
                              ? 1.45
                              : constraints.maxWidth > 600
                                  ? 1.35
                                  : 1.85,
                          children: [
                            KpiCard(
                              title: 'Total Warehouses',
                              value: stats.summary.totalWarehouses.toString(),
                              subtitle: '${stats.summary.activeWarehouses} Active • ${stats.summary.leasedWarehouses} Leased',
                              icon: Icons.domain_rounded,
                              accentColor: VistarTokens.pink,
                            ),
                            KpiCard(
                              title: 'Total Storage Area',
                              value: '${numFormat.format(stats.summary.totalAreaSqFt)} sq.ft',
                              subtitle: 'Across registered sites',
                              icon: Icons.aspect_ratio_rounded,
                              accentColor: VistarTokens.purple,
                            ),
                            KpiCard(
                              title: 'Available Space',
                              value: '${numFormat.format(stats.summary.availableAreaSqFt)} sq.ft',
                              subtitle: 'Ready for allocation',
                              icon: Icons.event_available_rounded,
                              accentColor: VistarTokens.ok,
                            ),
                            KpiCard(
                              title: 'Occupancy Rate',
                              value: '${stats.summary.occupancyRate}%',
                              subtitle: '${numFormat.format(stats.summary.occupiedAreaSqFt)} sq.ft occupied',
                              icon: Icons.pie_chart_rounded,
                              accentColor: VistarTokens.warn,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // 3) Section Header: Compliance & Infrastructure
                    const VistarSectionTitle(
                      title: 'Infrastructure & Compliance Readiness',
                      subtitle: 'Fire safety certifications, crane readiness & dock metrics',
                    ),
                    const SizedBox(height: 14),

                    // Secondary Specs & Compliance Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth > 950
                            ? 4
                            : constraints.maxWidth > 600
                                ? 2
                                : 1;
                        return GridView.count(
                          crossAxisCount: crossAxisCount,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: constraints.maxWidth > 950
                              ? 1.45
                              : constraints.maxWidth > 600
                                  ? 1.35
                                  : 1.85,
                          children: [
                            KpiCard(
                              title: 'Fire NOC Compliance',
                              value: '${stats.summary.fireNocCount} (${stats.summary.fireNocPercentage}%)',
                              subtitle: 'Certified Fire Safety',
                              icon: Icons.local_fire_department_rounded,
                              accentColor: VistarTokens.orange,
                            ),
                            KpiCard(
                              title: 'Crane Equipped',
                              value: '${stats.summary.craneAvailableCount} Units',
                              subtitle: '${stats.summary.craneSuitableCount} Suitable for Crane',
                              icon: Icons.precision_manufacturing_rounded,
                              accentColor: VistarTokens.info,
                            ),
                            KpiCard(
                              title: 'Loading Infrastructure',
                              value: '${stats.summary.totalDocksCount} Docks',
                              subtitle: '${stats.summary.totalShuttersCount} Shutters • Levelers ready',
                              icon: Icons.local_shipping_rounded,
                              accentColor: VistarTokens.violet,
                            ),
                            KpiCard(
                              title: 'Office Setup Ready',
                              value: '${stats.summary.officeSetupCount} Properties',
                              subtitle: 'Furnished Admin / Office',
                              icon: Icons.business_center_rounded,
                              accentColor: VistarTokens.amber,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 28),

                    // 4) Analytics Row: Zone Breakdown & State Distribution
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 850;
                        return isWide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _buildZoneCard(stats.zoneBreakdown),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 5,
                                    child: _buildStateDistributionCard(context, stats.stateDistribution, numFormat),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _buildZoneCard(stats.zoneBreakdown),
                                  const SizedBox(height: 16),
                                  _buildStateDistributionCard(context, stats.stateDistribution, numFormat),
                                ],
                              );
                      },
                    ),

                    const SizedBox(height: 24),

                    // 5) Top Districts Distribution Table
                    _buildTopDistrictsCard(context, stats.topDistricts, numFormat),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildZoneCard(dynamic zoneBreakdown) {
    return VistarCard(
      padding: const EdgeInsets.all(20),
      showCornerS: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VistarSectionTitle(
            title: 'Zone Inventory Share',
            subtitle: 'Capacity distribution by geographic zone',
          ),
          const SizedBox(height: 16),
          ZonePieChart(zoneData: zoneBreakdown),
        ],
      ),
    );
  }

  Widget _buildStateDistributionCard(BuildContext context, dynamic stateDistribution, NumberFormat numFormat) {
    final double maxArea = stateDistribution.isNotEmpty
        ? stateDistribution.map((s) => s.totalArea).reduce((a, b) => a > b ? a : b)
        : 1.0;

    return VistarCard(
      padding: const EdgeInsets.all(20),
      showCornerS: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VistarSectionTitle(
            title: 'State-wise Capacity',
            subtitle: 'Logistics footprint across major states',
          ),
          const SizedBox(height: 16),
          if (stateDistribution.isEmpty)
            Center(
              child: Text(
                'No state data available',
                style: VistarTokens.body(color: VistarTokens.getText3(context)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: (stateDistribution.length as int).clamp(0, 5),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final stateItem = stateDistribution[idx];
                final progress = maxArea > 0 ? (stateItem.totalArea / maxArea).clamp(0.0, 1.0) : 0.0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${stateItem.state} (${stateItem.count} WH)',
                          style: VistarTokens.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VistarTokens.getText(context),
                          ),
                        ),
                        Text(
                          '${numFormat.format(stateItem.totalArea)} sq.ft',
                          style: VistarTokens.display(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: VistarTokens.pink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 7,
                        color: VistarTokens.getSurface3(context),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: VistarTokens.ribbon,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildTopDistrictsCard(BuildContext context, dynamic topDistricts, NumberFormat numFormat) {
    return VistarCard(
      padding: const EdgeInsets.all(20),
      showCornerS: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VistarSectionTitle(
            title: 'Top Industrial Logistics Clusters',
            subtitle: 'Major industrial hubs categorized by district',
          ),
          const SizedBox(height: 16),
          if (topDistricts.isEmpty)
            Text(
              'No district clusters registered yet.',
              style: VistarTokens.body(color: VistarTokens.getText3(context)),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: topDistricts.map<Widget>((d) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: VistarTokens.getSurface2(context),
                    borderRadius: BorderRadius.circular(VistarTokens.rSm),
                    border: Border.all(color: VistarTokens.getLine(context), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.pin_drop_rounded, size: 14, color: VistarTokens.pink),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${d.district} ',
                                style: VistarTokens.body(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: VistarTokens.getText(context),
                                ),
                              ),
                              TextSpan(
                                text: '(${d.count} WH • ${numFormat.format(d.totalArea)} sq.ft)',
                                style: VistarTokens.body(
                                  fontSize: 11,
                                  color: VistarTokens.getText3(context),
                                ),
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
