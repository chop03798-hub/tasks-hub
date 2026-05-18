import { supabase } from './supabase';

export async function seedInitialData() {
  const { data: existing } = await supabase.from('ops_companies').select('id').limit(1);
  if (existing && existing.length > 0) {
    console.log('Companies already seeded');
    return;
  }

  console.log('Seeding initial companies...');
  const companies = [
    { name: 'Grand Community', type: 'Client', country: 'Saudi Arabia', city: 'Riyadh' },
    { name: 'TryGC', type: 'Brand', country: 'UAE', city: 'Dubai' },
    { name: 'Loreal', type: 'Client', country: 'France', city: 'Paris' },
    { name: 'Nike', type: 'Brand', country: 'USA', city: 'Beaverton' },
  ];

  const { error } = await supabase.from('ops_companies').insert(companies);
  if (error) {
    console.error('Seeding failed:', error);
  } else {
    console.log('Seeding complete.');
  }
}