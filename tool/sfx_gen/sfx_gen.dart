// Synthesizes every sound and music loop as 16-bit mono WAV (ADR-0003).
// Deterministic: fixed seeds, no time or platform input, so reruns give
// byte-identical files. Run: bash scripts/dart.sh run tool/sfx_gen/sfx_gen.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int rate = 22050;
const double tau = math.pi * 2;

/// xorshift32, same as the engine's Rng, so noise is reproducible.
class Noise {
  Noise(this._s);
  int _s;
  double next() {
    _s ^= (_s << 13) & 0xFFFFFFFF;
    _s ^= _s >> 17;
    _s ^= (_s << 5) & 0xFFFFFFFF;
    return (_s & 0xFFFFFFFF) / 0xFFFFFFFF * 2 - 1;
  }
}

List<double> buffer(double seconds) =>
    List<double>.filled((seconds * rate).round(), 0);

/// Attack/decay envelope, 0..1.
double env(double t, double length, {double attack = 0.005}) {
  if (t < attack) return t / attack;
  final d = (t - attack) / (length - attack);
  return d >= 1 ? 0 : math.pow(1 - d, 2).toDouble();
}

/// Adds a tone with a pitch glide from [f0] to [f1].
void tone(
  List<double> out,
  double start,
  double length,
  double f0,
  double f1, {
  double gain = 0.5,
  String wave = 'sine',
  double attack = 0.005,
}) {
  var phase = 0.0;
  final from = (start * rate).round();
  final n = (length * rate).round();
  for (var i = 0; i < n && from + i < out.length; i++) {
    final t = i / rate;
    final f = f0 + (f1 - f0) * (i / n);
    phase += tau * f / rate;
    final s = switch (wave) {
      'square' => math.sin(phase) >= 0 ? 0.6 : -0.6,
      'tri' => 2 / math.pi * math.asin(math.sin(phase)),
      _ => math.sin(phase),
    };
    out[from + i] += s * gain * env(t, length, attack: attack);
  }
}

/// Adds low-passed noise; [cutoff] 0..1 (higher is brighter).
void noise(
  List<double> out,
  double start,
  double length, {
  double gain = 0.5,
  double cutoff = 0.2,
  int seed = 1,
}) {
  final rng = Noise(seed);
  var lp = 0.0;
  final from = (start * rate).round();
  final n = (length * rate).round();
  for (var i = 0; i < n && from + i < out.length; i++) {
    lp += (rng.next() - lp) * cutoff;
    out[from + i] += lp * gain * env(i / rate, length, attack: 0.002);
  }
}

double midi(int note) => 440 * math.pow(2, (note - 69) / 12).toDouble();

void writeWav(String path, List<double> samples, {double peak = 0.8}) {
  var maxAbs = 1e-9;
  for (final s in samples) {
    maxAbs = math.max(maxAbs, s.abs());
  }
  final scale = peak / maxAbs;
  final data = ByteData(44 + samples.length * 2);
  void str(int o, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i] * scale * 32767).round().clamp(-32768, 32767);
    data.setInt16(44 + i * 2, v, Endian.little);
  }
  File(path).writeAsBytesSync(data.buffer.asUint8List());
}

