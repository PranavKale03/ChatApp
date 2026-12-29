// Needs the Firestore emulator: see "Check your changes" in the README.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { deleteApp, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { pushMessage } from './push.js';

process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';

test('reaches every phone, within the limit, and forgets dead ones', async () => {
  // Its own project, so demo data stays as it is.
  const app = initializeApp({ projectId: 'push-test' });
  const db = getFirestore(app);
  const sent = [];
  const messaging = {
    sendEachForMulticast: async (push) => {
      sent.push(push);
      return {
        responses: push.tokens.map((token) =>
          token === 'dead'
            ? { error: { code: 'messaging/registration-token-not-registered' } }
            : token === 'busy'
              ? { error: { code: 'messaging/internal-error' } }
              : {},
        ),
      };
    },
  };
  const message = { fromId: 'a', toId: 'b', msg: '👩‍🚀'.repeat(2000), type: 'text', sent: '1' };

  await db.recursiveDelete(db.doc('users/b'));
  await pushMessage(db, messaging, message);
  assert.equal(sent.length, 0);

  await db.doc('users/a').set({ name: 'Asha', image: 'avatar:3:1' });
  for (const token of ['live', 'dead', 'busy']) {
    await db.doc(`users/b/devices/${token}`).set({ updated: '1' });
  }
  await pushMessage(db, messaging, message);
  assert.deepEqual(sent[0].tokens.toSorted(), ['busy', 'dead', 'live']);
  assert.equal(sent[0].data.name, 'Asha');
  assert.equal(sent[0].data.image, 'avatar:3:1');
  assert.ok(Buffer.byteLength(JSON.stringify(sent[0].data)) < 4096);
  const left = await db.collection('users/b/devices').get();
  assert.deepEqual(left.docs.map((d) => d.id), ['busy', 'live']);

  await pushMessage(db, messaging, { ...message, msg: 'https://photo', type: 'image' });
  assert.equal(sent[1].data.text, '');
  assert.ok(Object.values(sent[1].data).every((value) => typeof value === 'string'));
  await deleteApp(app);
});
