import { createHash, randomBytes, randomInt, scrypt, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';

const turunkan = promisify(scrypt) as (sandi: string, garam: Buffer, panjang: number) => Promise<Buffer>;

export async function hashSandi(sandi: string): Promise<string> {
  const garam = randomBytes(16);
  return `${garam.toString('hex')}:${(await turunkan(sandi, garam, 64)).toString('hex')}`;
}

export async function cocokSandi(sandi: string, tersimpan: string): Promise<boolean> {
  const [garam = '', hash = ''] = tersimpan.split(':');
  const hitung = await turunkan(sandi, Buffer.from(garam, 'hex'), 64);
  const asli = Buffer.from(hash, 'hex');
  return asli.length === hitung.length && timingSafeEqual(asli, hitung);
}

/** Dipakai saat nomor tidak terdaftar supaya lama jawabannya sama. */
export const sandiTiruan = await hashSandi(randomBytes(16).toString('hex'));

export const hash = (teks: string) => createHash('sha256').update(teks).digest('hex');
export const tokenAcak = () => randomBytes(32).toString('base64url');
export const kodeOtp = () => randomInt(0, 100_000).toString().padStart(5, '0');
