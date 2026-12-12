import fs from 'node:fs';
import path from 'node:path';

const TARGET_ROOT = 'C:\\Project\\tembung-fighting-game-mobile';
const BGM_DIR = path.join(TARGET_ROOT, 'assets', 'game', 'audio', 'bgm');
const SFX_DIR = path.join(TARGET_ROOT, 'assets', 'game', 'audio', 'sfx');
const SAMPLE_RATE = 22050;

fs.mkdirSync(BGM_DIR, { recursive: true });
fs.mkdirSync(SFX_DIR, { recursive: true });

// Deterministic PRNG for noise generation
function createRng(seed = 0x51a7b3) {
  let state = seed >>> 0;
  return () => {
    state = (Math.imul(1664525, state) + 1013904223) >>> 0;
    return (state / 0xffffffff) * 2 - 1;
  };
}

function oscSample(wave, phase) {
  const p = phase - Math.floor(phase);
  switch (wave) {
    case 'sine':
      return Math.sin(2 * Math.PI * p);
    case 'triangle':
      return 1 - 4 * Math.abs(Math.round(p - 0.25) - (p - 0.25));
    case 'square':
      return p < 0.5 ? 1 : -1;
    case 'sawtooth':
      return 2 * p - 1;
    default:
      return Math.sin(2 * Math.PI * p);
  }
}

function renderTone(buffer, totalSamples, {
  frequency,
  endFrequency = null,
  duration,
  volume,
  wave = 'sine',
  startTime = 0,
  attack = 0.012,
  wrap = false,
}) {
  const startIdx = Math.floor(startTime * SAMPLE_RATE);
  const stopDur = duration + 0.02;
  const count = Math.ceil(stopDur * SAMPLE_RATE);
  const atkDur = Math.min(attack, duration * 0.35);
  const vStart = 0.0001;
  const vPeak = Math.max(0.0002, volume);
  const fEnd = endFrequency ? Math.max(20, endFrequency) : frequency;
  let phase = 0;

  for (let i = 0; i < count; i++) {
    const t = i / SAMPLE_RATE;
    let env = 0;
    if (t <= atkDur) {
      const k = atkDur > 0 ? t / atkDur : 1;
      env = vStart * Math.pow(vPeak / vStart, k);
    } else if (t <= duration) {
      const k = (t - atkDur) / Math.max(0.0001, duration - atkDur);
      env = vPeak * Math.pow(vStart / vPeak, k);
    } else {
      const fade = Math.max(0, 1 - (t - duration) / 0.02);
      env = vStart * fade;
    }

    let freq = frequency;
    if (endFrequency && duration > 0) {
      const k = Math.min(1, t / duration);
      freq = frequency * Math.pow(fEnd / frequency, k);
    }

    phase += freq / SAMPLE_RATE;
    const sample = oscSample(wave, phase) * env;
    const idx = startIdx + i;
    if (wrap) {
      buffer[((idx % totalSamples) + totalSamples) % totalSamples] += sample;
    } else if (idx >= 0 && idx < totalSamples) {
      buffer[idx] += sample;
    }
  }
}

function biquadCoeffs(type, freq, q) {
  const w0 = 2 * Math.PI * Math.min(SAMPLE_RATE * 0.45, Math.max(20, freq)) / SAMPLE_RATE;
  const cosw = Math.cos(w0);
  const alpha = Math.sin(w0) / (2 * q);
  let b0 = 0;
  let b1 = 0;
  let b2 = 0;
  const a0 = 1 + alpha;
  const a1 = -2 * cosw;
  const a2 = 1 - alpha;
  if (type === 'lowpass') {
    b0 = (1 - cosw) / 2;
    b1 = 1 - cosw;
    b2 = (1 - cosw) / 2;
  } else if (type === 'highpass') {
    b0 = (1 + cosw) / 2;
    b1 = -(1 + cosw);
    b2 = (1 + cosw) / 2;
  } else {
    // bandpass
    b0 = alpha;
    b1 = 0;
    b2 = -alpha;
  }
  return {
    b0: b0 / a0,
    b1: b1 / a0,
    b2: b2 / a0,
    a1: a1 / a0,
    a2: a2 / a0,
  };
}

