import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/warehouse_model.dart';
import '../../../core/theme/vistar_tokens.dart';
import '../../../core/widgets/vistar_components.dart';
import '../warehouse_detail_screen.dart';

class WarehouseCard extends StatelessWidget {
  final WarehouseModel warehouse;
  final VoidCallback? onDelete;

  const WarehouseCard({
    super.key,
    required this.warehouse,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final numFormat = NumberFormat('#,##,###');

    return VistarCard(
      padding: EdgeInsets.zero,
      showCornerS: true,
      hasGlow: false,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WarehouseDetailScreen(warehouseId: warehouse.id ?? ''),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1) Top Image Banner with Badges
          Stack(
            children: [
              Container(
                height: 160,
                width: double.infinity,
                color: VistarTokens.surface2,
                child: warehouse.coverPhotoUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: warehouse.coverPhotoUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(VistarTokens.pink),
                          ),
                        ),
                        errorWidget: (context, url, error) => Center(
                          child: Icon(
                            Icons.broken_image_rounded,
                            size: 40,
                            color: VistarTokens.txt3.withValues(alpha: 0.5),
                          ),
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.warehouse_rounded,
                          size: 48,
                          color: VistarTokens.txt3.withValues(alpha: 0.5),
                        ),
                      ),
              ),
              // Gradient Overlay for Readability
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.5),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
              ),
              // Top Badges Row (Overflow-safe)
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: VistarPill.zone(warehouse.zone)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: VistarTokens.line2, width: 1),
                            ),
                            child: Text(
                              warehouse.code,
                              style: VistarTokens.body(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VistarPill.status(warehouse.status),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: VistarTokens.line2, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.photo_library_rounded, color: Colors.white, size: 11),
                              const SizedBox(width: 3),
                              Text(
                                '${warehouse.photos.length}',
                                style: VistarTokens.body(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Bottom on Image: District & State
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: VistarTokens.pink, size: 15),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${warehouse.district}, ${warehouse.state}',
                        style: VistarTokens.body(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // 2) Card Body
          Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  warehouse.name,
                  style: VistarTokens.display(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: VistarTokens.getText(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  warehouse.detailedAddress,
                  style: VistarTokens.body(
                    fontSize: 12,
                    color: VistarTokens.getText3(context),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 14),

                // Area Metrics Container
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VistarTokens.getSurface2(context),
                    borderRadius: BorderRadius.circular(VistarTokens.rSm),
                    border: Border.all(color: VistarTokens.getLine(context), width: 1),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available Space',
                                style: VistarTokens.body(fontSize: 11, color: VistarTokens.getText3(context)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${numFormat.format(warehouse.availableSpace)} sq.ft',
                                style: VistarTokens.display(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: VistarTokens.ok,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Total W/H Size',
                                style: VistarTokens.body(fontSize: 11, color: VistarTokens.getText3(context)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${numFormat.format(warehouse.totalSize)} sq.ft',
                                style: VistarTokens.display(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: VistarTokens.getText(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: Container(
                          height: 6,
                          color: VistarTokens.getSurface3(context),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: (warehouse.occupancyPercentage / 100).clamp(0.0, 1.0),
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
                  ),
                ),

                const SizedBox(height: 14),

                // Features Badges Row
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    VistarPill(
                      label: warehouse.fireNoc ? 'Fire NOC' : 'No NOC',
                      color: warehouse.fireNoc ? VistarTokens.ok : VistarTokens.getText3(context),
                      icon: Icons.local_fire_department_rounded,
                      showDot: false,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    ),
                    VistarPill(
                      label: warehouse.craneAvailable
                          ? 'Crane (${warehouse.craneCapacityTons?.toInt() ?? 0}T)'
                          : (warehouse.suitableForCrane ? 'Crane Ready' : 'No Crane'),
                      color: (warehouse.craneAvailable || warehouse.suitableForCrane)
                          ? VistarTokens.info
                          : VistarTokens.getText3(context),
                      icon: Icons.precision_manufacturing_rounded,
                      showDot: false,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    ),
                    VistarPill(
                      label: '${warehouse.noOfDocks} Docks',
                      color: warehouse.noOfDocks > 0 ? VistarTokens.violet : VistarTokens.getText3(context),
                      icon: Icons.local_shipping_rounded,
                      showDot: false,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    ),
                    if (warehouse.officeSetupAvailable)
                      const VistarPill(
                        label: 'Office Ready',
                        color: VistarTokens.amber,
                        icon: Icons.business_center_rounded,
                        showDot: false,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                      ),
                  ],
                ),

                const SizedBox(height: 14),
                Divider(height: 1, color: VistarTokens.getLine(context)),
                const SizedBox(height: 12),

                // Contact & Quick Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Owner: ${warehouse.ownerName}',
                            style: VistarTokens.body(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: VistarTokens.getText(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (warehouse.brokerName != null && warehouse.brokerName!.isNotEmpty)
                            Text(
                              'Broker: ${warehouse.brokerName}',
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
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Call Owner',
                          style: IconButton.styleFrom(
                            backgroundColor: VistarTokens.surface2,
                            foregroundColor: VistarTokens.pink,
                            side: const BorderSide(color: VistarTokens.line),
                          ),
                          icon: const Icon(Icons.phone_rounded, size: 16),
                          onPressed: () async {
                            final telUri = Uri.parse(
                                'tel:${warehouse.ownerContact.replaceAll(RegExp(r'[^0-9+]'), '')}');
                            if (await canLaunchUrl(telUri)) {
                              await launchUrl(telUri);
                            }
                          },
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'View Google Location',
                          style: IconButton.styleFrom(
                            backgroundColor: VistarTokens.surface2,
                            foregroundColor: VistarTokens.info,
                            side: const BorderSide(color: VistarTokens.line),
                          ),
                          icon: const Icon(Icons.map_rounded, size: 16),
                          onPressed: () async {
                            if (warehouse.googleLocation.isNotEmpty) {
                              final uri = Uri.parse(warehouse.googleLocation);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
