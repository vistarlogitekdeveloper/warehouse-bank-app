import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/warehouse_model.dart';
import '../../../core/providers/warehouse_provider.dart';
import '../../../core/theme/vistar_tokens.dart';
import '../../../core/widgets/vistar_components.dart';
import 'add_edit_warehouse_screen.dart';

class WarehouseDetailScreen extends StatefulWidget {
  final String warehouseId;

  const WarehouseDetailScreen({super.key, required this.warehouseId});

  @override
  State<WarehouseDetailScreen> createState() => _WarehouseDetailScreenState();
}

class _WarehouseDetailScreenState extends State<WarehouseDetailScreen> {
  WarehouseModel? _warehouse;
  bool _isLoading = true;
  String? _error;
  int _activePhotoIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadWarehouseDetails();
  }

  Future<void> _loadWarehouseDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final wh = await context.read<WarehouseProvider>().getWarehouseById(widget.warehouseId);
      if (mounted) {
        setState(() {
          _warehouse = wh;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final numFormat = NumberFormat('#,##,###');

    if (_isLoading) {
      return Scaffold(
        backgroundColor: VistarTokens.getBg(context),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(VistarTokens.pink),
          ),
        ),
      );
    }

    if (_warehouse == null) {
      return Scaffold(
        backgroundColor: VistarTokens.getBg(context),
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Center(
          child: VistarCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 48, color: VistarTokens.bad),
                const SizedBox(height: 14),
                Text(
                  _error ?? 'Warehouse not found',
                  style: VistarTokens.body(color: VistarTokens.getText2(context)),
                ),
                const SizedBox(height: 20),
                VistarButton(
                  label: 'Retry',
                  onPressed: _loadWarehouseDetails,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final wh = _warehouse!;

    return Scaffold(
      backgroundColor: VistarTokens.getBg(context),
      appBar: AppBar(
        backgroundColor: VistarTokens.getBg2(context),
        elevation: 0,
        title: Row(
          children: [
            VistarPill.zone(wh.zone),
            const SizedBox(width: 8),
            Text(
              wh.code,
              style: VistarTokens.display(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: VistarTokens.getText(context),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Warehouse',
            icon: Icon(Icons.edit_outlined, color: VistarTokens.getText(context), size: 18),
            onPressed: () async {
              final updated = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditWarehouseScreen(existingWarehouse: wh),
                ),
              );
              if (updated == true) {
                _loadWarehouseDetails();
              }
            },
          ),
          IconButton(
            tooltip: 'Delete Warehouse',
            icon: const Icon(Icons.delete_outline_rounded, color: VistarTokens.bad, size: 18),
            onPressed: () => _confirmDelete(context, wh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 5: Hero Image Gallery (Param 5 - 6 Photos)
            if (wh.photos.isNotEmpty) ...[
              Stack(
                children: [
                  Container(
                    height: 320,
                    width: double.infinity,
                    color: VistarTokens.getSurface2(context),
                    child: CachedNetworkImage(
                      imageUrl: wh.photos[_activePhotoIndex.clamp(0, wh.photos.length - 1)].url,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(VistarTokens.pink),
                        ),
                      ),
                      errorWidget: (context, url, error) => Center(
                        child: Icon(Icons.broken_image_rounded, size: 48, color: VistarTokens.getText3(context).withValues(alpha: 0.5)),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 20,
                    right: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wh.name,
                              style: VistarTokens.display(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${wh.district}, ${wh.state}',
                              style: VistarTokens.body(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: VistarTokens.line2),
                          ),
                          child: Text(
                            'Photo ${_activePhotoIndex + 1} / ${wh.photos.length}',
                            style: VistarTokens.body(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Thumbnail strip
              Container(
                height: 72,
                color: VistarTokens.getSurface(context),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  scrollDirection: Axis.horizontal,
                  itemCount: wh.photos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final isSelected = _activePhotoIndex == idx;
                    return InkWell(
                      onTap: () => setState(() => _activePhotoIndex = idx),
                      child: Container(
                        width: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? VistarTokens.pink : VistarTokens.getLine(context),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CachedNetworkImage(
                          imageUrl: wh.photos[idx].url,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Divider(height: 1, color: VistarTokens.getLine(context)),
            ],

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1, 2, 3, 4: Location & Address Section
                  const VistarSectionTitle(
                    title: 'Location & Geography',
                    subtitle: 'State, district, industrial hub & GPS navigation',
                  ),
                  const SizedBox(height: 14),

                  VistarCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_rounded, color: VistarTokens.pink, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${wh.district}, ${wh.state}',
                                    style: VistarTokens.display(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: VistarTokens.getText(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    wh.detailedAddress,
                                    style: VistarTokens.body(
                                      fontSize: 13,
                                      color: VistarTokens.getText2(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (wh.googleLocation.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          VistarButton.ghost(
                            label: 'Open in Google Maps / GPS Navigation',
                            width: double.infinity,
                            icon: const Icon(Icons.map_rounded, size: 16, color: VistarTokens.info),
                            onPressed: () async {
                              final uri = Uri.parse(wh.googleLocation);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 6 & 7: Space & Area Metrics
                  const VistarSectionTitle(
                    title: 'Space & Capacity Specifications',
                    subtitle: 'Total warehouse size, ready available space & occupancy',
                  ),
                  const SizedBox(height: 14),

                  VistarCard(
                    padding: const EdgeInsets.all(18),
                    showCornerS: true,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildSpecItem(
                                context,
                                'Total W/H Size',
                                '${numFormat.format(wh.totalSize)} sq.ft',
                                Icons.square_foot_rounded,
                                color: VistarTokens.getText(context),
                              ),
                            ),
                            Expanded(
                              child: _buildSpecItem(
                                context,
                                'Available Space',
                                '${numFormat.format(wh.availableSpace)} sq.ft',
                                Icons.check_circle_outline_rounded,
                                color: VistarTokens.ok,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            height: 8,
                            color: VistarTokens.getSurface3(context),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: (wh.occupancyPercentage / 100).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: VistarTokens.ribbon,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${wh.occupancyPercentage.toStringAsFixed(1)}% Occupied',
                              style: VistarTokens.body(fontSize: 11.5, color: VistarTokens.getText3(context)),
                            ),
                            Text(
                              '${(100 - wh.occupancyPercentage).toStringAsFixed(1)}% Available',
                              style: VistarTokens.body(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: VistarTokens.ok,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 10-16: Infrastructure & Compliance Grid
                  const VistarSectionTitle(
                    title: 'Infrastructure & Compliance Features',
                    subtitle: 'Full 16-point compliance & operational parameter audit',
                  ),
                  const SizedBox(height: 14),

                  VistarCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: '10. Fire NOC',
                                value: wh.fireNoc ? 'Certified / Compliant' : 'No / Pending',
                                isPositive: wh.fireNoc,
                              ),
                            ),
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: '11. Crane Available',
                                value: wh.craneAvailable
                                    ? 'Yes (${wh.craneCapacityTons?.toInt() ?? 0} Tons)'
                                    : 'No',
                                isPositive: wh.craneAvailable,
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 24, color: VistarTokens.getLine(context)),
                        Row(
                          children: [
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: '12. Suitable for Crane',
                                value: wh.suitableForCrane ? 'Yes / Ready' : 'No',
                                isPositive: wh.suitableForCrane,
                              ),
                            ),
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: '13. No. of Shutters',
                                value: '${wh.noOfShutters} Shutters',
                                isPositive: wh.noOfShutters > 0,
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 24, color: VistarTokens.getLine(context)),
                        Row(
                          children: [
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: '14. No. of Docks',
                                value: '${wh.noOfDocks} Loading Docks',
                                isPositive: wh.noOfDocks > 0,
                              ),
                            ),
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: '15. Dock_Levelers',
                                value: '${wh.noOfDockLevelers} Dock Levelers',
                                isPositive: wh.noOfDockLevelers > 0,
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 24, color: VistarTokens.getLine(context)),
                        Row(
                          children: [
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: 'Floor Load Capacity',
                                value: wh.floorLoadCapacity != null
                                    ? '${wh.floorLoadCapacity} Tons/sq.m'
                                    : 'Standard Industrial Load',
                                isPositive: wh.floorLoadCapacity != null && wh.floorLoadCapacity! > 0,
                              ),
                            ),
                            Expanded(
                              child: _buildParameterRow(
                                context,
                                title: '16. Office Setup Available',
                                value: wh.officeSetupAvailable
                                    ? 'Yes ${wh.officeAreaSqFt != null ? "(${wh.officeAreaSqFt?.toInt()} sq.ft)" : ""}'
                                    : 'No Office',
                                isPositive: wh.officeSetupAvailable,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 8 & 9: Owner & Broker Contacts Card
                  const VistarSectionTitle(
                    title: 'Direct Stakeholder Contacts',
                    subtitle: 'Property ownership and broker representative details',
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      // 8: Owner Card
                      Expanded(
                        child: VistarCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '8. OWNER DETAILS',
                                style: VistarTokens.body(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: VistarTokens.getText3(context),
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                wh.ownerName,
                                style: VistarTokens.display(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: VistarTokens.getText(context),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                wh.ownerContact,
                                style: VistarTokens.body(
                                  fontSize: 13,
                                  color: VistarTokens.getText2(context),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  IconButton(
                                    style: IconButton.styleFrom(
                                      backgroundColor: VistarTokens.ok.withValues(alpha: 0.16),
                                      foregroundColor: VistarTokens.ok,
                                      side: BorderSide(color: VistarTokens.ok.withValues(alpha: 0.3)),
                                    ),
                                    icon: const Icon(Icons.phone_rounded, size: 16),
                                    onPressed: () => _callPhone(wh.ownerContact),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    style: IconButton.styleFrom(
                                      backgroundColor: VistarTokens.getSurface2(context),
                                      foregroundColor: VistarTokens.getText2(context),
                                      side: BorderSide(color: VistarTokens.getLine(context)),
                                    ),
                                    icon: const Icon(Icons.copy_rounded, size: 16),
                                    onPressed: () => _copyToClipboard(context, wh.ownerContact),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // 9: Broker Card
                      Expanded(
                        child: VistarCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '9. BROKER DETAILS',
                                style: VistarTokens.body(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: VistarTokens.getText3(context),
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                wh.brokerName?.isNotEmpty == true ? wh.brokerName! : 'Direct / No Broker',
                                style: VistarTokens.display(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: VistarTokens.getText(context),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                wh.brokerContact?.isNotEmpty == true ? wh.brokerContact! : 'N/A',
                                style: VistarTokens.body(
                                  fontSize: 13,
                                  color: VistarTokens.getText2(context),
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (wh.brokerContact?.isNotEmpty == true)
                                Row(
                                  children: [
                                    IconButton(
                                      style: IconButton.styleFrom(
                                        backgroundColor: VistarTokens.info.withValues(alpha: 0.16),
                                        foregroundColor: VistarTokens.info,
                                        side: BorderSide(color: VistarTokens.info.withValues(alpha: 0.3)),
                                      ),
                                      icon: const Icon(Icons.phone_rounded, size: 16),
                                      onPressed: () => _callPhone(wh.brokerContact!),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      style: IconButton.styleFrom(
                                        backgroundColor: VistarTokens.getSurface2(context),
                                        foregroundColor: VistarTokens.getText2(context),
                                        side: BorderSide(color: VistarTokens.getLine(context)),
                                      ),
                                      icon: const Icon(Icons.copy_rounded, size: 16),
                                      onPressed: () => _copyToClipboard(context, wh.brokerContact!),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  'Direct Owner Listing',
                                  style: VistarTokens.body(fontSize: 12, color: VistarTokens.getText3(context)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (wh.notes != null && wh.notes!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const VistarSectionTitle(
                      title: 'Additional Facility Notes',
                      subtitle: 'Internal operational remarks and constraints',
                    ),
                    const SizedBox(height: 12),
                    VistarCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        wh.notes!,
                        style: VistarTokens.body(
                          fontSize: 13,
                          color: VistarTokens.getText(context),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecItem(BuildContext context, String label, String value, IconData icon, {required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: VistarTokens.body(fontSize: 11, color: VistarTokens.getText3(context)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: VistarTokens.display(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildParameterRow(BuildContext context, {required String title, required String value, required bool isPositive}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: VistarTokens.body(fontSize: 11.5, color: VistarTokens.getText3(context)),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              isPositive ? Icons.check_circle_rounded : Icons.cancel_outlined,
              size: 15,
              color: isPositive ? VistarTokens.ok : VistarTokens.getText3(context),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                value,
                style: VistarTokens.body(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isPositive ? VistarTokens.getText(context) : VistarTokens.getText3(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _callPhone(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied "$text" to clipboard', style: const TextStyle(color: Colors.white)),
        backgroundColor: VistarTokens.getSurface3(context),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WarehouseModel wh) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VistarTokens.getSurface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VistarTokens.r),
          side: BorderSide(color: VistarTokens.getLine2(context)),
        ),
        title: Text(
          'Delete Warehouse?',
          style: VistarTokens.display(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: VistarTokens.getText(context),
          ),
        ),
        content: Text(
          'Are you sure you want to delete ${wh.name} (${wh.code}) from the bank? This action cannot be undone.',
          style: VistarTokens.body(color: VistarTokens.getText2(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: VistarTokens.body(color: VistarTokens.getText3(context))),
          ),
          VistarButton.danger(
            label: 'Delete',
            isSmall: true,
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<WarehouseProvider>().deleteWarehouse(wh.id!);
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