function renderNoise(buffer, totalSamples, rng, {
  duration,
  volume,
  cutoff,
  endCutoff = cutoff,
  startTime = 0,
  type = 'lowpass',
  wrap = false,
}) {
  const startIdx = Math.floor(startTime * SAMPLE_RATE);
  const count = Math.ceil(duration * SAMPLE_RATE);
  const atkDur = Math.min(0.014, duration * 0.22);
  const q = type === 'bandpass' ? 0.8 : 0.707;

  let x1 = 0;
  let x2 = 0;
  let y1 = 0;
  let y2 = 0;
  let coeffs = biquadCoeffs(type, cutoff, q);

  for (let i = 0; i < count; i++) {
    const t = i / SAMPLE_RATE;
    if (i % 16 === 0 && cutoff !== endCutoff && duration > 0) {
      const k = Math.min(1, t / duration);
      const fc = cutoff * Math.pow(Math.max(20, endCutoff) / Math.max(20, cutoff), k);
      coeffs = biquadCoeffs(type, fc, q);
    }
    const x0 = rng();
    const y0 = coeffs.b0 * x0 + coeffs.b1 * x1 + coeffs.b2 * x2 - coeffs.a1 * y1 - coeffs.a2 * y2;
    x2 = x1;
    x1 = x0;
    y2 = y1;
    y1 = y0;

    let env = 0;
    if (t <= atkDur) {
      const k = atkDur > 0 ? t / atkDur : 1;
      env = 0.0001 + (volume - 0.0001) * k;
    } else {
      const k = (t - atkDur) / Math.max(0.0001, duration - atkDur);
      env = Math.max(0.0001, volume) * Math.pow(0.0001 / Math.max(0.0002, volume), k);
    }

    const sample = y0 * env;
    const idx = startIdx + i;
    if (wrap) {
      buffer[((idx % totalSamples) + totalSamples) % totalSamples] += sample;
    } else if (idx >= 0 && idx < totalSamples) {
      buffer[idx] += sample;
    }
  }
}

function applyMasterAndWriteWav(filePath, floatBuffer, gain = 1.0) {
  const len = floatBuffer.length;
  const pcm = Buffer.alloc(44 + len * 2);

  // WAV header
  pcm.write('RIFF', 0);
  pcm.writeUInt32LE(36 + len * 2, 4);
  pcm.write('WAVE', 8);
  pcm.write('fmt ', 12);
  pcm.writeUInt32LE(16, 16); // PCM
  pcm.writeUInt16LE(1, 20); // Mono
  pcm.writeUInt16LE(1, 22);
  pcm.writeUInt32LE(SAMPLE_RATE, 24);
  pcm.writeUInt32LE(SAMPLE_RATE * 2, 28);
  pcm.writeUInt16LE(2, 32);
  pcm.writeUInt16LE(16, 34);
  pcm.write('data', 36);
  pcm.writeUInt32LE(len * 2, 40);

  for (let i = 0; i < len; i++) {
    let s = floatBuffer[i] * gain;
    // Soft knee compressor / limiter matching WebAudio master feel
    const abs = Math.abs(s);
    if (abs > 0.72) {
      const excess = abs - 0.72;
      s = Math.sign(s) * (0.72 + Math.tanh(excess * 2.5) * 0.25);
    }
    const clamped = Math.max(-0.99, Math.min(0.99, s));
    pcm.writeInt16LE(Math.round(clamped * 32767), 44 + i * 2);
  }
  fs.writeFileSync(filePath, pcm);
}

