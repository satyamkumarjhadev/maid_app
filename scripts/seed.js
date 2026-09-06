const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const serviceAccount = require('./serviceAccountKey.json');

// Initialize Firebase Admin with the new modular style
initializeApp({
  credential: cert(serviceAccount)
});

const db = getFirestore();

async function seed() {
  console.log('Starting Seeding with Modular SDK...');

  // 1. Categories (Section 4.3)
  const categories = [
    { label: 'Full-Time Maid', sortOrder: 1 },
    { label: 'Part-Time Maid', sortOrder: 2 },
    { label: 'Daily Maid', sortOrder: 3 },
    { label: 'Hourly Maid', sortOrder: 4 },
    { label: 'Live-In Maid', sortOrder: 5 },
    { label: 'Cleaning', sortOrder: 6 },
    { label: 'Cooking', sortOrder: 7 },
    { label: 'Washing Clothes', sortOrder: 8 },
    { label: 'Utensil Cleaning', sortOrder: 9 },
    { label: 'Baby Care', sortOrder: 10 },
    { label: 'Elderly Care', sortOrder: 11 },
    { label: 'Patient Care', sortOrder: 12 },
    { label: 'Housekeeping', sortOrder: 13 }
  ];

  for (const cat of categories) {
    const id = cat.label.toLowerCase().replace(/ /g, '_');
    await db.collection('categories').doc(id).set({
      ...cat,
      isActive: true,
    });
    console.log(`Category added: ${cat.label}`);
  }

  // 2. Dummy Maids
  const dummyMaids = [
    {
      uid: 'script_maid_1',
      name: 'Rekha Devi',
      phone: '9000000001',
      skills: ['Cooking', 'Cleaning'],
      serviceArea: 'Noida Sector 62',
      rating: 4.7,
      verified: true,
      pricePerDay: 450,
      experienceYears: 4
    }
  ];

  for (const maid of dummyMaids) {
    await db.collection('users').doc(maid.uid).set({
      uid: maid.uid,
      name: maid.name,
      phone: maid.phone,
      role: 'maid',
      createdAt: FieldValue.serverTimestamp()
    });
    await db.collection('maids').doc(maid.uid).set({
      ...maid,
      createdAt: FieldValue.serverTimestamp()
    });
    console.log(`Maid added: ${maid.name}`);
  }

  // 3. Dummy Coupons
  const coupons = [
    {
      code: 'WELCOME10',
      discountType: 'percentage',
      discountValue: 10.0,
      minBookingAmount: 100.0,
      maxDiscount: 100.0,
      startDate: FieldValue.serverTimestamp(),
      expiryDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000), // 30 days from now
      usageLimit: 1000,
      currentUsageCount: 0,
      isActive: true,
    },
    {
      code: 'FLAT50',
      discountType: 'fixed',
      discountValue: 50.0,
      minBookingAmount: 300.0,
      maxDiscount: 50.0,
      startDate: FieldValue.serverTimestamp(),
      expiryDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
      usageLimit: 500,
      currentUsageCount: 0,
      isActive: true,
    }
  ];

  for (const coupon of coupons) {
    await db.collection('coupons').add(coupon);
    console.log(`Coupon added: ${coupon.code}`);
  }

  console.log('Seeding Completed Successfully!');
  process.exit();
}

seed().catch(err => {
  console.error('Seeding Failed:', err);
  process.exit(1);
});
