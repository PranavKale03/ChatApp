// Lets phones on the same Wi-Fi reach the local Firebase emulators.
// Run with: node tool/share_emulators.mjs <this computer's Wi-Fi address>
// Anyone on that network can then read and change the demo data. Ctrl+C stops it.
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
