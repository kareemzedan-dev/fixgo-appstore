abstract class SupportRemoteDataSource {
  /// Emits the support phone from `app_settings/general`, or `null` when the
  /// document or the field is missing or empty.
  Stream<String?> watchSupportPhone();
}
