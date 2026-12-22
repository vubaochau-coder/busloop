/// How a flexible update started by `AppUpdateGateway.downloadFlexible`
/// ended.
enum AppUpdateDownload {
  /// Downloaded; installed on the next restart.
  downloaded,

  /// The player said no in the Play dialog.
  declined,

  /// Play could not download it (no network, no space...).
  failed,
}
