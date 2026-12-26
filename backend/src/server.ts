import { buatApp } from './app.js';
import { config } from './config.js';
import { kolam } from './db.js';
import { tarikKedaluwarsa } from './fitur/pangan.js';
import { jalankanMigrasi } from './migrasi.js';

await jalankanMigrasi();
const app = await buatApp();
await app.listen({ port: config.PORT, host: config.HOST });
console.log(`SEMPAT API siap di http://localhost:${config.PORT}`);

const berkala = setInterval(() => tarikKedaluwarsa().catch(console.error), 10 * 60_000);

for (const sinyal of ['SIGINT', 'SIGTERM'] as const) {
  process.once(sinyal, async () => {
    clearInterval(berkala);
    await app.close();
    await kolam.end();
    process.exit(0);
  });
}