// --- Stage Music Data from src/game/music.ts ---
const stageMusic = [
  {
    bpm: 124, root: 50, lead: 'triangle',
    harmony: [[0, 3], [0, 3], [5, 3], [7, 4]],
    phrases: [
      [12, null, 15, 17, null, 15, null, 12, 10, null, 12, null, 7, null, null, null],
      [17, null, 15, null, 12, null, 15, 17, 19, null, null, 15, 12, null, 10, null],
    ],
    bass: [0, 3, 6, 8, 11, 14], kick: [0, 6, 8, 11], snare: [4, 12], hats: [2, 6, 10, 14, 15],
  },
  {
    bpm: 104, root: 52, lead: 'sine',
    harmony: [[0, 3], [10, 4], [5, 3], [7, 3]],
    phrases: [
      [7, null, null, 9, null, 12, null, null, 14, null, 12, null, 9, null, 7, null],
      [12, null, 14, null, null, 16, null, 12, null, 9, null, 7, null, null, 4, null],
    ],
    bass: [0, 5, 8, 13], kick: [0, 8, 13], snare: [6, 12], hats: [2, 5, 10, 15],
  },
  {
    bpm: 144, root: 47, lead: 'square',
    harmony: [[0, 3], [3, 4], [8, 4], [7, 4]],
    phrases: [
      [12, 12, null, 15, 19, null, null, 17, 15, null, 12, 10, null, 7, null, 10],
      [12, null, 19, null, 22, 19, null, 17, 15, null, 17, null, 12, 10, 7, null],
    ],
    bass: [0, 2, 4, 6, 8, 10, 12, 14], kick: [0, 3, 8, 10], snare: [4, 12], hats: [2, 5, 6, 9, 11, 14, 15],
  },
  {
    bpm: 116, root: 48, lead: 'triangle',
    harmony: [[0, 4], [5, 4], [0, 4], [7, 4]],
    phrases: [
      [4, null, 7, null, 9, 7, null, 4, 7, null, null, 9, 12, null, 9, null],
      [12, null, 9, 7, null, 4, null, 7, null, 9, null, null, 7, 4, 2, null],
    ],
    bass: [0, 3, 7, 8, 11, 14], kick: [0, 7, 10], snare: [4, 12, 15], hats: [2, 6, 9, 13],
  },
  {
    bpm: 132, root: 45, lead: 'sawtooth',
    harmony: [[0, 3], [8, 4], [5, 3], [7, 4]],
    phrases: [
      [12, null, null, 19, null, 15, 12, null, 10, null, 15, null, 19, null, null, 10],
      [24, null, 19, null, 15, 17, null, 19, 22, null, null, 15, 12, null, 7, null],
    ],
    bass: [0, 4, 6, 8, 12, 14], kick: [0, 4, 8, 12], snare: [4, 12], hats: [2, 6, 7, 10, 14, 15],
  },
  {
    bpm: 110, root: 50, lead: 'triangle',
    harmony: [[0, 3], [5, 3], [8, 4], [7, 4]],
    phrases: [
      [12, null, 15, null, 17, 15, null, 12, 10, null, 7, null, 10, 12, null, null],
      [17, null, 19, null, 15, 12, null, 15, 17, null, 15, null, 12, null, 10, null],
    ],
    bass: [0, 3, 6, 8, 11, 14], kick: [0, 7, 8, 11], snare: [4, 12], hats: [2, 6, 10, 14],
  },
  {
    bpm: 122, root: 53, lead: 'sine',
    harmony: [[0, 4], [5, 4], [9, 3], [7, 4]],
    phrases: [
      [7, 9, null, 12, null, 9, 7, null, 4, 7, null, 9, null, 7, 4, null],
      [12, null, 16, 14, null, 12, 9, null, 7, 9, null, 12, 9, null, 7, null],
    ],
    bass: [0, 3, 5, 8, 11, 13], kick: [0, 5, 8, 13], snare: [4, 12, 15], hats: [2, 6, 9, 13, 15],
  },
  {
    bpm: 147, root: 46, lead: 'square',
    harmony: [[0, 3], [10, 4], [6, 4], [7, 4]],
    phrases: [
      [12, null, 12, 15, 18, null, 17, 15, 12, null, 10, null, 12, 15, null, 7],
      [24, null, 22, 19, 18, 19, null, 15, 17, 15, null, 12, 10, null, 7, null],
    ],
    bass: [0, 2, 4, 7, 8, 10, 12, 14], kick: [0, 3, 7, 8, 11], snare: [4, 12], hats: [2, 5, 6, 9, 13, 15],
  },
  {
    bpm: 106, root: 48, lead: 'triangle',
    harmony: [[0, 3], [5, 3], [8, 4], [10, 4]],
    phrases: [
      [7, null, 10, 12, null, 10, null, 7, 5, null, 7, null, 10, 12, null, null],
      [15, null, 12, 10, null, 7, 10, null, 12, null, 10, 7, null, 5, 3, null],
    ],
    bass: [0, 4, 7, 8, 13], kick: [0, 7, 10], snare: [5, 12], hats: [2, 6, 9, 11, 14],
  },
  {
    bpm: 139, root: 42, lead: 'sawtooth',
    harmony: [[0, 3], [8, 4], [6, 4], [7, 4]],
    phrases: [
      [12, null, 15, 18, null, 19, 18, null, 15, 12, null, 10, null, 12, null, 7],
      [24, null, 22, 19, 18, null, 19, 22, 24, null, 18, 15, 17, null, 12, null],
    ],
    bass: [0, 2, 4, 6, 8, 10, 12, 14], kick: [0, 3, 6, 8, 11, 14], snare: [4, 12, 15], hats: [2, 5, 7, 10, 13, 15],
  },
];

