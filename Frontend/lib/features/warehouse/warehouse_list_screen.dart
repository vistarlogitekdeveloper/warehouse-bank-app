import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/india_geo_data.dart';
import '../../core/providers/warehouse_provider.dart';
import '../../core/theme/vistar_tokens.dart';
import '../../core/widgets/vistar_components.dart';
import 'add_edit_warehouse_screen.dart';
import 'widgets/filter_sheet.dart';
import 'widgets/warehouse_card.dart';

class WarehouseListScreen extends StatefulWidget {
  const WarehouseListScreen({super.key});

  @override
  State<WarehouseListScreen> createState() => _WarehouseListScreenState();
}

class _WarehouseListScreenState extends State<WarehouseListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WarehouseProvider>().loadWarehouses();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<WarehouseProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: VistarTokens.getSurface(context),
                borderRadius: BorderRadius.circular(VistarTokens.rSm),
                border: Border.all(color: VistarTokens.getLine(context)),
              ),
              child: Image.asset(
                VistarTokens.logoMark,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.warehouse_rounded, color: VistarTokens.pink, size: 18),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Warehouse Directory',
                    style: VistarTokens.display(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: VistarTokens.getText(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${prov.warehouses.length} properties',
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
            tooltip: 'Filter Parameters',
            style: IconButton.styleFrom(
              backgroundColor: VistarTokens.getSurface2(context),
              side: BorderSide(color: VistarTokens.getLine(context)),
            ),
            icon: Badge(
              isLabelVisible: prov.hasActiveFilters,
              backgroundColor: VistarTokens.pink,
              child: Icon(Icons.tune_rounded, color: VistarTokens.getText(context), size: 18),
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const FilterSheet(),
              );
            },
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: VistarButton(
              label: 'Add',
              isSmall: true,
              icon: const Icon(Icons.add, size: 15, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditWarehouseScreen()),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Panel
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                // Search Input Field
                TextField(
                  controller: _searchCtrl,
                  style: VistarTokens.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: VistarTokens.getText(context),
                  ),
                  cursorColor: VistarTokens.pink,
                  decoration: InputDecoration(
                    hintText: 'Search by warehouse code, name, city, district, address...',
                    hintStyle: VistarTokens.body(color: VistarTokens.getText3(context), fontSize: 13),
                    prefixIcon: Icon(Icons.search_rounded, color: VistarTokens.getText3(context), size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, size: 16, color: VistarTokens.getText3(context)),
                            onPressed: () {
                              _searchCtrl.clear();
                              prov.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: VistarTokens.getSurface(context),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(VistarTokens.rSm),
                      borderSide: BorderSide(color: VistarTokens.getLine(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(VistarTokens.rSm),
                      borderSide: const BorderSide(color: VistarTokens.pink, width: 1.5),
                    ),
                  ),
                  onChanged: (val) {
                    prov.setSearchQuery(val);
                  },
                ),

                const SizedBox(height: 10),

                // Quick Zone Filter Selector
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['ALL', ...IndiaGeoData.allZones].map((zone) {
                      final isSelected = prov.selectedZone == zone || (prov.selectedZone == 'NRW' && zone == 'North Region') || (prov.selectedZone == 'WRW' && zone == 'West Region') || (prov.selectedZone == 'SRW' && zone == 'South Region') || (prov.selectedZone == 'ERW' && zone == 'East Region') || (prov.selectedZone == 'CRW' && zone == 'Central Region');
                      final color = zone == 'ALL' ? VistarTokens.pink : VistarTokens.getZoneColor(zone);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: InkWell(
                          onTap: () => prov.setZoneFilter(zone),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (zone == 'ALL' ? VistarTokens.pink.withValues(alpha: 0.2) : color.withValues(alpha: 0.2))
                                  : VistarTokens.getSurface(context),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? color : VistarTokens.getLine(context),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isSelected) ...[
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  zone == 'ALL' ? 'All Zones' : zone,
                                  style: VistarTokens.body(
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                    color: isSelected ? (VistarTokens.isDark(context) ? Colors.white : color) : VistarTokens.getText2(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Active filter banner (if any)
          if (prov.hasActiveFilters)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: VistarTokens.getSurface2(context),
                borderRadius: BorderRadius.circular(VistarTokens.rSm),
                border: Border.all(color: VistarTokens.pink.withValues(alpha: 0.3), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt_rounded, size: 14, color: VistarTokens.pink),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Filtered: ${prov.selectedZone != 'ALL' ? 'Zone: ${prov.selectedZone} • ' : ''}${prov.selectedState != 'ALL' ? 'State: ${prov.selectedState} • ' : ''}${prov.selectedDistrict != 'ALL' ? 'District: ${prov.selectedDistrict}' : ''}',
                      style: VistarTokens.body(fontSize: 11.5, color: VistarTokens.getText2(context)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      _searchCtrl.clear();
                      prov.resetFilters();
                    },
                    child: Text(
                      'Clear Filters',
                      style: VistarTokens.body(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: VistarTokens.pink,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Warehouse Grid / List
          Expanded(
            child: prov.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(VistarTokens.pink),
                    ),
                  )
                : prov.warehouses.isEmpty
                    ? Center(
                        child: VistarCard(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 48, color: VistarTokens.getText3(context)),
                              const SizedBox(height: 14),
                              Text(
                                'No Warehouses Found',
                                style: VistarTokens.display(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: VistarTokens.getText(context),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Try adjusting your search criteria or reset filters.',
                                style: VistarTokens.body(color: VistarTokens.getText3(context)),
                              ),
                              const SizedBox(height: 20),
                              VistarButton.ghost(
                                label: 'Reset All Filters',
                                icon: const Icon(Icons.refresh, size: 16),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  prov.resetFilters();
                                },
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => prov.loadWarehouses(),
                        color: VistarTokens.pink,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isDesktop = constraints.maxWidth > 950;
                            final isTablet = constraints.maxWidth > 650 && constraints.maxWidth <= 950;
                            final crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);

                            if (crossAxisCount == 1) {
                              return ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 10, 16, 80),
                                itemCount: prov.warehouses.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 16),
                                itemBuilder: (context, idx) {
                                  return WarehouseCard(warehouse: prov.warehouses[idx]);
                                },
                              );
                            } else {
                              return GridView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 10, 16, 80),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: isDesktop ? 0.82 : 0.78,
                                ),
                                itemCount: prov.warehouses.length,
                                itemBuilder: (context, idx) {
                                  return WarehouseCard(warehouse: prov.warehouses[idx]);
                                },
                              );
                            }
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
