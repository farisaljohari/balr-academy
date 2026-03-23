import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class SelectPositionsStep extends StatefulWidget {
  /// Currently selected position code (e.g. "ST"), or null.
  final String? selectedPosition;

  /// Called whenever the selection changes. Passes the code or null if cleared.
  final ValueChanged<String?> onChanged;

  const SelectPositionsStep({
    super.key,
    required this.selectedPosition,
    required this.onChanged,
  });

  @override
  State<SelectPositionsStep> createState() => _SelectPositionsStepState();
}

class _SelectPositionsStepState extends State<SelectPositionsStep> {
  String? _selected;

  /// Normalized pitch coordinates for each position.
  final Map<String, Offset> positionMap = const {
    'ST': Offset(0.5, 0.15),
    'LW': Offset(0.2, 0.35),
    'CAM': Offset(0.5, 0.35),
    'RW': Offset(0.8, 0.35),
    'CM': Offset(0.35, 0.5),
    'DM': Offset(0.65, 0.5),
    'LB': Offset(0.15, 0.65),
    'CB1': Offset(0.35, 0.7),
    'CB2': Offset(0.65, 0.7),
    'RB': Offset(0.85, 0.65),
    'GK': Offset(0.5, 0.88),
  };

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedPosition;
  }

  @override
  void didUpdateWidget(covariant SelectPositionsStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep in sync with external state (e.g., when BLoC updates from elsewhere)
    if (oldWidget.selectedPosition != widget.selectedPosition) {
      _selected = widget.selectedPosition;
    }
  }

  void _toggleSelection(String pos) {
    setState(() {
      if (_selected == pos) {
        _selected = null; // allow deselect
      } else {
        _selected = pos;
      }
    });
    widget.onChanged(_selected);
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(24);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'SELECT YOUR POSITION',
            style: TextStyle(
              color: AppColors.whiteColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        AspectRatio(
          aspectRatio: 9 / 10,
          child: ClipRRect(
            borderRadius: borderRadius,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final fieldWidth = constraints.maxWidth;
                final fieldHeight = constraints.maxHeight;

                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.whiteColor, width: 2),
                        borderRadius: borderRadius,
                      ),
                      child: CustomPaint(
                        painter: FieldPainter(),
                        size: Size.infinite,
                      ),
                    ),
                    ...positionMap.entries.map((entry) {
                      final pos = entry.key;
                      final offset = entry.value;

                      final isSelected = _selected == pos;
                      final left = offset.dx * fieldWidth - 20;
                      final top = offset.dy * fieldHeight - 20;

                      return Positioned(
                        left: left,
                        top: top,
                        child: GestureDetector(
                          onTap: () => _toggleSelection(pos),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Label (drop numeric suffix so CB1/CB2 -> CB)
                              Container(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  pos.replaceAll(RegExp(r'\d'), ''),
                                  style: const TextStyle(
                                    color: AppColors.whiteColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              // Shirt icon button
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? AppColors.goldGradientHorizontal
                                      : null,
                                  color: isSelected
                                      ? null
                                      : AppColors.whiteColor.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.goldMiddle
                                        : AppColors.whiteColor.withOpacity(0.4),
                                    width: 1.5,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.goldMiddle.withOpacity(0.35),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: const Center(
                                  child: Text('👕', style: TextStyle(fontSize: 20)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class FieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.whiteColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Midfield horizontal line
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );

    // Center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      35,
      paint,
    );

    // Penalty area (top)
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.25, 0, size.width * 0.5, 60),
      paint,
    );

    // Penalty area (bottom)
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.25, size.height - 60, size.width * 0.5, 60),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
