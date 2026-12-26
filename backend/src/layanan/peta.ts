import { config } from '../config.js';
import { Gagal } from '../kesalahan.js';

export type Tempat = { alamat: string; lat: number; lng: number };
/** [lat, lng] */
export type Titik = [number, number];
type Nominatim = { display_name?: string; lat: string; lon: string };
type Osrm = { code: string; routes?: { geometry: { coordinates: [number, number][] } }[] };

/**
 * Server peta umum membatasi satu permintaan per detik, jadi permintaan diantrekan dan hasilnya diingat.
 * Tiap server punya antrean sendiri.
 */
function layananPeta<T>(gangguan: string, olah: (isi: unknown) => T) {
  const ingatan = new Map<string, T>();
  let antrean: Promise<unknown> = Promise.resolve();
  return (url: string): Promise<T> => {
    const ada = ingatan.get(url);
    if (ada) return Promise.resolve(ada);
    const tugas = antrean.then(async () => {
      // Permintaan yang sama bisa sudah terjawab selama mengantre.
      const siap = ingatan.get(url);
      if (siap) return siap;
      const jawaban = await fetch(url, {
        headers: { 'User-Agent': config.NOMINATIM_AGENT, 'Accept-Language': 'id' },
        signal: AbortSignal.timeout(10_000),
      });
      if (!jawaban.ok) throw new Error(`${new URL(url).host} ${jawaban.status}`);
      const hasil = olah(await jawaban.json());
      if (ingatan.size > 500) ingatan.clear();
      ingatan.set(url, hasil);
      return hasil;
    });
    antrean = tugas.catch(() => {}).then(() => new Promise((r) => setTimeout(r, 1000)));
    return tugas.catch((e) => {
      console.error('[peta]', e instanceof Error ? e.message : e);
      throw new Gagal(503, gangguan);
    });
  };
}

const ambilTempat = layananPeta('Pencarian alamat sedang gangguan. Coba lagi sebentar lagi.', (isi) =>
  ((Array.isArray(isi) ? isi : [isi]) as Nominatim[])
    .filter((t) => t.display_name)
    .map((t): Tempat => ({ alamat: t.display_name!, lat: Number(t.lat), lng: Number(t.lon) })));

const ambilRute = layananPeta('Rute jalan belum tersedia', (isi) => {
  const rute = (isi as Osrm).routes?.[0];
  if (!rute) throw new Error(`OSRM ${(isi as Osrm).code}`);
  return rute.geometry.coordinates.map(([lng, lat]): Titik => [lat, lng]);
});

export const cariAlamat = (kata: string) =>
  ambilTempat(`${config.NOMINATIM_URL}/search?${new URLSearchParams({ q: kata, format: 'jsonv2', limit: '5', countrycodes: 'id' })}`);

export const alamatDari = async (lat: number, lng: number): Promise<Tempat> => {
  const [tempat] = await ambilTempat(
    `${config.NOMINATIM_URL}/reverse?${new URLSearchParams({ lat: lat.toFixed(5), lon: lng.toFixed(5), format: 'jsonv2' })}`);
  return { alamat: tempat?.alamat ?? `${lat.toFixed(5)}, ${lng.toFixed(5)}`, lat, lng };
};

/** Rute lewat jalan, termasuk titik [asal] dan [tujuan] yang mungkin tidak tepat di jalan. */
export const ruteJalan = async (asal: Titik, tujuan: Titik): Promise<Titik[]> => {
  const teks = ([lat, lng]: Titik) => `${lng.toFixed(5)},${lat.toFixed(5)}`;
  const jalan = await ambilRute(`${config.OSRM_URL}/route/v1/driving/${teks(asal)};${teks(tujuan)}?overview=full&geometries=geojson`);
  return [asal, ...jalan, tujuan];
};
