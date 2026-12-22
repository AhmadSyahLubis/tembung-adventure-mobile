import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const mobileRoot = fileURLToPath(new URL('../', import.meta.url));
const [webDirectory] = process.argv.slice(2).filter((arg) => arg !== '--check');
const webRoot = path.resolve(webDirectory ?? path.join(mobileRoot, '..', 'tembung-fighting-game'));
const check = process.argv.includes('--check');

const files = [
  ['app/fonts/barlow-condensed-black.ttf', 'assets/fonts/barlow-condensed-black.ttf'],
  ['public/game/audio/hei-tembung.mp3', 'assets/game/audio/hei-tembung.mp3'],
  ['public/game/audio/maju-lagi.mp3', 'assets/game/audio/maju-lagi.mp3'],
  ['public/game/home/simpang-beo-cover.png', 'assets/game/home/simpang-beo-cover.png'],
  ['public/game/fighters/framing.json', 'assets/game/fighters/framing.json'],
  ...[
    'simpang-beo.png',
    'lau-dendang.png',
    'tembung.png',
    'pajak-gambir.png',
    'kualanamu.png',
    'kopdes-merah-putih.png',
    'penggilingan-padi.png',
    'bengkel-angkutan.png',
    'dermaga-sungai.png',
    'gudang-rantai.png',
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
    [`public/game/fighters/crouch/${id}.webp`, `assets/game/fighters/crouch/${id}.webp`],
    [`public/game/fighters/melee/${id}-punch.webp`, `assets/game/fighters/melee/${id}-punch.webp`],
    [`public/game/fighters/melee/${id}-kick.webp`, `assets/game/fighters/melee/${id}-kick.webp`],
    [`public/game/fighters/melee/${id}-rear.webp`, `assets/game/fighters/melee/${id}-rear.webp`],
    [`public/game/fighters/defeat/${id}.webp`, `assets/game/fighters/defeat/${id}.webp`],
    [`public/game/effects/fighters/${id}.png`, `assets/game/effects/fighters/${id}.png`],
  );
}

const crews = ['peluit', 'rawa', 'kabel', 'peti', 'gema', 'segel', 'giling', 'dinamo', 'arus', 'rantai'];
for (const crew of crews) {
  for (const file of [
    'portrait.png', 'moves.png', 'skills.png', 'guard.png',
    'punch.webp', 'kick.webp', 'rear.webp', 'fall.png', 'grounded.png',
  ]) {
    const relative = `game/enemies/minibosses/${crew}/${file}`;
    files.push([`public/${relative}`, `assets/${relative}`]);
  }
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

const shared = files.map(([web, mobile]) => [path.join(webRoot, web), path.join(mobileRoot, mobile)]);
for (const group of ['bgm', 'sfx']) {
  const audio = `game/audio/${group}`;
  for (const name of fs.readdirSync(path.join(mobileRoot, 'assets', audio)).filter((file) => file.endsWith('.wav'))) {
    shared.push([path.join(mobileRoot, 'assets', audio, name), path.join(webRoot, 'public', audio, name)]);
  }
}

let different = 0;
for (const [source, destination] of shared) {
  const bytes = fs.readFileSync(source);
  if (fs.existsSync(destination) && bytes.equals(fs.readFileSync(destination))) continue;
  different++;
  if (check) {
    console.error(`Asset differs or is missing: ${destination}`);
  } else {
    fs.mkdirSync(path.dirname(destination), { recursive: true });
    fs.copyFileSync(source, destination);
  }
}

if (check && different > 0) process.exitCode = 1;
console.log(`${shared.length} shared assets checked. ${check ? 'Different' : 'Copied'}: ${different}.`);
