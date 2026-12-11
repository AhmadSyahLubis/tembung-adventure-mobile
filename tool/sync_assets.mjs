import fs from 'node:fs';
import path from 'node:path';

const SOURCE_ROOT = 'C:\\Project\\tembung-fighting-game';
const TARGET_ROOT = 'C:\\Project\\tembung-fighting-game-mobile';

const files = [
  ['app/fonts/barlow-condensed-black.ttf', 'assets/fonts/barlow-condensed-black.ttf'],
  ['public/game/audio/hei-tembung.mp3', 'assets/game/audio/hei-tembung.mp3'],
  ['public/game/home/simpang-beo-cover.png', 'assets/game/home/simpang-beo-cover.png'],
  ...[
    'simpang-beo.png',
    'lau-dendang.png',
    'tembung.png',
    'pajak-gambir.png',
    'kualanamu.png',
  ].map((file) => [`public/game/stages/${file}`, `assets/game/stages/${file}`]),
  ...[
    'raka-bara.png',
    'nala-ombak.png',
    'bima-tanah.png',
    'yoga-kilat.png',
    'fatih-angin.png',
  ].map((file) => [`public/game/fighters/${file}`, `assets/game/fighters/${file}`]),
];

const fighterIds = ['raka', 'nala', 'bima', 'yoga', 'fatih'];
for (const id of fighterIds) {
  files.push(
    [`public/game/fighters/poses/${id}-jump.png`, `assets/game/fighters/poses/${id}-jump.png`],
    [`public/game/fighters/walk/${id}.png`, `assets/game/fighters/walk/${id}.png`],
    [`public/game/fighters/skills/${id}.png`, `assets/game/fighters/skills/${id}.png`],
    [`public/game/fighters/guard/${id}.png`, `assets/game/fighters/guard/${id}.png`],
    [`public/game/fighters/melee/${id}-punch.webp`, `assets/game/fighters/melee/${id}-punch.webp`],
    [`public/game/fighters/melee/${id}-kick.webp`, `assets/game/fighters/melee/${id}-kick.webp`],
    [`public/game/fighters/melee/${id}-rear.webp`, `assets/game/fighters/melee/${id}-rear.webp`],
    [`public/game/fighters/defeat/${id}.webp`, `assets/game/fighters/defeat/${id}.webp`],
    [`public/game/effects/fighters/${id}.png`, `assets/game/effects/fighters/${id}.png`],
  );
}

const crews = ['peluit', 'rawa', 'kabel', 'peti', 'gema'];
for (const crew of crews) {
  files.push(
    [`public/game/enemies/boss-${crew}.png`, `assets/game/enemies/boss-${crew}.png`],
    [`public/game/enemies/boss-${crew}-moves.png`, `assets/game/enemies/boss-${crew}-moves.png`],
    [`public/game/enemies/skills/${crew}.png`, `assets/game/enemies/skills/${crew}.png`],
    [`public/game/enemies/guard/${crew}.png`, `assets/game/enemies/guard/${crew}.png`],
    [`public/game/enemies/melee/${crew}-punch.webp`, `assets/game/enemies/melee/${crew}-punch.webp`],
    [`public/game/enemies/melee/${crew}-kick.webp`, `assets/game/enemies/melee/${crew}-kick.webp`],
    [`public/game/enemies/melee/${crew}-rear.webp`, `assets/game/enemies/melee/${crew}-rear.webp`],
    [`public/game/effects/bosses/${crew}.png`, `assets/game/effects/bosses/${crew}.png`],
    [`public/game/enemies/defeat/${crew}/fall.png`, `assets/game/enemies/defeat/${crew}/fall.png`],
    [`public/game/enemies/defeat/${crew}/grounded.png`, `assets/game/enemies/defeat/${crew}/grounded.png`],
    [`public/game/enemies/crews/${crew}/preman.png`, `assets/game/enemies/crews/${crew}/preman.png`],
    [`public/game/enemies/crews/${crew}/bocil.png`, `assets/game/enemies/crews/${crew}/bocil.png`],
    [`public/game/enemies/crews/${crew}/preman-fall.png`, `assets/game/enemies/crews/${crew}/preman-fall.png`],
    [`public/game/enemies/crews/${crew}/portrait.png`, `assets/game/enemies/crews/${crew}/portrait.png`],
  );
}

let copied = 0;
let totalBytes = 0;
for (const [srcRel, dstRel] of files) {
  const src = path.join(SOURCE_ROOT, srcRel);
  const dst = path.join(TARGET_ROOT, dstRel);
  if (!fs.existsSync(src)) {
    throw new Error(`Missing source asset: ${src}`);
  }
  fs.mkdirSync(path.dirname(dst), { recursive: true });
  fs.copyFileSync(src, dst);
  totalBytes += fs.statSync(dst).size;
  copied++;
}

console.log(`Synced ${copied} assets (${(totalBytes / (1024 * 1024)).toFixed(2)} MB).`);
