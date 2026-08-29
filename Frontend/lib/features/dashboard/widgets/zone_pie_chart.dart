import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/dashboard_stats_model.dart';
import '../../../core/theme/vistar_tokens.dart';
import '../../../core/widgets/vistar_components.dart';

class ZonePieChart extends StatefulWidget {
  final List<ZoneStat> zoneData;

  const ZonePieChart({super.key, required this.zoneData});

  @override
  State<ZonePieChart> createState() => _ZonePieChartState();
}

class _ZonePieChartState extends State<ZonePieChart> {
  int touchedIndex = -1;
  final NumberFormat _formatter = NumberFormat.compact();

  @override
  Widget build(BuildContext context) {
    final activeZones = widget.zoneData.where((z) => z.totalArea > 0).toList();
    final double totalCapacity = activeZones.fold(0.0, (sum, item) => sum + item.totalArea);

    if (activeZones.isEmpty || totalCapacity == 0) {
      return Center(
        child: Text(
          'No zone data available',
          style: VistarTokens.body(color: VistarTokens.getText3(context)),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 420;

        final chartWidget = AspectRatio(
          aspectRatio: isCompact ? 1.3 : 1.15,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 3,
              centerSpaceRadius: isCompact ? 28 : 36,
              sections: List.generate(activeZones.length, (i) {
                final isTouched = i == touchedIndex;
                final radius = isTouched ? 46.0 : 38.0;
                final zone = activeZones[i];
                final color = VistarTokens.getZoneColor(zone.zone);
                final pct = ((zone.totalArea / totalCapacity) * 100).toStringAsFixed(0);

                return PieChartSectionData(
                  color: color,
                  value: zone.totalArea,
                  title: '$pct%',
                  radius: radius,
                  titleStyle: VistarTokens.display(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        );

        final legendWidget = isCompact
            ? Wrap(
                spacing: 8,
                runSpacing: 8,
                children: activeZones.map((zone) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: VistarTokens.getSurface2(context),
                      borderRadius: BorderRadius.circular(VistarTokens.rSm),
                      border: Border.all(color: VistarTokens.getLine(context)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: VistarTokens.getZoneColor(zone.zone),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${zone.zone}: ${_formatter.format(zone.totalArea)} sq.ft',
                          style: VistarTokens.body(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: VistarTokens.getText2(context),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: activeZones.map((zone) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.5),
                    child: Row(
                      children: [
                        Flexible(child: VistarPill.zone(zone.zone)),
                        const SizedBox(width: 8),
                        Text(
                          '${_formatter.format(zone.totalArea)} sq.ft',
                          style: VistarTokens.body(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: VistarTokens.getText2(context),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );

        if (isCompact) {
          return Column(
            children: [
              chartWidget,
              const SizedBox(height: 12),
              legendWidget,
            ],
          );
        }

        return Row(
          children: [
            Expanded(flex: 3, child: chartWidget),
            const SizedBox(width: 16),
            Expanded(flex: 3, child: legendWidget),
          ],
        );
      },
    );
  }
}
