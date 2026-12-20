// Runs against the Firestore emulator started by `npm run emulator:test`.
import { after, before, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

let env;

const verified = { email: 'ann@example.com', email_verified: true };
const unverified = { email: 'ann@example.com', email_verified: false };

const db = (uid, token) => env.authenticatedContext(uid, token).firestore();

const profile = (overrides = {}) => ({
  displayName: 'Ann',
  email: 'ann@example.com',
  photoUrl: null,
  budget: 180000,
  legacyMigrated: false,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...overrides,
});

const receipt = (overrides = {}) => ({
  title: 'Keells',
  price: 2450.5,
  category: 'Groceries / Supermarket',
  dateTime: Timestamp.fromDate(new Date('2026-12-18T09:30:00Z')),
  isIncome: false,
  description: null,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...overrides,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-smart-receipt',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});

beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

describe('users/{uid}', () => {
  test('owner can create the profile right after sign-up (unverified)', async () => {
    await assertSucceeds(setDoc(doc(db('ann', unverified), 'users/ann'), profile()));
  });

  test('unverified owner cannot read, update or delete it', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'users/ann'), profile()));
    const firestore = db('ann', unverified);
    await assertFails(getDoc(doc(firestore, 'users/ann')));
    await assertFails(updateDoc(doc(firestore, 'users/ann'), {
      displayName: 'X', updatedAt: serverTimestamp(),
    }));
    await assertFails(deleteDoc(doc(firestore, 'users/ann')));
  });

  test('verified owner can read, update and delete', async () => {
    const firestore = db('ann', verified);
    await assertSucceeds(setDoc(doc(firestore, 'users/ann'), profile()));
    await assertSucceeds(getDoc(doc(firestore, 'users/ann')));
    await assertSucceeds(updateDoc(doc(firestore, 'users/ann'), {
      displayName: 'Ann L', updatedAt: serverTimestamp(),
    }));
    await assertSucceeds(deleteDoc(doc(firestore, 'users/ann')));
  });

  test('other users and signed-out clients are denied', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'users/ann'), profile()));
    await assertFails(getDoc(doc(db('bob', verified), 'users/ann')));
    await assertFails(setDoc(doc(db('bob', verified), 'users/ann'), profile()));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'users/ann')));
  });

  test('field validation', async () => {
    const firestore = db('ann', verified);
    await assertFails(setDoc(doc(firestore, 'users/ann'), profile({ displayName: 'x'.repeat(51) })));
    await assertFails(setDoc(doc(firestore, 'users/ann'), profile({ budget: -1 })));
    await assertFails(setDoc(doc(firestore, 'users/ann'), profile({ budget: '100' })));
    await assertFails(setDoc(doc(firestore, 'users/ann'), profile({ legacyMigrated: true })));
    await assertFails(setDoc(doc(firestore, 'users/ann'), profile({ isAdmin: true })));
    await assertFails(setDoc(doc(firestore, 'users/ann'), profile({
      createdAt: Timestamp.fromDate(new Date('2020-01-01')),
    })));
  });

  test('createdAt cannot change on update', async () => {
    const firestore = db('ann', verified);
    await setDoc(doc(firestore, 'users/ann'), profile());
    await assertFails(updateDoc(doc(firestore, 'users/ann'), {
      createdAt: Timestamp.fromDate(new Date('2020-01-01')),
      updatedAt: serverTimestamp(),
    }));
  });
});

describe('users/{uid}/receipts/{id}', () => {
  const path = 'users/ann/receipts/r1';

  test('verified owner: create, read, update, delete', async () => {
    const firestore = db('ann', verified);
    await assertSucceeds(setDoc(doc(firestore, path), receipt()));
    await assertSucceeds(getDoc(doc(firestore, path)));
    await assertSucceeds(setDoc(doc(firestore, path), {
      title: 'Edited', updatedAt: serverTimestamp(),
    }, { merge: true }));
    await assertSucceeds(deleteDoc(doc(firestore, path)));
  });

  test('unverified owner is denied everything', async () => {
    const firestore = db('ann', unverified);
    await assertFails(setDoc(doc(firestore, path), receipt()));
    await assertFails(getDoc(doc(firestore, path)));
  });

  test('other users are denied', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), path), receipt()));
    const firestore = db('bob', verified);
    await assertFails(getDoc(doc(firestore, path)));
    await assertFails(deleteDoc(doc(firestore, path)));
    await assertFails(setDoc(doc(firestore, 'users/ann/receipts/r2'), receipt()));
  });

  test('migration: a fixed createdAt is accepted and a retry rewrites it', async () => {
    const firestore = db('ann', verified);
    const legacy = receipt({ createdAt: Timestamp.fromDate(new Date('2025-06-02')) });
    await assertSucceeds(setDoc(doc(firestore, 'users/ann/receipts/legacy-dev1-1'), legacy));
    await assertSucceeds(setDoc(doc(firestore, 'users/ann/receipts/legacy-dev1-1'), legacy));
  });

  test('field validation', async () => {
    const firestore = db('ann', verified);
    const bad = [
      { price: -1 },
      { price: '10' },
      { title: 'x'.repeat(201) },
      { title: 5 },
      { category: '' },
      { category: 'x'.repeat(101) },
      { dateTime: '2026-12-18' },
      { isIncome: 'no' },
      { description: 'x'.repeat(1001) },
      { iconCodePoint: 57344 },
      { updatedAt: Timestamp.fromDate(new Date('2020-01-01')) },
    ];
    for (const overrides of bad) {
      await assertFails(setDoc(doc(firestore, path), receipt(overrides)));
    }
    const { price, ...missingPrice } = receipt();
    await assertFails(setDoc(doc(firestore, path), missingPrice));
  });

  test('createdAt cannot change on update', async () => {
    const firestore = db('ann', verified);
    await setDoc(doc(firestore, path), receipt());
    await assertFails(setDoc(doc(firestore, path), receipt({
      createdAt: Timestamp.fromDate(new Date('2020-01-01')),
    })));
  });
});

test('everything outside users/ is closed', async () => {
  await assertFails(setDoc(doc(db('ann', verified), 'other/x'), { a: 1 }));
});
