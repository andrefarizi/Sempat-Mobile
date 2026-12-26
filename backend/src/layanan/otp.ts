import { produksi } from '../config.js';

/**
 * Mengirim kode OTP. Untuk produksi, ganti isinya dengan penyedia SMS/WhatsApp
 * dan tambahkan pilihannya di OTP_PENGIRIM (src/config.ts).
 */
export async function kirimOtp(noHp: string, kode: string): Promise<void> {
  if (!produksi) console.log(`[OTP] ${noHp}: ${kode}`);
}

/** Kode ikut dikirim ke aplikasi hanya selama pengembangan. */
export const kodeUntukAplikasi = (kode: string) => (produksi ? undefined : kode);
