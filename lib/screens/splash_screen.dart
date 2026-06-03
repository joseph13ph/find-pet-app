import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:find_pet/main.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _PawParticle {
  const _PawParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.angle,
    required this.delay,
    required this.duration,
  });

  final double x;
  final double y;
  final double size;
  final double angle;
  final double delay;
  final double duration;
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Duration _totalDuration = Duration(milliseconds: 5200);

  late final AnimationController _controller;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _logoOffset;
  late final Animation<double> _titleOpacity;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _progressOpacity;
  late final AudioPlayer _audioPlayer;
  bool _soundPlayed = false;

  @override
  void initState() {
    super.initState();

    _audioPlayer = AudioPlayer();
    _controller = AnimationController(vsync: this, duration: _totalDuration)
      ..forward();

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.66, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.42, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.28, 0.64, curve: Curves.elasticOut),
      ),
    );

    _logoOffset = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.28, 0.64, curve: Curves.easeOutCubic),
      ),
    );

    _titleOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.52, 0.78, curve: Curves.easeInOut),
    );

    _subtitleOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.58, 0.84, curve: Curves.easeInOut),
    );

    _progressOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.68, 1.0, curve: Curves.easeOut),
    );

    _controller.addListener(() {
      if (_controller.value >= 0.20 && !_soundPlayed) {
        _soundPlayed = true;
        _playCuteBark();
      }
    });

    Future<void>.delayed(_totalDuration + const Duration(milliseconds: 150), () {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<dynamic>(
          pageBuilder: (_, __, ___) => const AuthGate(),
          transitionsBuilder: (_, Animation<double> animation, __, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Size size = MediaQuery.of(context).size;
    final bool compact = size.width < 600;
    final double logoSize = compact ? 144 : 196;
    final double titleSize = compact ? 36 : 46;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              colors.primary,
              colors.secondary,
              colors.tertiary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            final double t = _controller.value;
            return Stack(
              children: <Widget>[
                Positioned.fill(child: _PawField(progress: t)),
                Positioned(
                  left: -30,
                  top: 90,
                  child: _halo(180, colors.primary.withValues(alpha: 0.08)),
                ),
                Positioned(
                  right: -22,
                  bottom: 120,
                  child: _halo(150, colors.secondary.withValues(alpha: 0.08)),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SlideTransition(
                        position: _logoOffset,
                        child: FadeTransition(
                          opacity: _logoOpacity,
                          child: Transform.scale(
                            scale: _logoScale.value,
                            child: Container(
                              width: logoSize,
                              height: logoSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.20),
                                    blurRadius: 32,
                                    offset: const Offset(0, 16),
                                  ),
                                  BoxShadow(
                                    color: colors.primary.withValues(alpha: 0.22),
                                    blurRadius: 36,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(14),
                              child: ClipOval(
                                child: Image.asset(
                                  'logoapk.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeTransition(
                        opacity: _titleOpacity,
                        child: Column(
                          children: <Widget>[
                            Text(
                              'FIND PET',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 6,
                                shadows: <Shadow>[
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            FadeTransition(
                              opacity: _subtitleOpacity,
                              child: Text(
                                'Protegemos huellitas y reencuentros',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: compact ? 13 : 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 42,
                  child: FadeTransition(
                    opacity: _progressOpacity,
                    child: _PawProgressBar(
                      progress: t,
                      activeColor: colors.tertiaryContainer,
                      inactiveColor: colors.onPrimary.withValues(alpha: 0.18),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _playCuteBark() async {
    try {
      await _audioPlayer.setVolume(0.82);
      final Uint8List wave = _buildBarkWave();
      await _audioPlayer.play(BytesSource(wave));
    } catch (_) {
      // El splash sigue aunque el audio falle.
    }
  }

  Uint8List _buildBarkWave() {
    const int sampleRate = 22050;
    const double durationSeconds = 0.26;
    final int sampleCount = (sampleRate * durationSeconds).round();
    final ByteData pcm = ByteData(sampleCount * 2);
    final math.Random random = math.Random(7);

    double sampleAt(int index) {
      final double t = index / sampleRate;
      final double yip1 = math.exp(-math.pow((t - 0.04) / 0.022, 2).toDouble());
      final double yip2 = math.exp(-math.pow((t - 0.11) / 0.028, 2).toDouble());
      final double yip3 = math.exp(-math.pow((t - 0.17) / 0.024, 2).toDouble());
      final double pitch = 620 + 95 * math.sin(t * 30) + 70 * math.exp(-t * 11);
      final double tone = math.sin(2 * math.pi * pitch * t);
      final double softHarmonic = 0.22 * math.sin(2 * math.pi * (pitch * 2.1) * t);
      final double grit = (random.nextDouble() * 2 - 1) * 0.04;
      final double envelope = math.min(1.0, t / 0.012) * math.exp(-t * 10.5);
      return (tone * 0.52 + softHarmonic + grit) * (yip1 + (yip2 * 0.78) + (yip3 * 0.48)) * envelope;
    }

    for (int i = 0; i < sampleCount; i++) {
      final double value = sampleAt(i).clamp(-1.0, 1.0);
      pcm.setInt16(i * 2, (value * 32767).round(), Endian.little);
    }

    final int dataLength = pcm.lengthInBytes;
    final BytesBuilder builder = BytesBuilder(copy: false)
      ..add(_ascii('RIFF'))
      ..add(_u32(36 + dataLength))
      ..add(_ascii('WAVE'))
      ..add(_ascii('fmt '))
      ..add(_u32(16))
      ..add(_u16(1))
      ..add(_u16(1))
      ..add(_u32(sampleRate))
      ..add(_u32(sampleRate * 2))
      ..add(_u16(2))
      ..add(_u16(16))
      ..add(_ascii('data'))
      ..add(_u32(dataLength))
      ..add(pcm.buffer.asUint8List());
    return builder.toBytes();
  }

  Uint8List _ascii(String value) => Uint8List.fromList(utf8.encode(value));

  Uint8List _u32(int value) {
    final ByteData data = ByteData(4)..setUint32(0, value, Endian.little);
    return data.buffer.asUint8List();
  }

  Uint8List _u16(int value) {
    final ByteData data = ByteData(2)..setUint16(0, value, Endian.little);
    return data.buffer.asUint8List();
  }

  Widget _halo(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _PawField extends StatelessWidget {
  const _PawField({required this.progress});

  final double progress;

  static const List<_PawParticle> _particles = <_PawParticle>[
    _PawParticle(x: 0.06, y: 0.10, size: 18, angle: -0.35, delay: 0.00, duration: 0.28),
    _PawParticle(x: 0.22, y: 0.14, size: 16, angle: 0.18, delay: 0.03, duration: 0.30),
    _PawParticle(x: 0.44, y: 0.08, size: 14, angle: -0.22, delay: 0.06, duration: 0.32),
    _PawParticle(x: 0.68, y: 0.12, size: 18, angle: 0.25, delay: 0.09, duration: 0.28),
    _PawParticle(x: 0.84, y: 0.09, size: 15, angle: -0.18, delay: 0.12, duration: 0.30),
    _PawParticle(x: 0.12, y: 0.26, size: 17, angle: 0.30, delay: 0.05, duration: 0.30),
    _PawParticle(x: 0.31, y: 0.22, size: 13, angle: -0.12, delay: 0.10, duration: 0.28),
    _PawParticle(x: 0.52, y: 0.20, size: 18, angle: 0.11, delay: 0.14, duration: 0.32),
    _PawParticle(x: 0.75, y: 0.25, size: 16, angle: -0.32, delay: 0.18, duration: 0.30),
    _PawParticle(x: 0.90, y: 0.23, size: 14, angle: 0.24, delay: 0.22, duration: 0.26),
    _PawParticle(x: 0.04, y: 0.42, size: 15, angle: 0.28, delay: 0.11, duration: 0.28),
    _PawParticle(x: 0.20, y: 0.39, size: 18, angle: -0.18, delay: 0.15, duration: 0.32),
    _PawParticle(x: 0.39, y: 0.44, size: 13, angle: 0.22, delay: 0.19, duration: 0.26),
    _PawParticle(x: 0.58, y: 0.37, size: 17, angle: -0.30, delay: 0.21, duration: 0.28),
    _PawParticle(x: 0.78, y: 0.41, size: 15, angle: 0.14, delay: 0.24, duration: 0.30),
    _PawParticle(x: 0.94, y: 0.38, size: 18, angle: -0.24, delay: 0.26, duration: 0.26),
    _PawParticle(x: 0.10, y: 0.57, size: 14, angle: -0.18, delay: 0.20, duration: 0.30),
    _PawParticle(x: 0.28, y: 0.59, size: 18, angle: 0.30, delay: 0.24, duration: 0.28),
    _PawParticle(x: 0.48, y: 0.54, size: 16, angle: -0.14, delay: 0.28, duration: 0.30),
    _PawParticle(x: 0.66, y: 0.58, size: 15, angle: 0.17, delay: 0.31, duration: 0.26),
    _PawParticle(x: 0.83, y: 0.55, size: 18, angle: -0.20, delay: 0.34, duration: 0.28),
    _PawParticle(x: 0.16, y: 0.76, size: 16, angle: 0.16, delay: 0.28, duration: 0.28),
    _PawParticle(x: 0.36, y: 0.74, size: 14, angle: -0.31, delay: 0.32, duration: 0.26),
    _PawParticle(x: 0.56, y: 0.79, size: 18, angle: 0.22, delay: 0.36, duration: 0.30),
    _PawParticle(x: 0.74, y: 0.77, size: 15, angle: -0.13, delay: 0.40, duration: 0.28),
    _PawParticle(x: 0.90, y: 0.82, size: 13, angle: 0.18, delay: 0.44, duration: 0.26),
  ];

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final List<Color> pawColors = <Color>[
      colors.primaryContainer,
      colors.secondaryContainer,
      colors.tertiaryContainer,
      colors.primary.withValues(alpha: dark ? 0.88 : 0.72),
    ];
    return Stack(
      children: _particles.asMap().entries.map((MapEntry<int, _PawParticle> entry) {
        final int index = entry.key;
        final _PawParticle particle = entry.value;
        final double fadeIn = (progress - particle.delay) / 0.12;
        final double fadeOut = (progress - (particle.delay + particle.duration)) / 0.18;
        final double visible = (fadeIn.clamp(0.0, 1.0) - fadeOut.clamp(0.0, 1.0)).clamp(0.0, 1.0);
        return Positioned(
          left: size.width * particle.x,
          top: size.height * particle.y,
          child: Opacity(
            opacity: visible * 0.82,
            child: Transform.rotate(
              angle: particle.angle + math.sin((progress + particle.delay) * math.pi * 2) * 0.05,
              child: Icon(
                Icons.pets_rounded,
                size: particle.size,
                color: pawColors[index % pawColors.length].withValues(alpha: dark ? 0.92 : 0.82),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PawProgressBar extends StatelessWidget {
  const _PawProgressBar({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(10, (int index) {
              final double segment = (progress - 0.68) / 0.32;
              final bool active = segment >= (index / 10);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 150),
                  scale: active ? 1.18 : 0.92,
                  child: Icon(
                    Icons.pets_rounded,
                    size: 18,
                    color: active ? activeColor : inactiveColor,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Container(
            width: 180,
            height: 4,
            decoration: BoxDecoration(
              color: inactiveColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: ((progress - 0.68) / 0.32).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
