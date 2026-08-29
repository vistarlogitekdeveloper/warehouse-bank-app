import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/india_geo_data.dart';
import '../../../core/providers/warehouse_provider.dart';
import '../../../core/theme/vistar_tokens.dart';
import '../../../core/widgets/vistar_components.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const FilterSheet(),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String _zone;
  late String _state;
  late String _district;
  bool? _fireNoc;
  bool? _crane;
  bool? _suitableCrane;
  bool? _office;

  @override
  void initState() {
    super.initState();
    final prov = context.read<WarehouseProvider>();
    _zone = prov.selectedZone;
    _state = prov.selectedState;
    _district = prov.selectedDistrict;
    _fireNoc = prov.filterFireNoc;
    _crane = prov.filterCrane;
    _suitableCrane = prov.filterSuitableForCrane;
    _office = prov.filterOffice;
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<WarehouseProvider>();

    return Container(
      decoration: BoxDecoration(
        color: VistarTokens.getSurface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(VistarTokens.rLg)),
        border: Border.all(color: VistarTokens.getLine(context), width: 1),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: VistarTokens.getText3(context).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const VistarSectionTitle(
                  title: 'Filter Warehouses',
                  subtitle: 'Refine portfolio search by region & specs',
                ),
                TextButton(
                  onPressed: () {
                    prov.resetFilters();
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Reset All',
                    style: VistarTokens.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VistarTokens.bad,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 1. Zone Filter Chips
            Text(
              'REGION / ZONE',
              style: VistarTokens.body(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: VistarTokens.getText3(context),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['ALL', ...IndiaGeoData.allZones].map((z) {
                final isSelected = _zone == z || (_zone == 'NRW' && z == 'North Region') || (_zone == 'WRW' && z == 'West Region') || (_zone == 'SRW' && z == 'South Region') || (_zone == 'ERW' && z == 'East Region') || (_zone == 'CRW' && z == 'Central Region');
                final color = z == 'ALL' ? VistarTokens.pink : VistarTokens.getZoneColor(z);
                return InkWell(
                  onTap: () => setState(() => _zone = z),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (z == 'ALL' ? VistarTokens.pink.withValues(alpha: 0.2) : color.withValues(alpha: 0.2))
                          : VistarTokens.getSurface2(context),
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
                          z == 'ALL' ? 'All Zones' : z,
                          style: VistarTokens.body(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected ? (VistarTokens.isDark(context) ? Colors.white : color) : VistarTokens.getText2(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // 2. State & District Selectors
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STATE',
                        style: VistarTokens.body(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: VistarTokens.getText3(context),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: prov.states.contains(_state) ? _state : 'ALL',
                        isExpanded: true,
                        dropdownColor: VistarTokens.getSurface2(context),
                        style: VistarTokens.body(color: VistarTokens.getText(context)),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: VistarTokens.getSurface2(context),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(VistarTokens.rSm),
                            borderSide: BorderSide(color: VistarTokens.getLine(context)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(VistarTokens.rSm),
                            borderSide: const BorderSide(color: VistarTokens.pink),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(value: 'ALL', child: Text('All States')),
                          ...prov.states.map((s) => DropdownMenuItem(value: s, child: Text(s))),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _state = val ?? 'ALL';
                            _district = 'ALL';
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DISTRICT',
                        style: VistarTokens.body(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: VistarTokens.getText3(context),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _district,
                        isExpanded: true,
                        dropdownColor: VistarTokens.getSurface2(context),
                        style: VistarTokens.body(color: VistarTokens.getText(context)),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: VistarTokens.getSurface2(context),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(VistarTokens.rSm),
                            borderSide: BorderSide(color: VistarTokens.getLine(context)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(VistarTokens.rSm),
                            borderSide: const BorderSide(color: VistarTokens.pink),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(value: 'ALL', child: Text('All Districts')),
                          if (_state != 'ALL')
                            ...IndiaGeoData.getDistrictsForState(_state).map((d) => DropdownMenuItem(value: d, child: Text(d))),
                        ],
                        onChanged: (val) {
                          setState(() => _district = val ?? 'ALL');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 3. Compliance & Amenities Toggles
            Text(
              'COMPLIANCE & INFRASTRUCTURE',
              style: VistarTokens.body(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: VistarTokens.getText3(context),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterToggle(
                  label: 'Fire NOC Certified',
                  isSelected: _fireNoc == true,
                  color: VistarTokens.ok,
                  icon: Icons.local_fire_department_rounded,
                  onTap: () => setState(() => _fireNoc = _fireNoc == true ? null : true),
                ),
                _buildFilterToggle(
                  label: 'Crane Installed',
                  isSelected: _crane == true,
                  color: VistarTokens.info,
                  icon: Icons.precision_manufacturing_rounded,
                  onTap: () => setState(() => _crane = _crane == true ? null : true),
                ),
                _buildFilterToggle(
                  label: 'Suitable for Crane',
                  isSelected: _suitableCrane == true,
                  color: VistarTokens.violet,
                  icon: Icons.precision_manufacturing_outlined,
                  onTap: () => setState(() => _suitableCrane = _suitableCrane == true ? null : true),
                ),
                _buildFilterToggle(
                  label: 'Office Setup Ready',
                  isSelected: _office == true,
                  color: VistarTokens.amber,
                  icon: Icons.business_center_rounded,
                  onTap: () => setState(() => _office = _office == true ? null : true),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Apply Button
            VistarButton(
              label: 'Apply Filters',
              width: double.infinity,
              icon: const Icon(Icons.done_all_rounded, size: 16, color: Colors.white),
              onPressed: () {
                prov.setZoneFilter(_zone);
                prov.setStateFilter(_state);
                prov.setDistrictFilter(_district);
                prov.setAdvancedFilters(
                  fireNoc: _fireNoc,
                  crane: _crane,
                  suitableForCrane: _suitableCrane,
                  office: _office,
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterToggle({
    required String label,
    required bool isSelected,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VistarTokens.rSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.16) : VistarTokens.getSurface2(context),
          borderRadius: BorderRadius.circular(VistarTokens.rSm),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.5) : VistarTokens.getLine(context),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? color : VistarTokens.getText3(context),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: VistarTokens.body(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? (VistarTokens.isDark(context) ? Colors.white : color) : VistarTokens.getText2(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
