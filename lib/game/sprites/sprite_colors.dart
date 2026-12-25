import 'dart:ui';

/// Fixed colors of the pixel art (roadmap 6.3); bus colors are in
/// `bus_palette.dart`.
const spriteOutline = Color(0xFF1E2128);
const spriteSkin = Color(0xFFF2C9A0);
const spriteHair = Color(0xFF5A3A22);

/// Dark windshield, so the white arrow stands out (roadmap 6.2).
const spriteGlass = Color(0xFF242832);
const spriteGlassShine = Color(0xFF5C687C);
const spriteWhite = Color(0xFFFFFFFF);
const spriteHeadlight = Color(0xFFFFF3B0);
const spriteTailLight = Color(0xFFFF6A5C);

/// Body of a hidden bus (roadmap 4.11): a gray no bus color comes close to,
/// and its shaded parts.
const spriteHiddenBody = Color(0xFF9AA1AB);
const spriteHiddenDark = Color(0xFF5D6470);

/// Neutral grays of skin details (wheels, wings, nozzles: roadmap 10).
const spriteGray = Color(0xFF4A4F57);
const spriteGrayLight = Color(0xFF8A93A0);

/// The light shade of a skin's body: [body] mixed with 35% white.
Color spriteLight(Color body) => Color.lerp(body, spriteWhite, 0.35)!;
