import { randomUUID } from 'node:crypto';
import { access, mkdir, readFile, writeFile } from 'node:fs/promises';
import { join, resolve } from 'node:path';
import { config } from '../config.js';
import { Gagal } from '../kesalahan.js';

export const jenisFoto = ['pangan', 'bukti'] as const;
export type JenisFoto = (typeof jenisFoto)[number];
export type TipeFoto = 'image/jpeg' | 'image/png' | 'image/webp';

const akar = resolve(config.FOLDER_UNGGAHAN);
export const folderFoto = (jenis: JenisFoto) => join(akar, jenis);
export const polaNama = /^[0-9a-f-]{36}\.(jpg|png|webp)$/;

export async function siapkanFolder() {
  for (const jenis of jenisFoto) await mkdir(folderFoto(jenis), { recursive: true });
}

/** Tipe dibaca dari isi berkas, bukan dari nama atau header kiriman. */
function kenali(isi: Buffer): { tipe: TipeFoto; ekstensi: string } | undefined {
  if (isi.subarray(0, 3).equals(Buffer.from([0xff, 0xd8, 0xff]))) return { tipe: 'image/jpeg', ekstensi: 'jpg' };
  if (isi.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return { tipe: 'image/png', ekstensi: 'png' };
  if (isi.subarray(0, 4).toString('latin1') === 'RIFF' && isi.subarray(8, 12).toString('latin1') === 'WEBP') return { tipe: 'image/webp', ekstensi: 'webp' };
  return undefined;
}

export async function simpanFoto(jenis: JenisFoto, isi: Buffer): Promise<string> {
  const dikenali = kenali(isi);
  if (!dikenali) throw new Gagal(422, 'Berkas harus berupa foto JPG, PNG, atau WebP');
  const nama = `${randomUUID()}.${dikenali.ekstensi}`;
  await writeFile(join(folderFoto(jenis), nama), isi);
  return nama;
}

export async function pastikanFotoAda(jenis: JenisFoto, nama: string) {
  const ada = polaNama.test(nama) && (await access(join(folderFoto(jenis), nama)).then(() => true, () => false));
  if (!ada) throw new Gagal(422, 'Foto belum diunggah');
}

export async function bacaFoto(jenis: JenisFoto, nama: string): Promise<{ isi: Buffer; tipe: TipeFoto }> {
  const isi = await readFile(join(folderFoto(jenis), nama));
  return { isi, tipe: kenali(isi)!.tipe };
}
