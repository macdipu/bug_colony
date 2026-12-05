/// Deterministic 32-bit xorshift PRNG.
///
/// `dart:math` Random is not guaranteed to give the same sequence on the VM
/// and on the web; simulation results must match everywhere (replays,
/// tests, future cloud saves), so the engine owns its generator.
class Rng {
  Rng(int seed) : _state = (seed == 0 ? 0x9E3779B9 : seed) & _mask;

  static const int _mask = 0xFFFFFFFF;
  int _state;

  int _next() {
    var x = _state;
    x ^= (x << 13) & _mask;
    x ^= x >> 17;
    x ^= (x << 5) & _mask;
    return _state = x & _mask;
  }

  /// Uniform integer in [0, max).
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be positive');
    return _next() % max;
  }

  /// Uniform double in [0, 1).
  double nextDouble() => _next() / 4294967296.0;

  bool nextBool() => _next() & 1 == 1;
}