function musicNotes(track, step) {
  const bar = Math.floor(step / 16) % 8;
  const beat = step % 16;
  const [offset, third] = track.harmony[bar % track.harmony.length];
  const root = track.root + offset;
  const phrase = track.phrases[Math.floor(bar / 4)];
  const turnaround = bar === 3 || bar === 7;
  const melody = turnaround && beat >= 12
    ? [third + offset + 12, null, offset + 7, bar === 7 ? 11 : null][beat - 12]
    : phrase[beat];
  const nextNote = phrase.findIndex((note, index) => index > beat && note !== null);
  const chord = [root, root + third, root + 7, root + 12];
  const chordVoice = [0, 2, 1, 3][(Math.floor(beat / 2) + bar) % 4];
  const arpeggio = beat % 2 === 0 && (bar >= 4 || melody === null) ? chord[chordVoice] + 12 : null;
  return {
    lead: melody === null ? null : track.root + melody,
    leadLength: Math.max(0.82, Math.min(2.65, (nextNote === -1 ? 16 : nextNote) - beat - 0.13)),
    bass: track.bass.includes(beat) ? root - (beat === 0 || beat === 8 || (bar % 2 === 0 && beat < 8) ? 12 : beat === 14 ? 0 : 5) : null,
    chord: beat === 0 ? chord.slice(0, 3) : [],
    arpeggio,
    kick: track.kick.includes(beat),
    snare: track.snare.includes(beat),
    hat: track.hats.includes(beat),
    hatAccent: beat % 4 === 2 ? 1 : 0.56,
    fill: turnaround && (beat === 13 || beat === 15) ? (beat === 13 ? 165 : 118) : null,
  };
}

const noteFrequency = (midi) => 440 * 2 ** ((midi - 69) / 12);

const rng = createRng();
let bgmCount = 0;

const onlyStageArg = process.argv.slice(2).find((arg) => arg.startsWith('--stage='));
const onlyStage = onlyStageArg === undefined ? undefined : Number(onlyStageArg.slice('--stage='.length));
if (onlyStage !== undefined && (!Number.isInteger(onlyStage) || onlyStage < 0 || onlyStage >= stageMusic.length)) {
  throw new RangeError(`Use --stage=0 through --stage=${stageMusic.length - 1}`);
}

