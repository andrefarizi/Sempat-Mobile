import { z } from 'zod';

const skema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().default(4000),
  HOST: z.string().default('0.0.0.0'),
  DATABASE_URL: z.string().min(1),
  FOLDER_UNGGAHAN: z.string().default('unggahan'),
  OTP_PENGIRIM: z.enum(['log']).default('log'),
  VERIFIKASI: z.enum(['aturan', 'gemini']).default('aturan'),
  GEMINI_API_KEY: z.string().default(''),
  BANTUAN_OTOMATIS: z.stringbool().default(false),
  BANTUAN_JEDA_JAM: z.coerce.number().min(0).default(24),
  NOMINATIM_URL: z.url().default('https://nominatim.openstreetmap.org'),
  OSRM_URL: z.url().default('https://router.project-osrm.org'),
  NOMINATIM_AGENT: z.string().default('food-app-dev/1.0'),
});

export const config = skema.parse(process.env);
export const produksi = config.NODE_ENV === 'production';

if (config.VERIFIKASI === 'gemini' && !config.GEMINI_API_KEY) throw new Error('VERIFIKASI=gemini butuh GEMINI_API_KEY di .env.');

// Pengirim "log" membocorkan kode OTP ke aplikasi, jadi tidak boleh dipakai di produksi.
if (produksi && config.OTP_PENGIRIM === 'log') {
  throw new Error('OTP_PENGIRIM=log tidak boleh dipakai di produksi. Sambungkan penyedia SMS/WhatsApp dulu.');
}
