/// Jumlah petugas tersedia pada tanggal tertentu.
/// Sementara memakai aturan contoh; nanti diganti data jadwal dari admin.
int petugasTersedia(DateTime d) {
  if (d.weekday == DateTime.sunday) return 0;
  return d.day % 5 == 0 ? 2 : 1;
}
