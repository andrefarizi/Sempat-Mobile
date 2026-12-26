export const kategoriPangan = ['pokok', 'sayur_buah', 'siap_saji', 'roti_kue', 'lainnya'] as const;
export type Kategori = (typeof kategoriPangan)[number];

export const labelKategori: Record<Kategori, string> = {
  pokok: 'Kebutuhan Pokok',
  sayur_buah: 'Sayur & Buah',
  siap_saji: 'Makanan Siap Saji',
  roti_kue: 'Roti & Kue',
  lainnya: 'Lainnya',
};

const kataKunci: [Kategori, RegExp][] = [
  ['pokok', /\b(beras|sembako|pokok|telur|minyak|gula|tepung|ikan|daging)\b/i],
  ['sayur_buah', /\b(sayur\w*|buah\w*)\b/i],
  ['siap_saji', /\b(siap saji|nasi|lauk|makan siang|makan malam|sarapan)\b/i],
  ['roti_kue', /\b(roti|kue)\b/i],
];

/** Kategori yang disebut pemohon bantuan di alasannya. */
export const kebutuhanDari = (alasan: string) => kataKunci.filter(([, pola]) => pola.test(alasan)).map(([k]) => k);
