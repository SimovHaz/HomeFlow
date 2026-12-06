// Security rules tests. Run: cd rules_test && npm install && npm test
// (needs Java for the Firestore emulator).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  arrayUnion,
  deleteDoc,
  doc,
  getDoc,
  increment,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';

let env;
const hid = 'h1';
const inHours = (h) => Timestamp.fromMillis(Date.now() + h * 3600e3);

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-homeflow',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `households/${hid}`), {
      name: 'Home', currency: 'EUR', memberUids: ['alice'],
    });
    await setDoc(doc(db, `households/${hid}/accounts/joint`), { balanceMinor: 0 });
    await setDoc(doc(db, 'invites/ABC234'), {
      householdId: hid, householdName: 'Home', createdByUid: 'alice', expiresAt: inHours(48),
    });
    await setDoc(doc(db, 'invites/OLD234'), {
      householdId: hid, householdName: 'Home', createdByUid: 'alice', expiresAt: inHours(-1),
    });
  });
});

const db = (uid) => env.authenticatedContext(uid).firestore();

test('outsiders cannot read a household', async () => {
  await assertFails(getDoc(doc(db('mallory'), `households/${hid}`)));
  await assertSucceeds(getDoc(doc(db('alice'), `households/${hid}`)));
});

test('creating a household requires being its only member', async () => {
  await assertSucceeds(setDoc(doc(db('bob'), 'households/h2'), { name: 'B', memberUids: ['bob'] }));
  await assertFails(setDoc(doc(db('bob'), 'households/h3'), { name: 'B', memberUids: ['bob', 'alice'] }));
});

test('joining with a valid invite works atomically', async () => {
  const d = db('bob');
  const b = writeBatch(d);
  b.update(doc(d, `households/${hid}`), { memberUids: arrayUnion('bob'), joinCode: 'ABC234' });
  b.delete(doc(d, 'invites/ABC234'));
  b.set(doc(d, `households/${hid}/members/bob`), { lastProfileId: 'p2' });
  b.set(doc(d, `households/${hid}/profiles/p2`), { name: 'Bob', ownerUid: 'bob' });
  await assertSucceeds(b.commit());
});

test('joining fails with an expired or unknown invite', async () => {
  for (const code of ['OLD234', 'NOPE23']) {
    await assertFails(updateDoc(doc(db('bob'), `households/${hid}`), {
      memberUids: arrayUnion('bob'), joinCode: code,
    }));
  }
});

test('a joiner cannot add someone else or rename the household', async () => {
  await assertFails(updateDoc(doc(db('bob'), `households/${hid}`), {
    memberUids: arrayUnion('mallory'), joinCode: 'ABC234',
  }));
  await assertFails(updateDoc(doc(db('bob'), `households/${hid}`), {
    memberUids: arrayUnion('bob'), joinCode: 'ABC234', name: 'Mine',
  }));
});

test('invites cannot be listed or created for another household', async () => {
  await assertSucceeds(getDoc(doc(db('bob'), 'invites/ABC234')));
  await assertFails(setDoc(doc(db('bob'), 'invites/ZZZ234'), {
    householdId: hid, createdByUid: 'bob', expiresAt: inHours(1),
  }));
});

test('recurring occurrences need the deterministic id and cannot be written twice', async () => {
  const d = db('alice');
  const txn = {
    type: 'expense', amountMinor: 2999, accountId: 'joint', profileId: 'p1',
    createdByUid: 'alice', source: 'recurring', recurringPaymentId: 'internet',
  };
  await assertFails(setDoc(doc(d, `households/${hid}/transactions/random`), txn));

  const record = () => {
    const b = writeBatch(d);
    b.set(doc(d, `households/${hid}/transactions/rec_internet_20260310`), txn);
    b.update(doc(d, `households/${hid}/accounts/joint`), { balanceMinor: increment(-2999) });
    return b.commit();
  };
  await assertSucceeds(record());
  // Second generator: the overwrite is an update, which is denied, so the
  // whole batch (including the balance change) is rejected.
  await assertFails(record());
  // A real edit (stamped with the server time) is allowed...
  const ref = doc(d, `households/${hid}/transactions/rec_internet_20260310`);
  await assertSucceeds(setDoc(ref, { ...txn, amountMinor: 3199, editedAt: serverTimestamp() }));
  // ...but not one that changes where the entry came from.
  await assertFails(setDoc(ref, { ...txn, source: 'manual', editedAt: serverTimestamp() }));
  // And a generator re-writing it after the edit is still denied.
  await assertFails(record());
  await assertSucceeds(deleteDoc(ref));
});

test('manual entries can be edited but not turned into scheduled ones', async () => {
  const d = db('alice');
  const ref = doc(d, `households/${hid}/transactions/m1`);
  const txn = {
    type: 'expense', amountMinor: 500, accountId: 'joint', profileId: 'p1',
    createdByUid: 'alice', source: 'manual', recurringPaymentId: null,
  };
  await assertSucceeds(setDoc(ref, txn));
  await assertSucceeds(updateDoc(ref, { type: 'income', categoryId: 'other_income' }));
  await assertFails(updateDoc(ref, { source: 'recurring', recurringPaymentId: 'internet' }));
});

test('recurring amount history is append-only', async () => {
  const d = db('alice');
  const v = doc(d, `households/${hid}/recurringPayments/internet/versions/v1`);
  await assertSucceeds(setDoc(v, { amountMinor: 2999 }));
  await assertFails(updateDoc(v, { amountMinor: 1 }));
  await assertFails(deleteDoc(v));
});

test('onboarding batch creates household, member, profile and categories', async () => {
  const d = db('carol');
  const b = writeBatch(d);
  b.set(doc(d, 'households/h9'), { name: 'C', currency: 'EUR', memberUids: ['carol'] });
  b.set(doc(d, 'households/h9/members/carol'), { lastProfileId: 'p1' });
  b.set(doc(d, 'households/h9/profiles/p1'), { name: 'Carol', ownerUid: 'carol' });
  b.set(doc(d, 'households/h9/categories/groceries'), { name: 'Groceries' });
  await assertSucceeds(b.commit());
});
