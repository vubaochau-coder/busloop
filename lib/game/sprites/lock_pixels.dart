// Pixel maps of locks and keys (roadmap 4.12, mockup `locked-bus/`).
// Letters: `k` outline, `S` shackle, `X` shackle shade, `L` body shine,
// `G` body, `O` body shade; `.` is transparent. The chain uses `S` / `X`
// as silver links. Gold and silver locks only swap colors.

/// A padlock, 9 × 11, with a keyhole; hangs over the seats of a bus.
const padlockPixels = [
  '..kkkkk..',
  '.kSSSSSk.',
  '.kSk.kSk.',
  '.kSk.kSk.',
  'kkkkkkkkk',
  'kLLLLLLLk',
  'kGGGkGGGk',
  'kGGGkGGGk',
  'kGGGkGGGk',
  'kOOOOOOOk',
  '.kkkkkkk.',
];

/// The same padlock sprung open, 9 × 12: the shackle lifts on one side.
const openPadlockPixels = [
  '..kkkkk..',
  '.kSSSSSk.',
  '.kSk.kSk.',
  '.kSk.kk..',
  '.kSk.....',
  'kkkkkkkkk',
  'kLLLLLLLk',
  'kGGGkGGGk',
  'kGGGkGGGk',
  'kGGGkGGGk',
  'kOOOOOOOk',
  '.kkkkkkk.',
];

/// A key lying flat, 14 × 7, bow on the left, teeth down on the right.
const keyPixels = [
  '..kkk.........',
  '.kLGGk........',
  'kGGGGGkkkkkkk.',
  'kGGkGGGGGGGGGk',
  'kGGGGGkkkGkGk.',
  '.kGGGk..kkkkk.',
  '..kkk.........',
];

/// A chain of silver links wrapped across a bus, 19 × 5 (two pixels wider
/// than the bus on each side).
const chainPixels = [
  'kkkk...kkkkk...kkkk',
  'SSSkkkkkSSSkkkkkSSS',
  'S.SkSSkkS.SkSSkkS.S',
  'XXXkkkkkXXXkkkkkXXX',
  'kkkk...kkkkk...kkkk',
];

/// One broken link, flying off when a lock opens.
const chainLinkPixels = ['kkk', 'kSk', 'kXk', 'kkk'];
