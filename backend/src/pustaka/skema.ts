import { z } from 'zod';
import { Gagal } from '../kesalahan.js';

/** "0812…", "+62 812…", dan "812…" disimpan sebagai "62812…". */
export const noHp = z
  .string()
  .transform((v) => v.replace(/\D/g, '').replace(/^(62|0)/, ''))
  .refine((v) => /^8\d{7,11}$/.test(v), 'Nomor handphone tidak valid')
  .transform((v) => `62${v}`);

export const kataSandi = z.string().min(8, 'Kata sandi minimal 8 karakter').max(100, 'Kata sandi terlalu panjang');

export const teks = (apa: string, maks: number) =>
  z.string({ error: `${apa} wajib diisi` }).trim().min(1, `${apa} wajib diisi`).max(maks, `${apa} terlalu panjang`);

export const alamat = z.object({
  alamat: teks('Alamat', 300),
  detail: z.string().trim().max(300, 'Detail lokasi terlalu panjang').default(''),
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
}, { error: 'Alamat wajib dipilih' });

export const idParam = z.object({ id: z.coerce.number().int().positive().max(Number.MAX_SAFE_INTEGER) });

/** Memvalidasi [data]; pesan kesalahan pertama dikirim ke pengguna. */
export function baca<T extends z.ZodType>(skema: T, data: unknown): z.output<T> {
  const hasil = skema.safeParse(data);
  if (!hasil.success) throw new Gagal(422, hasil.error.issues[0]?.message ?? 'Data tidak valid');
  return hasil.data;
}
