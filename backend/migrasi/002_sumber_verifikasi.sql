-- Penyedia AI bisa berganti, jadi yang dicatat cukup "ai", bukan nama penyedianya.
ALTER TABLE pangan DROP CONSTRAINT pangan_sumber_verifikasi_check;
UPDATE pangan SET sumber_verifikasi = 'ai' WHERE sumber_verifikasi = 'claude';
ALTER TABLE pangan ADD CONSTRAINT pangan_sumber_verifikasi_check CHECK (sumber_verifikasi IN ('aturan', 'ai'));
