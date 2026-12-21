/// Pixel maps of the plants around the scene (roadmap 6.2), feet on the
/// last row. Plants that sway have one map per frame. Letters: `k`
/// outline, `g` leaf, `l` light leaf, `p` petal, `y` flower heart; `.` is
/// transparent.
const tuftFrames = [
  [
    '........',
    '.l......',
    '.g...l..',
    '..g..g.l',
    'l.g.g.g.',
    '.gg.g.g.',
    '..gggg..',
    '.gggggg.',
  ],
  [
    '........',
    '...l....',
    '...g..l.',
    'l..g..g.',
    '.g.g.g..',
    '.gg.gg..',
    '..gggg..',
    '.gggggg.',
  ],
  [
    '........',
    '....l...',
    '..l.g...',
    '.lg.g..l',
    '..g.g.g.',
    '..gg.gg.',
    '..gggg..',
    '.gggggg.',
  ],
];

/// A flower on a stem, leaning left then right.
const flowerFrames = [
  [
    '.kpk....',
    'kpypk...',
    '.kpk....',
    '..g.....',
    '..g.l...',
    '...gl...',
    '.l.g....',
    '..lg....',
    '...g....',
  ],
  [
    '...kpk..',
    '..kpypk.',
    '...kpk..',
    '....g...',
    '..l.g...',
    '..lg....',
    '...g.l..',
    '...gl...',
    '...g....',
  ],
];

/// A round bush with a few flowers, drawn still.
const bushPixels = [
  '...kkkkkk...',
  '..klgllggk..',
  '.klglpggggk.',
  'kglggggglggk',
  'kggpggglgggk',
  'kgggglgggpgk',
  'kgggggggggk.',
  '.kgggggggk..',
  '..kkkkkkk...',
];

/// A butterfly, wings open then closed.
const butterflyFrames = [
  ['pp.k.pp', 'pyp.pyp', '.pp.pp.', '..pkp..', '.pp.pp.'],
  ['.......', '..pkp..', '..yky..', '..pkp..', '.......'],
];