const selectedStages = onlyStage === undefined ? [...stageMusic.keys()] : [onlyStage];
for (const stageIdx of selectedStages) {
  const track = stageMusic[stageIdx];
  const interval = 60 / track.bpm / 4;
  const totalDuration = interval * 128;
  const totalSamples = Math.round(totalDuration * SAMPLE_RATE);
  const buf = new Float32Array(totalSamples);

  for (let step = 0; step < 128; step++) {
    const at = step * interval;
    const notes = musicNotes(track, step);
    for (const pitch of notes.chord) {
      renderTone(buf, totalSamples, {
        frequency: noteFrequency(pitch),
        duration: interval * 18,
        volume: 0.024,
        wave: 'sine',
        startTime: at,
        attack: interval * 2.5,
        wrap: true,
      });
    }
    if (notes.bass !== null) {
      const hz = noteFrequency(notes.bass);
      renderTone(buf, totalSamples, { frequency: hz, duration: interval * 2.6, volume: 0.09, wave: 'sine', startTime: at, wrap: true });
      renderTone(buf, totalSamples, { frequency: hz * 2, duration: interval * 1.4, volume: 0.027, wave: 'triangle', startTime: at, wrap: true });
    }
    if (notes.lead !== null) {
      const hz = noteFrequency(notes.lead);
      const length = interval * notes.leadLength;
      const bright = track.lead === 'square' || track.lead === 'sawtooth';
      renderTone(buf, totalSamples, { frequency: hz, duration: length, volume: 0.055, wave: 'triangle', startTime: at, wrap: true });
      renderTone(buf, totalSamples, {
        frequency: hz * (bright ? 1 : 2),
        duration: length * 0.65,
        volume: bright ? 0.012 : 0.024,
        wave: track.lead,
        startTime: at,
        wrap: true,
      });
      renderTone(buf, totalSamples, { frequency: hz, duration: length, volume: 0.013, wave: 'sine', startTime: at + interval * 2.95, wrap: true });
    }
    if (notes.arpeggio !== null) {
      renderTone(buf, totalSamples, {
        frequency: noteFrequency(notes.arpeggio),
        duration: interval * 1.7,
        volume: 0.025,
        wave: 'sine',
        startTime: at,
        attack: 0.004,
        wrap: true,
      });
    }
    if (notes.kick) {
      renderTone(buf, totalSamples, { frequency: 135, endFrequency: 37, duration: 0.16, volume: 0.132, wave: 'sine', startTime: at, attack: 0.004, wrap: true });
    }
    if (notes.snare) {
      renderNoise(buf, totalSamples, rng, { duration: 0.15, volume: 0.105, cutoff: 2100, endCutoff: 2800, startTime: at, type: 'bandpass', wrap: true });
      renderTone(buf, totalSamples, { frequency: 180, endFrequency: 103, duration: 0.09, volume: 0.034, wave: 'triangle', startTime: at, attack: 0.004, wrap: true });
    }
    if (notes.hat) {
      renderNoise(buf, totalSamples, rng, { duration: 0.055, volume: 0.036 * notes.hatAccent, cutoff: 5800, startTime: at + interval * 0.07, type: 'highpass', wrap: true });
    }
    if (notes.fill !== null) {
      renderTone(buf, totalSamples, { frequency: notes.fill, endFrequency: notes.fill / 2, duration: 0.13, volume: 0.082, wave: 'triangle', startTime: at, attack: 0.005, wrap: true });
    }
  }

  applyMasterAndWriteWav(path.join(BGM_DIR, `stage_${stageIdx}.wav`), buf, 1.45);
  bgmCount++;
}

if (onlyStage !== undefined) {
  console.log(`Generated stage_${onlyStage}.wav.`);
  process.exit(0);
}

// --- SFX helper ---
let sfxCount = 0;
function writeSfx(name, totalDuration, buildFn, gain = 1.65) {
  const totalSamples = Math.ceil((totalDuration + 0.05) * SAMPLE_RATE);
  const buf = new Float32Array(totalSamples);
  buildFn(buf, totalSamples);
  applyMasterAndWriteWav(path.join(SFX_DIR, `${name}.wav`), buf, gain);
  sfxCount++;
}

