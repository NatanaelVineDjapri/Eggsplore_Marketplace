/// Alamat backend (Laravel) yang dipakai semua service.
///
/// Default `10.0.2.2` = localhost laptop dilihat dari Android emulator.
/// Bisa diganti saat run tanpa mengubah kode, misalnya kalau jaringan emulator
/// merusak data (respons JSON terpotong) dan kamu mau lewat `adb reverse`:
///
///   adb reverse tcp:8000 tcp:8000
///   flutter run --dart-define=API_HOST=127.0.0.1
class ApiConfig {
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: '10.0.2.2',
  );
  static const String port = String.fromEnvironment(
    'API_PORT',
    defaultValue: '8000',
  );

  /// Root server, tanpa `/api` (untuk gambar & file storage).
  static const String serverUrl = 'http://$host:$port';

  /// Root endpoint API.
  static const String baseUrl = '$serverUrl/api';
}
