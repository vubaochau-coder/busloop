/// Developer devices always get sample ads (labelled "Test Ad"), even in a
/// release build with the real units, so the ad flow can be tried without
/// tapping real ads. Only these devices are affected.
///
/// To get an ID: open the app on the device, run
/// `adb logcat | grep "setTestDeviceIds"` and copy the string from the line
/// "Use RequestConfiguration.Builder().setTestDeviceIds(...)".
abstract final class AdTestDevices {
  static const ids = [
    // Poco X7 Pro.
    'DB4FF7003D8724BA6E3BFF2F10685548',
  ];
}