// Basic & UI SFX from src/game/audio.ts
writeSfx('jump', 0.14, (buf, n) => renderTone(buf, n, { frequency: 190, endFrequency: 290, duration: 0.1, volume: 0.035, wave: 'triangle' }), 3.2);
writeSfx('land_hero', 0.12, (buf, n) => renderNoise(buf, n, rng, { duration: 0.08, volume: 0.025, cutoff: 700 }), 4.5);
writeSfx('land_preman', 0.14, (buf, n) => renderNoise(buf, n, rng, { duration: 0.1, volume: 0.026, cutoff: 580 }), 4.5);
writeSfx('land_boss', 0.24, (buf, n) => {
  renderNoise(buf, n, rng, { duration: 0.15, volume: 0.043, cutoff: 520 });
  renderTone(buf, n, { frequency: 91, endFrequency: 37, duration: 0.2, volume: 0.065, wave: 'triangle' });
}, 3.2);
writeSfx('step', 0.06, (buf, n) => renderNoise(buf, n, rng, { duration: 0.035, volume: 0.008, cutoff: 420 }), 5.0);
writeSfx('guard', 0.16, (buf, n) => {
  renderTone(buf, n, { frequency: 520, endFrequency: 270, duration: 0.12, volume: 0.035, wave: 'triangle' });
  renderNoise(buf, n, rng, { duration: 0.07, volume: 0.012, cutoff: 2400 });
}, 3.4);
writeSfx('hit', 0.17, (buf, n) => {
  renderTone(buf, n, { frequency: 125, endFrequency: 52, duration: 0.13, volume: 0.065, wave: 'sawtooth' });
  renderNoise(buf, n, rng, { duration: 0.08, volume: 0.03, cutoff: 2100 });
}, 2.8);
writeSfx('ko', 0.54, (buf, n) => {
  renderTone(buf, n, { frequency: 105, endFrequency: 34, duration: 0.5, volume: 0.07, wave: 'sawtooth' });
}, 2.8);
writeSfx('flee', 0.26, (buf, n) => {
  renderTone(buf, n, { frequency: 470, endFrequency: 740, duration: 0.22, volume: 0.025, wave: 'triangle' });
}, 3.5);
writeSfx('wave', 0.39, (buf, n) => {
  renderTone(buf, n, { frequency: 120, endFrequency: 230, duration: 0.35, volume: 0.045, wave: 'triangle' });
  renderTone(buf, n, { frequency: 240, endFrequency: 410, duration: 0.3, volume: 0.02, wave: 'sine' });
}, 3.2);
writeSfx('charge_skill', 0.24, (buf, n) => {
  renderTone(buf, n, { frequency: 207, endFrequency: 306, duration: 0.2, volume: 0.023, wave: 'triangle' });
}, 3.5);
writeSfx('charge_ultimate', 0.59, (buf, n) => {
  renderTone(buf, n, { frequency: 98, endFrequency: 245, duration: 0.55, volume: 0.055, wave: 'triangle' });
  renderTone(buf, n, { frequency: 147, endFrequency: 392, duration: 0.48, volume: 0.026, wave: 'sine' });
}, 3.0);

// Attack melee SFX
writeSfx('punch_hero', 0.14, (buf, n) => {
  renderNoise(buf, n, rng, { duration: 0.08, volume: 0.076, cutoff: 1800, endCutoff: 640, type: 'bandpass' });
  renderTone(buf, n, { frequency: 230, endFrequency: 75, duration: 0.1, volume: 0.035, wave: 'triangle' });
}, 2.8);
writeSfx('punch_boss', 0.14, (buf, n) => {
  renderNoise(buf, n, rng, { duration: 0.08, volume: 0.1, cutoff: 1800, endCutoff: 640, type: 'bandpass' });
  renderTone(buf, n, { frequency: 148, endFrequency: 75, duration: 0.1, volume: 0.035, wave: 'triangle' });
}, 2.6);

for (const [role, freq] of [['hero', 175], ['boss', 118]]) {
  for (const style of ['front', 'high', 'spin']) {
    const spin = style === 'spin';
    const high = style === 'high';
    writeSfx(`kick_${style}_${role}`, 0.25, (buf, n) => {
      renderNoise(buf, n, rng, {
        duration: spin ? 0.21 : 0.14,
        volume: spin ? 0.19 : 0.14,
        cutoff: high ? 2800 : 1550,
        endCutoff: spin ? 470 : 790,
        type: 'bandpass',
      });
      renderTone(buf, n, { frequency: freq, endFrequency: 62, duration: 0.15, volume: 0.042, wave: 'triangle' });
    }, 2.2);
  }
}

writeSfx('attack_bocil', 0.2, (buf, n) => {
  renderNoise(buf, n, rng, { duration: 0.12, volume: 0.09, cutoff: 1960, endCutoff: 790, type: 'bandpass' });
  renderTone(buf, n, { frequency: 425, endFrequency: 105, duration: 0.17, volume: 0.04, wave: 'triangle' });
}, 2.8);
writeSfx('attack_preman_special', 0.2, (buf, n) => {
  renderNoise(buf, n, rng, { duration: 0.12, volume: 0.09, cutoff: 1960, endCutoff: 790, type: 'bandpass' });
  renderTone(buf, n, { frequency: 170, endFrequency: 105, duration: 0.17, volume: 0.04, wave: 'triangle' });
}, 2.8);

