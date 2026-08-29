import { z } from 'zod';

const normalizeZone = (val: unknown): 'NRW' | 'WRW' | 'SRW' | 'ERW' | 'CRW' => {
  if (typeof val === 'string') {
    const s = val.trim().toLowerCase();
    if (s.includes('north') || s === 'nrw') return 'NRW';
    if (s.includes('west') || s === 'wrw') return 'WRW';
    if (s.includes('south') || s === 'srw') return 'SRW';
    if (s.includes('east') || s === 'erw') return 'ERW';
    if (s.includes('central') || s === 'crw') return 'CRW';
  }
  return 'NRW';
};

export const warehouseSchema = z.object({
  code: z.string().optional(),
  name: z.string().min(2, 'Warehouse name must be at least 2 characters'),
  zone: z.preprocess(normalizeZone, z.enum(['NRW', 'WRW', 'SRW', 'ERW', 'CRW'])).default('NRW'),
  
  // 1: State
  state: z.string().min(1, 'State is required'),
  // 2: District
  district: z.string().min(1, 'District is required'),
  // 3: Detailed Address
  detailedAddress: z.string().min(5, 'Detailed address is required'),
  // 4: Google Location
  googleLocation: z.string().min(3, 'Google Maps location or URL is required'),
  
  // 5: Photos (min 6 validation)
  photos: z.array(
    z.object({
      url: z.string().min(1, 'Valid photo URL required'),
      caption: z.string().optional(),
      isCover: z.boolean().optional().default(false),
      orderIndex: z.number().int().optional().default(0),
    })
  ).min(6, 'Minimum 6 warehouse photos are required'),
  
  // 6: Total W/H size
  totalSize: z.coerce.number().positive('Total warehouse size must be greater than 0'),
  // 7: Available space
  availableSpace: z.coerce.number().min(0, 'Available space cannot be negative'),
  
  // 8: Owner Contact
  ownerName: z.string().min(2, 'Owner name is required'),
  ownerContact: z.string().min(7, 'Owner contact number/email is required'),
  
  // 9: Broker Contact
  brokerName: z.string().optional().nullable(),
  brokerContact: z.string().optional().nullable(),
  
  // 10: Fire NOC
  fireNoc: z.boolean().default(false),
  
  // 11: Crane Available
  craneAvailable: z.boolean().default(false),
  craneCapacityTons: z.coerce.number().optional().nullable(),
  
  // 12: Suitable for Crane
  suitableForCrane: z.boolean().default(false),
  
  // 13: No. of Shutters
  noOfShutters: z.coerce.number().int().min(0).default(0),
  
  // 14: No. of Docks
  noOfDocks: z.coerce.number().int().min(0).default(0),
  
  // 15: No. of Dock Levelers
  noOfDockLevelers: z.coerce.number().int().min(0).default(0),
  
  // Floor Load Capacity (Tons/sq.m)
  floorLoadCapacity: z.coerce.number().optional().nullable(),
  
  // 16: Office setup Available
  officeSetupAvailable: z.boolean().default(false),
  officeAreaSqFt: z.coerce.number().optional().nullable(),
  
  notes: z.string().optional().nullable(),
  status: z.enum(['ACTIVE', 'LEASED', 'UNDER_MAINTENANCE']).default('ACTIVE'),
}).refine(data => data.availableSpace <= data.totalSize, {
  message: 'Available space cannot exceed total warehouse size',
  path: ['availableSpace'],
});

export type WarehouseInput = z.infer<typeof warehouseSchema>;
