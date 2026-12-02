import 'package:flutter/material.dart';

class ChargingProgressBar extends StatefulWidget {
  final int soc;
  final bool isCharging;
  final int lowThreshold;
  final int fullThreshold;

  /// `false`, коли BLE-зв'язок зі станцією втрачено — показуємо [soc] як
  /// останнє відоме значення, але оранжевим, щоб було видно, що дані вже
  /// не живі, і зупиняємо анімацію "зарядки" (вона теж про живі дані).
  final bool isConnected;

  const ChargingProgressBar({
    super.key,
    required this.soc,
    required this.isCharging,
    required this.lowThreshold,
    required this.fullThreshold,
    this.isConnected = true,
  });

  @override
  State<ChargingProgressBar> createState() => _ChargingProgressBarState();
}

class _ChargingProgressBarState extends State<ChargingProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (_shouldAnimate) _waveController.repeat();
  }

  bool get _shouldAnimate => widget.isCharging && widget.isConnected;

  @override
  void didUpdateWidget(covariant ChargingProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_shouldAnimate && !_waveController.isAnimating) {
      _waveController.repeat();
    } else if (!_shouldAnimate && _waveController.isAnimating) {
      _waveController.stop();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  Color _getBarColor() {
    if (!widget.isConnected) return Colors.orange;
    if (widget.isCharging) return Colors.amber;
    if (widget.soc <= widget.lowThreshold) return Colors.redAccent;
    if (widget.soc >= widget.fullThreshold) return Colors.greenAccent;
    return Colors.blueAccent;
  }

  @override
  Widget build(BuildContext context) {
    final double progress = (widget.soc.clamp(0, 100)) / 100.0;
    final Color baseColor = _getBarColor();

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 14,
        width: double.infinity,
        color: Colors.grey.shade800,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double fillWidth = constraints.maxWidth * progress;

            return Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: fillWidth,
                  height: double.infinity,
                  color: baseColor,
                ),
                if (_shouldAnimate && fillWidth > 0)
                  ClipRRect(
                    key: const Key('charging_wave'),
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: fillWidth,
                      height: double.infinity,
                      child: Stack(
                        children: [
                          AnimatedBuilder(
                            animation: _waveController,
                            builder: (context, child) {
                              final double wavePos =
                                  (_waveController.value * (fillWidth + 60)) -
                                      30;

                              return Positioned(
                                left: wavePos,
                                top: 0,
                                bottom: 0,
                                width: 40,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: 0.0),
                                        Colors.white.withValues(alpha: 0.6),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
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
}
