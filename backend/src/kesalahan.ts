/** Kesalahan yang pesannya aman ditampilkan ke pengguna. */
export class Gagal extends Error {
  constructor(
    readonly status: number,
    message: string,
  ) {
    super(message);
  }
}

export const tidakAda = (apa: string) => new Gagal(404, `${apa} tidak ditemukan`);