for (const finisher of ['push', 'stagger', 'sweep']) {
  const sweep = finisher === 'sweep';
  writeSfx(`finisher_${finisher}`, 0.26, (buf, n) => {
    renderNoise(buf, n, rng, {
      duration: sweep ? 0.22 : 0.12,
      volume: 0.18,
      cutoff: sweep ? 2350 : 1500,
      endCutoff: 520,
      type: 'bandpass',
    });
    renderTone(buf, n, {
      frequency: finisher === 'stagger' ? 148 : 103,
      endFrequency: 43,
      duration: 0.19,
      volume: 0.076,
      wave: 'triangle',
    });
  }, 2.0);
}

// --- Elemental cues from src/game/elementSound.ts ---
const tone = (start, end, duration, volume, wave = 'sine', delay = 0) => ({ kind: 'tone', start, end, duration, volume, wave, delay });
const noise = (filter, start, end, duration, volume, delay = 0) => ({ kind: 'noise', filter, start, end, duration, volume, delay });
const crackle = (delays, volume) => delays.map((delay, i) => noise('bandpass', 2400 + (i % 3) * 950, 800, 0.036, volume, delay));
const droplets = (delays, base) => delays.map((delay, i) => tone(base + (i % 3) * 110, base * 1.7, 0.095, 0.049, 'sine', delay));
const sparks = (delays, base) => delays.map((delay, i) => tone(base + (i % 3) * 390, base * 0.45, 0.043, 0.033, 'square', delay));
const echoes = (delays, base, end, length) => delays.map((delay, i) => tone(base, end, length, 0.092 * 0.62 ** i, 'triangle', delay));

