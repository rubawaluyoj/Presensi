/// Static metadata recovered from the supplied release APK.
///
/// This is intentionally only a configuration/contract placeholder. The APK
/// does not expose complete endpoint paths, request bodies, response schemas,
/// or authentication rules in editable source form. Do not send production
/// requests until those details have been confirmed from an authorized API
/// specification or the original application source.
class UadApiContract {
  static const String baseUrl = 'https://api.uad.ac.id:8443/index.php/g/Tendik/';
  static const String portalUrl = 'https://portal.uad.ac.id';
  static const bool integrationConfigured = false;

  static const List<String> recoveredOperationNames = [
    'login',
    'fetchProfile',
    'fetchPresensi',
    'initPresensi',
    'fetchShift',
    'fetchGaji',
    'fetchIzin',
    'fetchNilai',
    'listBerita',
    'fetchLokasi',
    'loadMonitoring',
  ];
}
