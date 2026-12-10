/// Semua teks UI terpusat agar mudah diganti atau diterjemahkan.
class AppStrings {
  AppStrings._();

  static const String appName = 'Exercise App';
  static const String bootstrapTitle = 'Sesi 1: Bootstrap Test';
  static const String homeTitle = 'Latihan Saya';
  static const String createTitle = 'Buat Latihan';
  static const String historyTitle = 'Riwayat';
  static const String profileTitle = 'Profil';

  static const String runTest = 'Jalankan Test Database';
  static const String clearData = 'Hapus Semua Data';
  static const String reloadData = 'Muat Ulang Daftar';

  static const String stateIdle =
      'Belum ada test dijalankan. Tekan tombol di atas untuk memulai.';
  static const String stateLoading = 'Menjalankan test, mohon tunggu.';
  static const String stateEmpty = 'Database kosong. Tekan Jalankan Test.';
  static const String noExercises =
      'Belum ada latihan. Yuk buat latihan pertamamu!';
  static const String errorGeneric = 'Terjadi kesalahan. Coba lagi.';
}