const elementalCues = {
  fire: {
    special1: [noise('bandpass', 720, 2300, 0.23, 0.29), tone(137, 53, 0.19, 0.08, 'triangle'), ...crackle([0.018, 0.063, 0.11, 0.16], 0.19)],
    special2: [noise('bandpass', 480, 2300, 0.31, 0.24), noise('bandpass', 1550, 470, 0.24, 0.18, 0.13), ...crackle([0.065, 0.14, 0.19, 0.24, 0.31], 0.14)],
    special3: [noise('bandpass', 2600, 540, 0.48, 0.32), tone(95, 29, 0.43, 0.09, 'triangle'), ...crackle([0.015, 0.037, 0.09, 0.16, 0.24, 0.32, 0.41], 0.18)],
    ultimate: [noise('lowpass', 1800, 280, 0.79, 0.29), noise('bandpass', 390, 1950, 0.45, 0.22, 0.19), tone(64, 31, 0.56, 0.115, 'triangle'), ...crackle([0.02, 0.061, 0.12, 0.19, 0.25, 0.33, 0.46, 0.57, 0.66], 0.16)],
  },
  water: {
    special1: [noise('bandpass', 4000, 1200, 0.3, 0.22), tone(690, 255, 0.19, 0.05), ...droplets([0.055, 0.12, 0.195], 430)],
    special2: [noise('bandpass', 1050, 3400, 0.39, 0.17), ...droplets([0, 0.055, 0.115, 0.175, 0.246], 520)],
    special3: [noise('bandpass', 1600, 520, 0.49, 0.26), tone(380, 96, 0.37, 0.065), ...droplets([0.086, 0.15, 0.21, 0.285, 0.37], 320)],
    ultimate: [noise('lowpass', 3700, 660, 0.65, 0.25), noise('bandpass', 2900, 1200, 0.47, 0.18, 0.21), tone(290, 55, 0.56, 0.086), ...droplets([0.12, 0.166, 0.22, 0.29, 0.345, 0.41, 0.48], 410)],
  },
  lightning: {
    special1: [noise('highpass', 4900, 2000, 0.12, 0.18), ...sparks([0, 0.037, 0.079], 960)],
    special2: [noise('bandpass', 720, 5200, 0.16, 0.24), ...sparks([0.01, 0.064, 0.125], 630), tone(430, 1280, 0.14, 0.05, 'triangle')],
    special3: [noise('highpass', 6500, 1600, 0.12, 0.25), tone(157, 37, 0.34, 0.09, 'triangle', 0.036), ...sparks([0, 0.018, 0.094, 0.161], 1290)],
    ultimate: [noise('highpass', 5600, 870, 0.55, 0.2), tone(130, 38, 0.42, 0.08, 'triangle'), ...sparks([0.01, 0.048, 0.098, 0.136, 0.205, 0.27, 0.327, 0.415, 0.51], 820)],
  },
  earth: {
    special1: [tone(122, 38, 0.29, 0.14, 'triangle'), noise('lowpass', 1200, 270, 0.29, 0.28), noise('bandpass', 1930, 600, 0.08, 0.13, 0.07)],
    special2: [tone(82, 58, 0.31, 0.105, 'triangle'), noise('bandpass', 600, 210, 0.14, 0.24), noise('bandpass', 950, 260, 0.16, 0.18, 0.095)],
    special3: [noise('bandpass', 1050, 350, 0.37, 0.25), tone(108, 42, 0.22, 0.13, 'triangle', 0.11), noise('lowpass', 1500, 280, 0.2, 0.2, 0.14)],
    ultimate: [tone(67, 29, 0.8, 0.16, 'triangle'), noise('lowpass', 1700, 260, 0.63, 0.32), ...[0.15, 0.31, 0.48].map((delay) => noise('bandpass', 1100, 360, 0.18, 0.23, delay))],
  },
  wind: {
    special1: [noise('bandpass', 700, 2850, 0.25, 0.26), tone(415, 670, 0.22, 0.032)],
    special2: [noise('bandpass', 510, 1980, 0.24, 0.22), noise('bandpass', 2100, 660, 0.29, 0.23, 0.12), tone(580, 213, 0.36, 0.044)],
    special3: [noise('bandpass', 3500, 590, 0.44, 0.26), tone(750, 169, 0.37, 0.062), noise('bandpass', 1350, 820, 0.2, 0.18, 0.22)],
    ultimate: [noise('bandpass', 420, 2700, 0.59, 0.29), noise('bandpass', 1930, 530, 0.55, 0.21, 0.22), tone(332, 78, 0.62, 0.065), tone(113, 42, 0.66, 0.081, 'triangle', 0.07)],
  },
  echo: {
    special1: echoes([0, 0.11, 0.23, 0.35], 360, 226, 0.15),
    special2: [...echoes([0, 0.18, 0.37], 480, 152, 0.22), tone(720, 200, 0.25, 0.038, 'sine', 0.035)],
    special3: [...echoes([0, 0.15, 0.34, 0.53], 178, 73, 0.28), noise('bandpass', 850, 230, 0.27, 0.14)],
    ultimate: [...echoes([0, 0.15, 0.34, 0.51, 0.69], 275, 55, 0.36), ...echoes([0.08, 0.28, 0.48], 412, 168, 0.29), tone(76, 31, 0.62, 0.11, 'triangle')],
  },
};

function renderCue(name, cue, pitch, stretch) {
  let maxTime = 0;
  for (const layer of cue) {
    maxTime = Math.max(maxTime, (layer.delay + layer.duration) * stretch);
  }
  writeSfx(name, maxTime + 0.03, (buf, n) => {
    for (const layer of cue) {
      const at = layer.delay * stretch;
      const duration = layer.duration * stretch;
      if (layer.kind === 'tone') {
        renderTone(buf, n, {
          frequency: layer.start * pitch,
          endFrequency: layer.end * pitch,
          duration,
          volume: layer.volume,
          wave: layer.wave,
          startTime: at,
          attack: 0.005,
        });
      } else {
        renderNoise(buf, n, rng, {
          duration,
          volume: layer.volume,
          cutoff: layer.start * pitch,
          endCutoff: layer.end * pitch,
          startTime: at,
          type: layer.filter,
        });
      }
    }
  }, 1.55);
}

for (const [element, moves] of Object.entries(elementalCues)) {
  for (const [move, cue] of Object.entries(moves)) {
    renderCue(`elem_${element}_${move}`, cue, 1.0, 1.0);
  }
}

for (const element of ['wind', 'water', 'lightning', 'earth', 'echo']) {
  for (const [move, cue] of Object.entries(elementalCues[element])) {
    renderCue(`elem_boss_${element}_${move}`, cue, 0.84, 1.15);
  }
}

console.log(`Generated ${bgmCount} stage BGM WAVs and ${sfxCount} SFX WAVs.`);
