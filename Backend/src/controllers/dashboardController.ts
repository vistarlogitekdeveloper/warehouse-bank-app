import { Request, Response } from 'express';
import prisma from '../db';

export const getDashboardStats = async (req: Request, res: Response) => {
  try {
    const [
      totalCount,
      activeCount,
      leasedCount,
      allWarehouses,
    ] = await Promise.all([
      prisma.warehouse.count(),
      prisma.warehouse.count({ where: { status: 'ACTIVE' } }),
      prisma.warehouse.count({ where: { status: 'LEASED' } }),
      prisma.warehouse.findMany({
        select: {
          id: true,
          zone: true,
          state: true,
          district: true,
          totalSize: true,
          availableSpace: true,
          fireNoc: true,
          craneAvailable: true,
          suitableForCrane: true,
          officeSetupAvailable: true,
          noOfDocks: true,
          noOfShutters: true,
        },
      }),
    ]);

    // Aggregations
    let totalAreaSqFt = 0;
    let availableAreaSqFt = 0;
    let fireNocCount = 0;
    let craneAvailableCount = 0;
    let craneSuitableCount = 0;
    let officeSetupCount = 0;
    let totalDocksCount = 0;
    let totalShuttersCount = 0;

    const zoneMap: Record<string, { count: number; totalArea: number; availableArea: number }> = {
      NRW: { count: 0, totalArea: 0, availableArea: 0 },
      WRW: { count: 0, totalArea: 0, availableArea: 0 },
      SRW: { count: 0, totalArea: 0, availableArea: 0 },
      ERW: { count: 0, totalArea: 0, availableArea: 0 },
      CRW: { count: 0, totalArea: 0, availableArea: 0 },
    };

    const stateMap: Record<string, { count: number; totalArea: number; availableArea: number }> = {};
    const districtMap: Record<string, { count: number; state: string; totalArea: number }> = {};

    for (const wh of allWarehouses) {
      totalAreaSqFt += wh.totalSize;
      availableAreaSqFt += wh.availableSpace;
      if (wh.fireNoc) fireNocCount++;
      if (wh.craneAvailable) craneAvailableCount++;
      if (wh.suitableForCrane) craneSuitableCount++;
      if (wh.officeSetupAvailable) officeSetupCount++;
      totalDocksCount += wh.noOfDocks;
      totalShuttersCount += wh.noOfShutters;

      // Zone aggregation
      if (zoneMap[wh.zone]) {
        zoneMap[wh.zone].count++;
        zoneMap[wh.zone].totalArea += wh.totalSize;
        zoneMap[wh.zone].availableArea += wh.availableSpace;
      }

      // State aggregation
      if (!stateMap[wh.state]) {
        stateMap[wh.state] = { count: 0, totalArea: 0, availableArea: 0 };
      }
      stateMap[wh.state].count++;
      stateMap[wh.state].totalArea += wh.totalSize;
      stateMap[wh.state].availableArea += wh.availableSpace;

      // District aggregation
      const dKey = `${wh.district}, ${wh.state}`;
      if (!districtMap[dKey]) {
        districtMap[dKey] = { count: 0, state: wh.state, totalArea: 0 };
      }
      districtMap[dKey].count++;
      districtMap[dKey].totalArea += wh.totalSize;
    }

    const occupiedAreaSqFt = totalAreaSqFt - availableAreaSqFt;
    const occupancyRate = totalAreaSqFt > 0 ? ((occupiedAreaSqFt / totalAreaSqFt) * 100) : 0;

    return res.json({
      summary: {
        totalWarehouses: totalCount,
        activeWarehouses: activeCount,
        leasedWarehouses: leasedCount,
        totalAreaSqFt,
        availableAreaSqFt,
        occupiedAreaSqFt,
        occupancyRate: Math.round(occupancyRate * 10) / 10,
        fireNocCount,
        fireNocPercentage: totalCount > 0 ? Math.round((fireNocCount / totalCount) * 100) : 0,
        craneAvailableCount,
        craneSuitableCount,
        officeSetupCount,
        totalDocksCount,
        totalShuttersCount,
      },
      zoneBreakdown: Object.entries(zoneMap).map(([zone, data]) => {
        const displayNames: Record<string, string> = {
          NRW: 'North Region',
          WRW: 'West Region',
          SRW: 'South Region',
          ERW: 'East Region',
          CRW: 'Central Region',
        };
        return {
          zone: displayNames[zone] || zone,
          zoneCode: zone,
          ...data,
        };
      }),
      stateDistribution: Object.entries(stateMap)
        .map(([state, data]) => ({ state, ...data }))
        .sort((a, b) => b.totalArea - a.totalArea),
      topDistricts: Object.entries(districtMap)
        .map(([district, data]) => ({ district, ...data }))
        .sort((a, b) => b.count - a.count)
        .slice(0, 10),
    });
  } catch (error: any) {
    console.error('Error in dashboard stats:', error);
    return res.status(500).json({ error: 'Failed to compute dashboard analytics', details: error.message });
  }
};
