import { Request, Response } from 'express';
import { Prisma } from '@prisma/client';
import prisma from '../db';
import { warehouseSchema } from '../validators/warehouseValidator';

export const getWarehouses = async (req: Request, res: Response) => {
  try {
    const {
      search,
      zone,
      state,
      district,
      minSize,
      maxSize,
      minAvailable,
      fireNoc,
      craneAvailable,
      suitableForCrane,
      officeSetupAvailable,
      status,
      sortBy = 'createdAt',
      sortOrder = 'desc',
      page = '1',
      limit = '50',
    } = req.query;

    const whereClause: any = {};

    if (search) {
      const q = String(search).trim();
      whereClause.OR = [
        { name: { contains: q, mode: 'insensitive' } },
        { code: { contains: q, mode: 'insensitive' } },
        { detailedAddress: { contains: q, mode: 'insensitive' } },
        { state: { contains: q, mode: 'insensitive' } },
        { district: { contains: q, mode: 'insensitive' } },
        { ownerName: { contains: q, mode: 'insensitive' } },
        { brokerName: { contains: q, mode: 'insensitive' } },
      ];
    }

    if (zone && String(zone) !== 'ALL') {
      const z = String(zone).trim().toLowerCase();
      let mappedZone: any = String(zone);
      if (z.includes('north') || z === 'nrw') mappedZone = 'NRW';
      else if (z.includes('west') || z === 'wrw') mappedZone = 'WRW';
      else if (z.includes('south') || z === 'srw') mappedZone = 'SRW';
      else if (z.includes('east') || z === 'erw') mappedZone = 'ERW';
      else if (z.includes('central') || z === 'crw') mappedZone = 'CRW';
      whereClause.zone = mappedZone;
    }
    if (state) whereClause.state = { equals: String(state), mode: 'insensitive' };
    if (district) whereClause.district = { equals: String(district), mode: 'insensitive' };
    if (status) whereClause.status = String(status);

    if (minSize || maxSize) {
      whereClause.totalSize = {};
      if (minSize) whereClause.totalSize.gte = Number(minSize);
      if (maxSize) whereClause.totalSize.lte = Number(maxSize);
    }

    if (minAvailable) {
      whereClause.availableSpace = { gte: Number(minAvailable) };
    }

    if (fireNoc !== undefined && fireNoc !== '') {
      whereClause.fireNoc = String(fireNoc).toLowerCase() === 'true';
    }

    if (craneAvailable !== undefined && craneAvailable !== '') {
      whereClause.craneAvailable = String(craneAvailable).toLowerCase() === 'true';
    }

    if (suitableForCrane !== undefined && suitableForCrane !== '') {
      whereClause.suitableForCrane = String(suitableForCrane).toLowerCase() === 'true';
    }

    if (officeSetupAvailable !== undefined && officeSetupAvailable !== '') {
      whereClause.officeSetupAvailable = String(officeSetupAvailable).toLowerCase() === 'true';
    }

    const pageNum = Math.max(1, parseInt(String(page)) || 1);
    const limitNum = Math.max(1, parseInt(String(limit)) || 50);
    const skip = (pageNum - 1) * limitNum;

    const [total, warehouses] = await Promise.all([
      prisma.warehouse.count({ where: whereClause }),
      prisma.warehouse.findMany({
        where: whereClause,
        include: {
          photos: {
            orderBy: { orderIndex: 'asc' },
          },
        },
        orderBy: {
          [String(sortBy)]: String(sortOrder).toLowerCase() === 'asc' ? 'asc' : 'desc',
        },
        skip,
        take: limitNum,
      }),
    ]);

    return res.json({
      data: warehouses,
      pagination: {
        total,
        page: pageNum,
        limit: limitNum,
        totalPages: Math.ceil(total / limitNum),
      },
    });
  } catch (error: any) {
    console.error('Error fetching warehouses:', error);
    return res.status(500).json({ error: 'Failed to fetch warehouses', details: error.message });
  }
};

export const getWarehouseById = async (req: Request, res: Response) => {
  try {
    const id = String(req.params.id);
    const warehouse = await prisma.warehouse.findUnique({
      where: { id },
      include: {
        photos: {
          orderBy: { orderIndex: 'asc' },
        },
      },
    });

    if (!warehouse) {
      return res.status(404).json({ error: 'Warehouse not found' });
    }

    return res.json({ data: warehouse });
  } catch (error: any) {
    console.error('Error fetching warehouse:', error);
    return res.status(500).json({ error: 'Failed to fetch warehouse details', details: error.message });
  }
};

export const createWarehouse = async (req: Request, res: Response) => {
  try {
    const parsed = warehouseSchema.safeParse(req.body);
    if (!parsed.success) {
      return res.status(400).json({
        error: 'Validation failed',
        issues: parsed.error.issues,
      });
    }

    const data = parsed.data;

    // Generate unique code if not given
    let code = data.code;
    if (!code) {
      const count = await prisma.warehouse.count();
      code = `WH-${(count + 1).toString().padStart(4, '0')}`;
    }

    const { photos, ...warehouseData } = data;

    const newWarehouse = await prisma.warehouse.create({
      data: {
        ...warehouseData,
        code,
        photos: {
          create: photos.map((p, idx) => ({
            url: p.url,
            caption: p.caption || `Photo ${idx + 1}`,
            isCover: p.isCover ?? (idx === 0),
            orderIndex: p.orderIndex ?? idx,
          })),
        },
      },
      include: {
        photos: true,
      },
    });

    return res.status(201).json({
      message: 'Warehouse created successfully',
      data: newWarehouse,
    });
  } catch (error: any) {
    console.error('Error creating warehouse:', error);
    return res.status(500).json({ error: 'Failed to create warehouse', details: error.message });
  }
};

export const updateWarehouse = async (req: Request, res: Response) => {
  try {
    const id = String(req.params.id);
    const parsed = warehouseSchema.safeParse(req.body);
    if (!parsed.success) {
      return res.status(400).json({
        error: 'Validation failed',
        issues: parsed.error.issues,
      });
    }

    const { photos, ...warehouseData } = parsed.data;

    const updated = await prisma.$transaction(async (tx: Prisma.TransactionClient) => {
      // Delete old photos
      await tx.warehousePhoto.deleteMany({
        where: { warehouseId: id },
      });

      // Update warehouse & create new photos
      return tx.warehouse.update({
        where: { id },
        data: {
          ...warehouseData,
          photos: {
            create: photos.map((p, idx) => ({
              url: p.url,
              caption: p.caption || `Photo ${idx + 1}`,
              isCover: p.isCover ?? (idx === 0),
              orderIndex: p.orderIndex ?? idx,
            })),
          },
        },
        include: {
          photos: { orderBy: { orderIndex: 'asc' } },
        },
      });
    });

    return res.json({
      message: 'Warehouse updated successfully',
      data: updated,
    });
  } catch (error: any) {
    console.error('Error updating warehouse:', error);
    return res.status(500).json({ error: 'Failed to update warehouse', details: error.message });
  }
};

export const deleteWarehouse = async (req: Request, res: Response) => {
  try {
    const id = String(req.params.id);
    await prisma.warehouse.delete({
      where: { id },
    });

    return res.json({ message: 'Warehouse deleted successfully' });
  } catch (error: any) {
    console.error('Error deleting warehouse:', error);
    return res.status(500).json({ error: 'Failed to delete warehouse', details: error.message });
  }
};
