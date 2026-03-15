abstract class SettingsRepository {
  Future<String> getTheme();
  Future<void> setTheme(String theme);

  Future<String> getDefaultCurrency();
  Future<void> setDefaultCurrency(String currency);

  Future<bool> getBiometricsEnabled();
  Future<void> setBiometricsEnabled(bool enabled);
}
