// Lets phones on the same Wi-Fi reach the local Firebase emulators.
// Run with: node tool/share_emulators.mjs <this computer's Wi-Fi address>
// Anyone on that network can then read and change the demo data. Ctrl+C stops it.
import http from 'node:http';
import net from 'node:net';

const address = process.argv[2];
if (!net.isIPv4(address ?? '')) {
  console.error('Give the Wi-Fi address, for example 192.168.1.20');
  process.exit(1);
}

for (const port of [9099, 8080, 9199]) {
  net
    .createServer((phone) => {
      const emulator = net.connect(port, '127.0.0.1');
      phone.pipe(emulator).pipe(phone);
      phone.on('error', () => emulator.destroy());
      emulator.on('error', () => phone.destroy());
    })
    .listen(port, address, () => console.log(`Sharing ${address}:${port}`));
}

// Local Firebase sends no email, so this page lists the links it would send.
const escape = (text) => text.replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);

const documents =
  'http://127.0.0.1:8080/v1/projects/wechat-24b14/databases/(default)/documents';
const asAdmin = { Authorization: 'Bearer owner' };

/** Writes to the demo account as Aai, to try out notifications. */
async function sendTestMessage() {
  const find = {
    from: [{ collectionId: 'users' }],
    where: {
      fieldFilter: {
        field: { fieldPath: 'email' },
        op: 'EQUAL',
        value: { stringValue: 'demo@example.com' },
      },
    },
  };
  const [{ document }] = await fetch(`${documents}:runQuery`, {
    method: 'POST',
    headers: asAdmin,
    body: JSON.stringify({ structuredQuery: find }),
  }).then((r) => r.json());
  const toId = document.name.split('/').pop();
  const fromId = 'demoAai';
  const sent = `${Date.now()}`;
  const message = { fromId, toId, msg: 'Dinner at 8? Baba is cooking.', type: 'text', sent, read: '' };
  const fields = Object.fromEntries(
    Object.entries(message).map(([key, value]) => [key, { stringValue: value }]),
  );
  await fetch(`${documents}/chats/${[toId, fromId].sort().join('_')}/messages/${sent}`, {
    method: 'PATCH',
    headers: asAdmin,
    body: JSON.stringify({ fields }),
  });
}

http
  .createServer(async (request, reply) => {
    if (request.method === 'POST') {
      // Time to open the app, and to leave it again.
      setTimeout(() => sendTestMessage().catch(console.error), 10000);
      reply.writeHead(303, { Location: '/' }).end();
      return;
    }
    const inbox = 'http://127.0.0.1:9099/emulator/v1/projects/wechat-24b14/oobCodes';
    const { oobCodes = [] } = await fetch(inbox)
      .then((r) => r.json())
      .catch(() => ({}));
    const rows = oobCodes.reverse().map(({ email, oobLink, requestType }) => {
      const link = new URL(oobLink);
      link.hostname = address;
      const label = requestType === 'VERIFY_EMAIL' ? 'Confirm email' : 'Reset password';
      return `<p>${escape(email)}<br><a href="${escape(link.href)}">${label}</a></p>`;
    });
    reply.setHeader('Content-Type', 'text/html; charset=utf-8');
    reply.end(`<!doctype html><meta name="viewport" content="width=device-width">
<title>Demo inbox</title><style>body{font:18px/1.6 system-ui;margin:24px}button{font:inherit;padding:12px 20px}</style>
<h1>Demo inbox</h1><form method="post"><button>Send me a message in 10 seconds</button></form>
<p>Then open Kinline Demo and wait, to see it inside the app. Or open it and go straight back to the home screen, to see a phone notification.</p>${rows.join('') || '<p>No emails yet. Reload after signing up.</p>'}`);
  })
  .listen(9090, address, () => console.log(`Demo inbox: http://${address}:9090`));
