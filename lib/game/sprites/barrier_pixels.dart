// Pixel maps of barriers and cards (roadmap 4.12, mockup `barrier-card/`).
// Letters: `k` outline, `D` post, `C` card reader in the color of the
// barrier, `X` slot / magnetic stripe, `Q` light (red shut, green open),
// `L` card shine, `G` card, `O` card shade; `.` is transparent.

/// The post of a barrier, 9 × 8: a reader in the barrier's color and a
/// light. It stands on one end of the edge the barrier closes.
const barrierPostPixels = [
  '.kkkkkkk.',
  'kDDDDDDDk',
  'kDCCCCCDk',
  'kDCXXXCDk',
  'kDCCCCCDk',
  'kDDDQDDDk',
  'kDDDDDDDk',
  '.kkkkkkk.',
];

/// A card, 11 × 8, floating over the passenger who holds it.
const cardPixels = [
  'kkkkkkkkkkk',
  'kLLLLLLLLLk',
  'kXXXXXXXXXk',
  'kXXXXXXXXXk',
  'kGGGGGGGGGk',
  'kGOOGGGGGGk',
  'kGOOGGGGGGk',
  'kkkkkkkkkkk',
];
