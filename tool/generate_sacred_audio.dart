import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  final dir = Directory('assets/audio');
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }

  // 1. Generate Temple Bell (Brass Temple Ghanta Chime)
  // Temple bell has fundamental around 880Hz (A5) with distinct non-harmonic partials (e.g., 880Hz, 1760Hz, 2400Hz, 3520Hz)
  // and exponential decay lasting ~3.5 seconds
  generateTempleBell(File('assets/audio/temple_bell.wav'));

  // 2. Generate Sacred Shankh (Conch Shell Drone / Resonance)
  generateShankh(File('assets/audio/shankh.wav'));

  // 3. Generate Flower Sparkle (Puja Pushpanjali Chime)
  generateSparkle(File('assets/audio/sparkle.wav'));

  print('Sacred audio assets created successfully!');
}

void writeWavHeader(BytesBuilder bb, int totalDataLen, int sampleRate, int numChannels, int bitsPerSample) {
  final byteRate = sampleRate * numChannels * (bitsPerSample ~/ 8);
  final blockAlign = numChannels * (bitsPerSample ~/ 8);

  // RIFF chunk
  bb.add(Uint8List.fromList('RIFF'.codeUnits));
  final fileSizeMinus8 = 36 + totalDataLen;
  bb.add(Uint8List(4)..buffer.asByteData().setUint32(0, fileSizeMinus8, Endian.little));
  bb.add(Uint8List.fromList('WAVE'.codeUnits));

  // fmt chunk
  bb.add(Uint8List.fromList('fmt '.codeUnits));
  bb.add(Uint8List(4)..buffer.asByteData().setUint32(0, 16, Endian.little)); // subchunk1Size (16 for PCM)
  bb.add(Uint8List(2)..buffer.asByteData().setUint16(0, 1, Endian.little));  // audioFormat (1 for PCM)
  bb.add(Uint8List(2)..buffer.asByteData().setUint16(0, numChannels, Endian.little));
  bb.add(Uint8List(4)..buffer.asByteData().setUint32(0, sampleRate, Endian.little));
  bb.add(Uint8List(4)..buffer.asByteData().setUint32(0, byteRate, Endian.little));
  bb.add(Uint8List(2)..buffer.asByteData().setUint16(0, blockAlign, Endian.little));
  bb.add(Uint8List(2)..buffer.asByteData().setUint16(0, bitsPerSample, Endian.little));

  // data chunk
  bb.add(Uint8List.fromList('data'.codeUnits));
  bb.add(Uint8List(4)..buffer.asByteData().setUint32(0, totalDataLen, Endian.little));
}

void generateTempleBell(File file) {
  const sampleRate = 44100;
  const durationSeconds = 3.5;
  final totalSamples = (sampleRate * durationSeconds).toInt();
  final bb = BytesBuilder();

  // 16-bit mono
  final totalDataLen = totalSamples * 2;
  writeWavHeader(bb, totalDataLen, sampleRate, 1, 16);

  final sampleData = Int16List(totalSamples);
  final strikeDuration = 0.03; // initial hammer strike transient

  for (int i = 0; i < totalSamples; i++) {
    final t = i / sampleRate;

    // Bell partial frequencies (Hz) & relative amplitudes
    // Strike transient + Metallic modes + Hum tone
    final strike = (t < strikeDuration) ? (1.0 - t / strikeDuration) * 0.4 * (math.sin(2 * math.pi * 4500 * t)) : 0.0;

    // Harmonic & inharmonic temple bell brass partials
    final f0 = 784.0; // G5 - Bright sanctum bell
    final f1 = f0 * 1.5; // Tierce
    final f2 = f0 * 2.0; // Octave
    final f3 = f0 * 2.76; // Prime overtone
    final f4 = f0 * 3.4; // Super-octave

    // Decays (higher partials decay faster)
    final env0 = math.exp(-t * 1.2); // Hum tone decays slowly (warm tail)
    final env1 = math.exp(-t * 2.5);
    final env2 = math.exp(-t * 3.8);
    final env3 = math.exp(-t * 5.0);
    final env4 = math.exp(-t * 7.0);

    // Modulation (subtle tremolo / beating from cast brass irregularities)
    final tremolo = 1.0 + 0.15 * math.sin(2 * math.pi * 5.5 * t);

    final s0 = 0.45 * math.sin(2 * math.pi * f0 * t) * env0 * tremolo;
    final s1 = 0.25 * math.sin(2 * math.pi * f1 * t) * env1;
    final s2 = 0.20 * math.sin(2 * math.pi * f2 * t) * env2;
    final s3 = 0.15 * math.sin(2 * math.pi * f3 * t) * env3;
    final s4 = 0.10 * math.sin(2 * math.pi * f4 * t) * env4;

    double sample = (strike + s0 + s1 + s2 + s3 + s4);
    sample = sample.clamp(-1.0, 1.0);

    sampleData[i] = (sample * 32767).toInt();
  }

  bb.add(sampleData.buffer.asUint8List());
  file.writeAsBytesSync(bb.toBytes());
}

void generateShankh(File file) {
  const sampleRate = 44100;
  const durationSeconds = 3.0;
  final totalSamples = (sampleRate * durationSeconds).toInt();
  final bb = BytesBuilder();

  final totalDataLen = totalSamples * 2;
  writeWavHeader(bb, totalDataLen, sampleRate, 1, 16);

  final sampleData = Int16List(totalSamples);
  for (int i = 0; i < totalSamples; i++) {
    final t = i / sampleRate;

    // Shankh envelope: Slow swell, sustain with gentle vibrato, slow fade
    double env = 1.0;
    if (t < 0.6) {
      env = t / 0.6; // Swell in
    } else if (t > 2.2) {
      env = (durationSeconds - t) / 0.8; // Fade out
    }

    final vibrato = 4.0 * math.sin(2 * math.pi * 5.0 * t);
    final f0 = 220.0 + vibrato; // Sacred A3 deep conch tone

    // Shankh natural harmonics
    final s1 = 0.6 * math.sin(2 * math.pi * f0 * t);
    final s2 = 0.3 * math.sin(2 * math.pi * (f0 * 2) * t);
    final s3 = 0.15 * math.sin(2 * math.pi * (f0 * 3) * t);

    double sample = (s1 + s2 + s3) * env * 0.9;
    sample = sample.clamp(-1.0, 1.0);

    sampleData[i] = (sample * 32767).toInt();
  }

  bb.add(sampleData.buffer.asUint8List());
  file.writeAsBytesSync(bb.toBytes());
}

void generateSparkle(File file) {
  const sampleRate = 44100;
  const durationSeconds = 1.2;
  final totalSamples = (sampleRate * durationSeconds).toInt();
  final bb = BytesBuilder();

  final totalDataLen = totalSamples * 2;
  writeWavHeader(bb, totalDataLen, sampleRate, 1, 16);

  final sampleData = Int16List(totalSamples);
  for (int i = 0; i < totalSamples; i++) {
    final t = i / sampleRate;
    final env = math.exp(-t * 3.5);

    // Delicate glockenspiel twinkle
    final s1 = 0.4 * math.sin(2 * math.pi * 1568.0 * t); // G6
    final s2 = 0.3 * math.sin(2 * math.pi * 2093.0 * t); // C7
    final s3 = 0.3 * math.sin(2 * math.pi * 2637.0 * t); // E7

    double sample = (s1 + s2 + s3) * env * 0.8;
    sample = sample.clamp(-1.0, 1.0);

    sampleData[i] = (sample * 32767).toInt();
  }

  bb.add(sampleData.buffer.asUint8List());
  file.writeAsBytesSync(bb.toBytes());
}
