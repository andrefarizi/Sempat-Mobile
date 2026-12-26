import type { FastifyRequest } from 'fastify';
import { kolam, satu, type Db } from './db.js';
import { Gagal } from './kesalahan.js';
import { hash, tokenAcak } from './pustaka/sandi.js';

export type Peran = 'penjual' | 'pembeli';
export type Pengguna = {
  id: number;
  peran: Peran;
  nama: string;
  no_hp: string;
  nama_usaha: string | null;
  kategori_usaha: string | null;
};

declare module 'fastify' {
  interface FastifyRequest {
    pengguna: Pengguna;
  }
}

const HARI_BERLAKU = 90;

export async function buatSesi(db: Db, penggunaId: number): Promise<string> {
  const token = tokenAcak();
  await db.query(`INSERT INTO sesi (token_hash, pengguna_id, berlaku_sampai) VALUES ($1, $2, now() + make_interval(days => $3))`, [
    hash(token), penggunaId, HARI_BERLAKU,
  ]);
  return token;
}

export const tokenDari = (req: FastifyRequest) => /^Bearer (.+)$/.exec(req.headers.authorization ?? '')?.[1];

/** preHandler: wajib masuk, dan bila [peran] diisi hanya untuk peran itu. */
export const wajibMasuk = (peran?: Peran) => async (req: FastifyRequest) => {
  const token = tokenDari(req);
  const pengguna = token
    ? await satu<Pengguna>(
        kolam,
        `SELECT p.id, p.peran, p.nama, p.no_hp, p.nama_usaha, p.kategori_usaha
         FROM sesi s JOIN pengguna p ON p.id = s.pengguna_id
         WHERE s.token_hash = $1 AND s.berlaku_sampai > now()`,
        [hash(token)],
      )
    : undefined;
  if (!pengguna) throw new Gagal(401, 'Sesi berakhir. Silakan masuk lagi.');
  if (peran && pengguna.peran !== peran) throw new Gagal(403, `Fitur ini hanya untuk ${peran}`);
  req.pengguna = pengguna;
};
