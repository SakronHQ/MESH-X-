import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';

class MeshRouteSimulationScreen extends StatefulWidget {
  const MeshRouteSimulationScreen({super.key});

  @override
  State<MeshRouteSimulationScreen> createState() =>
      _MeshRouteSimulationScreenState();
}

class _MeshRouteSimulationScreenState extends State<MeshRouteSimulationScreen>
    with SingleTickerProviderStateMixin {
  static const _route = [0, 1, 2, 3, 2, 1, 0];
  static const _nodes = [
    ('A', 'Sender', 'Origin node'),
    ('B', 'Relay node', 'Hop 1'),
    ('C', 'Relay node', 'Hop 2'),
    ('D', 'Receiver', 'Destination'),
  ];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleSimulation() {
    HapticFeedback.selectionClick();
    if (_controller.isAnimating) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
    setState(() {});
  }

  void _restartSimulation() {
    HapticFeedback.selectionClick();
    _controller
      ..reset()
      ..repeat();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _controller.isAnimating;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Mesh Simulation')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Text(
              'See how a message travels when two nodes are out of direct range.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'PACKET ROUTE',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Text(
                          'DEMO',
                          style: TextStyle(
                            color: AppColors.warning,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.message_rounded,
                            size: 16, color: AppColors.accent),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '“Meet at the checkpoint”',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => _buildRouteBoard(context),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _toggleSimulation,
                          icon: Icon(
                            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            isPlaying ? 'Pause' : 'Play simulation',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: const Color(0xFF041017),
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        tooltip: 'Restart simulation',
                        onPressed: _restartSimulation,
                        icon: const Icon(Icons.replay_rounded),
                        style: IconButton.styleFrom(
                          foregroundColor: AppColors.accent,
                          backgroundColor: AppColors.surfaceHighlight,
                          minimumSize: const Size(48, 48),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 17, color: AppColors.textMuted),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This is a visual demo. It does not send messages or connect to real mesh nodes.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteBoard(BuildContext context) {
    const nodeCenters = [38.0, 148.0, 258.0, 368.0];
    final progress = _controller.value;
    final step = (progress * 6).floor().clamp(0, 5).toInt();
    final segmentProgress = Curves.easeInOut.transform(progress * 6 - step);
    final from = _route[step];
    final to = _route[step + 1];
    final packetTop = lerpDouble(
      nodeCenters[from] - 7,
      nodeCenters[to] - 7,
      segmentProgress,
    )!;
    final isReturning = step >= 3;
    final started = _controller.isAnimating || progress > 0;
    final status = !started
        ? 'Ready · A → D → A'
        : 'Sending · ${_nodes[from].$1} → ${_nodes[to].$1}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Row(
            children: [
              Icon(
                isReturning ? Icons.north_rounded : Icons.south_rounded,
                color: isReturning ? AppColors.warning : AppColors.accent,
                size: 16,
              ),
              const SizedBox(width: 7),
              Text(
                status,
                style: TextStyle(
                  color: isReturning ? AppColors.warning : AppColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                started ? '${step + 1} / 6 HOPS' : '6 HOPS',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 406,
          child: LayoutBuilder(
            builder: (context, _) {
              final reducedMotion = MediaQuery.of(context).disableAnimations;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 22,
                    top: nodeCenters.first,
                    bottom: 406 - nodeCenters.last,
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  for (var i = 0; i < _nodes.length; i++)
                    Positioned(
                      top: nodeCenters[i] - 29,
                      left: 0,
                      right: 0,
                      height: 58,
                      child: _buildNodeCard(i, from, to),
                    ),
                  if (started && !reducedMotion)
                    Positioned(
                      left: 15,
                      top: nodeCenters.first - 7,
                      child: Transform.translate(
                        offset: Offset(0, packetTop - (nodeCenters.first - 7)),
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.7),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  for (var i = 0; i < 3; i++)
                    Positioned(
                      top: nodeCenters[i] + 42,
                      left: 70,
                      right: 8,
                      child: Text(
                        'HOP ${i + 1}  ·  ${i < 2 ? 'RELAY' : 'DELIVERY'}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNodeCard(int index, int from, int to) {
    final node = _nodes[index];
    final isCurrent = index == from || index == to;
    final isEndpoint = index == 0 || index == 3;
    final accent = isEndpoint ? AppColors.accent : AppColors.warning;

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isCurrent ? 0.2 : 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: accent.withValues(alpha: isCurrent ? 0.9 : 0.4),
              width: isCurrent ? 1.5 : 1,
            ),
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.16),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              node.$1,
              style: TextStyle(
                color: isCurrent ? accent : AppColors.textMuted,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isCurrent ? AppColors.surfaceHighlight : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrent ? accent.withValues(alpha: 0.38) : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Node ${node.$1}  ·  ${node.$2}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isCurrent ? AppColors.textPrimary : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        node.$3,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isCurrent ? Icons.radio_button_checked_rounded : Icons.circle_outlined,
                  color: isCurrent ? accent : AppColors.textMuted,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
