import { PrismaClient, Zone } from '@prisma/client';

const prisma = new PrismaClient();

const sampleWarehouses = [
  {
    code: 'WH-NRW-1001',
    name: 'Apex Logistics Hub - Gurgaon Prime',
    zone: Zone.NRW,
    state: 'Haryana',
    district: 'Gurugram',
    detailedAddress: 'Plot 42-45, Sector 8, IMT Manesar, Gurugram, Haryana - 122051',
    googleLocation: 'https://maps.google.com/?q=28.3588,76.9380',
    totalSize: 125000,
    availableSpace: 45000,
    ownerName: 'Rajendra Verma (Verma Realty Estates)',
    ownerContact: '+91 98112 34567',
    brokerName: 'Anil Mehra (CBRE Logistics)',
    brokerContact: '+91 99991 22334',
    fireNoc: true,
    craneAvailable: true,
    craneCapacityTons: 15,
    suitableForCrane: true,
    noOfShutters: 12,
    noOfDocks: 8,
    noOfDockLevelers: 6,
    officeSetupAvailable: true,
    officeAreaSqFt: 5000,
    notes: 'Grade A facility with FM2 flooring, 12m clear height, 24/7 power backup and truck parking aprons.',
    photos: [
      'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1553413077-190dd305871c?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1587293852726-70cdb56c2866?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1578575437130-527eed3abbec?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1616401784845-180882ba9ba8?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1565610222536-ef125c59da2e?auto=format&fit=crop&w=1200&q=80',
    ],
  },
  {
    code: 'WH-WRW-2002',
    name: 'Bhiwandi Central Cargo Park',
    zone: Zone.WRW,
    state: 'Maharashtra',
    district: 'Thane',
    detailedAddress: 'Building B3, Mumbai-Nashik Expressway, Mankoli Naka, Bhiwandi, Thane, Maharashtra - 421302',
    googleLocation: 'https://maps.google.com/?q=19.2968,73.0645',
    totalSize: 200000,
    availableSpace: 110000,
    ownerName: 'Sanjay Deshmukh (Deshmukh Logistics Ltd)',
    ownerContact: '+91 98200 44556',
    brokerName: 'Kunal Patel (JLL Industrial)',
    brokerContact: '+91 98222 33445',
    fireNoc: true,
    craneAvailable: false,
    craneCapacityTons: null,
    suitableForCrane: true,
    noOfShutters: 24,
    noOfDocks: 16,
    noOfDockLevelers: 12,
    officeSetupAvailable: true,
    officeAreaSqFt: 8000,
    notes: 'Direct expressway connectivity, ESFR sprinkler system, automated weighbridge at entry.',
    photos: [
      'https://images.unsplash.com/photo-1587293852726-70cdb56c2866?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1553413077-190dd305871c?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1578575437130-527eed3abbec?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1616401784845-180882ba9ba8?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1565610222536-ef125c59da2e?auto=format&fit=crop&w=1200&q=80',
    ],
  },
  {
    code: 'WH-SRW-3003',
    name: 'Hosakote Tech & FMCG Warehousing',
    zone: Zone.SRW,
    state: 'Karnataka',
    district: 'Bangalore Rural',
    detailedAddress: 'Sy. No. 89/1B, Pillagumpa Industrial Area, Hosakote, Bengaluru, Karnataka - 562114',
    googleLocation: 'https://maps.google.com/?q=13.0673,77.7981',
    totalSize: 95000,
    availableSpace: 95000,
    ownerName: 'Venkatesh Murthy',
    ownerContact: '+91 94480 12345',
    brokerName: 'Ramesh Reddy (South India Warehousing)',
    brokerContact: '+91 98450 67890',
    fireNoc: true,
    craneAvailable: true,
    craneCapacityTons: 10,
    suitableForCrane: true,
    noOfShutters: 10,
    noOfDocks: 6,
    noOfDockLevelers: 4,
    officeSetupAvailable: true,
    officeAreaSqFt: 3500,
    notes: 'Brand new construction ready for occupation. 100% compliant with industrial safety norms.',
    photos: [
      'https://images.unsplash.com/photo-1553413077-190dd305871c?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1587293852726-70cdb56c2866?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1578575437130-527eed3abbec?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1616401784845-180882ba9ba8?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1565610222536-ef125c59da2e?auto=format&fit=crop&w=1200&q=80',
    ],
  },
  {
    code: 'WH-ERW-4004',
    name: 'Dankuni Multi-Modal Freight Terminal',
    zone: Zone.ERW,
    state: 'West Bengal',
    district: 'Hooghly',
    detailedAddress: 'Delhi Road Bypass, Dankuni Toll Plaza, Hooghly, West Bengal - 712311',
    googleLocation: 'https://maps.google.com/?q=22.6841,88.2937',
    totalSize: 160000,
    availableSpace: 60000,
    ownerName: 'Subhasish Banerjee',
    ownerContact: '+91 98300 77889',
    brokerName: 'Amit Chatterjee',
    brokerContact: '+91 98311 22334',
    fireNoc: false,
    craneAvailable: true,
    craneCapacityTons: 20,
    suitableForCrane: true,
    noOfShutters: 18,
    noOfDocks: 12,
    noOfDockLevelers: 8,
    officeSetupAvailable: false,
    officeAreaSqFt: null,
    notes: 'Heavy engineering suitable with heavy-duty crane gantry installed. Rail siding nearby.',
    photos: [
      'https://images.unsplash.com/photo-1578575437130-527eed3abbec?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1553413077-190dd305871c?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1587293852726-70cdb56c2866?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1616401784845-180882ba9ba8?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1565610222536-ef125c59da2e?auto=format&fit=crop&w=1200&q=80',
    ],
  },
  {
    code: 'WH-CRW-5005',
    name: 'Pithampur Industrial Storage Base',
    zone: Zone.CRW,
    state: 'Madhya Pradesh',
    district: 'Indore',
    detailedAddress: 'Sector 3, Industrial Area Pithampur, Dhar-Indore Road, MP - 454775',
    googleLocation: 'https://maps.google.com/?q=22.6142,75.6881',
    totalSize: 80000,
    availableSpace: 30000,
    ownerName: 'Girish Patidar',
    ownerContact: '+91 97550 99887',
    brokerName: 'Praveen Jain',
    brokerContact: '+91 94250 11223',
    fireNoc: true,
    craneAvailable: false,
    craneCapacityTons: null,
    suitableForCrane: false,
    noOfShutters: 8,
    noOfDocks: 4,
    noOfDockLevelers: 2,
    officeSetupAvailable: true,
    officeAreaSqFt: 2000,
    notes: 'Ideal for automotive ancillary and pharmaceutical distribution with epoxy dust-free coating.',
    photos: [
      'https://images.unsplash.com/photo-1616401784845-180882ba9ba8?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1553413077-190dd305871c?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1587293852726-70cdb56c2866?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1578575437130-527eed3abbec?auto=format&fit=crop&w=1200&q=80',
      'https://images.unsplash.com/photo-1565610222536-ef125c59da2e?auto=format&fit=crop&w=1200&q=80',
    ],
  },
];

async function main() {
  console.log('🌱 Seeding Warehouse Bank Database...');

  for (const wh of sampleWarehouses) {
    const { photos, ...data } = wh;
    const warehouse = await prisma.warehouse.upsert({
      where: { code: wh.code },
      update: {},
      create: {
        ...data,
        photos: {
          create: photos.map((url, idx) => ({
            url,
            caption: `Photo ${idx + 1}`,
            isCover: idx === 0,
            orderIndex: idx,
          })),
        },
      },
    });
    console.log(`Created/Verified warehouse: ${warehouse.code} - ${warehouse.name}`);
  }

  console.log('✅ Seeding completed successfully!');
}

main()
  .catch((e) => {
    console.error('Seeding error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
