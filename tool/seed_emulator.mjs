// Fills the local Firebase emulators with demo data. Never touches a real
// project. Usage, with the emulators running: node tool/seed_emulator.mjs
const project = process.env.PROJECT ?? 'demo-padel';
const auth = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts';
const db = `http://127.0.0.1:8085/v1/projects/${project}/databases/(default)/documents`;
// "Bearer owner" is the emulators' built-in admin token.
const headers = { 'Content-Type': 'application/json', Authorization: 'Bearer owner' };

async function send(url, method, body) {
  const res = await fetch(url, { method, headers, body: JSON.stringify(body) });
  if (!res.ok) throw new Error(`${method} ${url}: ${await res.text()}`);
  return res.json();
}

const value = (v) =>
  v instanceof Date ? { timestampValue: v.toISOString() }
  : Number.isInteger(v) ? { integerValue: v }
  : typeof v === 'number' ? { doubleValue: v }
  : { stringValue: v };
const save = (path, data) =>
  send(`${db}/${path}`, 'PATCH', {
    fields: Object.fromEntries(Object.entries(data).map(([k, v]) => [k, value(v)])),
  });

const people = [
  { email: 'owner@example.com', password: 'owner-demo', name: 'Demo Owner', role: 'owner' },
  { email: 'player@example.com', password: 'player-demo', name: 'Demo Player', role: 'player' },
];
for (const { email, password, name, role } of people) {
  const { localId } = await send(`${auth}:signUp?key=demo`, 'POST', { email, password });
  await save(`users/${localId}`, { email, name, role, birthdate: new Date(2000, 4, 14) });
}

const categories = { rackets: 'Padel Rackets', balls: 'Balls', shoes: 'Shoes', bags: 'Bags', accessories: 'Accessories' };
for (const [id, name] of Object.entries(categories)) await save(`categories/${id}`, { name });

const equipment = [
  ['Control Racket', 'rackets', 150, 8, '6221000000011', 'Round head for easy control. Good for beginners.'],
  ['Power Racket', 'rackets', 220, 4, '6221000000028', 'Diamond head for harder smashes.'],
  ['Match Balls, Can of 3', 'balls', 40, 30, '6221000000035', 'Pressurised balls.'],
  ['Court Shoes, Size 42', 'shoes', 90, 5, '6221000000042', 'Herringbone sole for artificial turf.'],
  ['Racket Bag', 'bags', 60, 6, '6221000000059', 'Holds two rackets and shoes.'],
  ['Wristband Pair', 'accessories', 12.5, 0, '6221000000066', 'Absorbent cotton.'],
];
for (const [i, [name, categoryId, pricePerDay, availableQuantity, barcode, description]] of equipment.entries()) {
  await save(`equipment/demo${i}`, { name, categoryId, pricePerDay, availableQuantity, barcode, description, imageUrl: '' });
}
console.log('Seeded demo data.');
