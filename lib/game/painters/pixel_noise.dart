/// Numbers that look random but are the same every frame and on every
/// phone, for placing details of the scene (roadmap 6.2).
abstract final class PixelNoise {
  /// A number in [0, 1) from [i] and [salt].
  static double unit(int i, int salt) {
    var h = (i * 374761393 + salt * 668265263) & 0x7fffffff;
    h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff;
    return (h ^ (h >> 16)) % 10007 / 10007;
  }
}
