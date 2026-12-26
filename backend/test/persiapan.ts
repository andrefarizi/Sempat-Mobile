// Tes selalu memakai database terpisah berakhiran _test.
process.env.NODE_ENV = 'test';
process.env.DATABASE_URL = process.env.DATABASE_URL_TEST ?? 'postgres://postgres@localhost:5432/sempat_test';
process.env.VERIFIKASI = 'aturan';
process.env.OTP_PENGIRIM = 'log';
process.env.BANTUAN_OTOMATIS = 'true';
process.env.BANTUAN_JEDA_JAM = '24';
process.env.FOLDER_UNGGAHAN = 'node_modules/.uji-unggahan';
if (!new URL(process.env.DATABASE_URL).pathname.endsWith('_test')) throw new Error('Database tes harus berakhiran _test');
console.log = () => {};