Map<String, List<double>> sfx() {
  final s = <String, List<double>>{};

  s['tap'] = buffer(0.04);
  tone(s['tap']!, 0, 0.04, 1800, 1200, gain: 0.3);

  s['dig'] = buffer(0.22);
  for (var i = 0; i < 3; i++) {
    noise(s['dig']!, i * 0.06, 0.08, cutoff: 0.12, seed: 11 + i);
  }

  s['pickup'] = buffer(0.09);
  tone(s['pickup']!, 0, 0.09, 600, 950, gain: 0.4);

  s['deliver'] = buffer(0.25);
  tone(s['deliver']!, 0, 0.12, midi(76), midi(76), gain: 0.35, wave: 'tri');
  tone(s['deliver']!, 0.08, 0.17, midi(83), midi(83), gain: 0.35, wave: 'tri');

  s['build_done'] = buffer(0.45);
  for (final (i, n) in [72, 76, 79, 84].indexed) {
    tone(s['build_done']!, i * 0.07, 0.2, midi(n), midi(n), gain: 0.3);
  }

  s['hatch'] = buffer(0.18);
  tone(s['hatch']!, 0, 0.12, 900, 300, gain: 0.4);
  noise(s['hatch']!, 0, 0.05, gain: 0.2, cutoff: 0.5, seed: 5);

  s['pulse'] = buffer(0.7);
  tone(s['pulse']!, 0, 0.7, 180, 820, gain: 0.35, attack: 0.08);
  tone(s['pulse']!, 0, 0.7, 270, 1230, gain: 0.15, attack: 0.08);

  s['spider'] = buffer(0.6);
  noise(s['spider']!, 0, 0.6, gain: 0.45, cutoff: 0.35, seed: 21);
  tone(s['spider']!, 0, 0.6, 95, 70, gain: 0.25, wave: 'square', attack: 0.05);

  s['bite'] = buffer(0.14);
  tone(s['bite']!, 0, 0.14, 160, 60, gain: 0.6);
  noise(s['bite']!, 0, 0.04, gain: 0.3, cutoff: 0.6, seed: 9);

  s['win'] = buffer(1.2);
  for (final (i, n) in [72, 76, 79, 84, 88].indexed) {
    tone(s['win']!, i * 0.12, 0.5, midi(n), midi(n), gain: 0.3, wave: 'tri');
  }

  s['lose'] = buffer(1.2);
  for (final (i, n) in [67, 63, 60, 55].indexed) {
    tone(s['lose']!, i * 0.2, 0.45, midi(n), midi(n) * 0.98, gain: 0.3);
  }
  return s;
}

/// A short loop: pad chords, bass and a seeded pentatonic melody.
List<double> music({
  required int bpm,
  required List<List<int>> chords,
  required List<int> scale,
  required int seed,
  required String lead,
}) {
  final beat = 60 / bpm;
  final bars = chords.length;
  final out = buffer(bars * 4 * beat);
  final rng = Noise(seed);
  for (var bar = 0; bar < bars; bar++) {
    final t0 = bar * 4 * beat;
    final chord = chords[bar];
    for (final n in chord) {
      tone(out, t0, 4 * beat, midi(n), midi(n), gain: 0.07, attack: 0.3);
    }
    for (var b = 0; b < 4; b++) {
      final root = midi(chord.first - 12);
      tone(out, t0 + b * beat, beat * 0.9, root, root, gain: 0.18, wave: 'tri');
    }
    for (var e = 0; e < 8; e++) {
      // Rests keep the melody airy; 1 in 3 eighth notes is silent.
      if (rng.next() < -0.33) continue;
      final idx = ((rng.next() + 1) / 2 * scale.length).floor() % scale.length;
      final f = midi(scale[idx]);
      tone(out, t0 + e * beat / 2, beat * 0.45, f, f, gain: 0.12, wave: lead);
    }
  }
  return out;
}

void main() {
  const dir = 'assets/audio';
  Directory(dir).createSync(recursive: true);
  for (final e in sfx().entries) {
    writeWav('$dir/${e.key}.wav', e.value);
  }
  // Calm loop in C major pentatonic.
  writeWav(
    '$dir/music_colony.wav',
    music(
      bpm: 92,
      chords: const [
        [60, 64, 67],
        [57, 60, 64],
        [53, 57, 60],
        [55, 59, 62],
        [60, 64, 67],
        [57, 60, 64],
        [53, 57, 60],
        [55, 59, 62],
      ],
      scale: const [72, 74, 76, 79, 81, 84],
      seed: 7,
      lead: 'tri',
    ),
    peak: 0.5,
  );
  // Tense loop in A minor for predator attacks.
  writeWav(
    '$dir/music_danger.wav',
    music(
      bpm: 124,
      chords: const [
        [57, 60, 64],
        [57, 60, 64],
        [53, 57, 60],
        [52, 56, 59],
        [57, 60, 64],
        [57, 60, 64],
        [50, 53, 57],
        [52, 56, 59],
      ],
      scale: const [69, 72, 74, 76, 79, 81],
      seed: 13,
      lead: 'square',
    ),
    peak: 0.5,
  );
  stdout.writeln('[audio] wrote ${sfx().length} sfx and 2 music loops to $dir');
}
