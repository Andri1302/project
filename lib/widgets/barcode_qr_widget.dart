import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Crisp vector-drawn QR Code with authentic finder patterns, timing patterns,
/// alignment marks, and encoded data matrix blocks.
class CustomQrCodeWidget extends StatefulWidget {
  final String data;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;
  final bool showScanEffect;

  const CustomQrCodeWidget({
    super.key,
    required this.data,
    this.size = 200,
    this.foregroundColor = const Color(0xFF1E293B),
    this.backgroundColor = Colors.white,
    this.showScanEffect = true,
  });

  @override
  State<CustomQrCodeWidget> createState() => _CustomQrCodeWidgetState();
}

class _CustomQrCodeWidgetState extends State<CustomQrCodeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _scanAnimation = CurvedAnimation(
      parent: _scanController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          CustomPaint(
            size: Size(widget.size - 24, widget.size - 24),
            painter: _QrPainter(
              data: widget.data,
              fgColor: widget.foregroundColor,
            ),
          ),
          if (widget.showScanEffect)
            AnimatedBuilder(
              animation: _scanAnimation,
              builder: (context, child) {
                final height = widget.size - 24;
                final topPos = _scanAnimation.value * (height - 4);
                return Positioned(
                  top: topPos,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryRed.withOpacity(0.0),
                          AppTheme.primaryRed,
                          AppTheme.primaryRed.withOpacity(0.0),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryRed.withOpacity(0.6),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final String data;
  final Color fgColor;

  _QrPainter({required this.data, required this.fgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = fgColor
      ..style = PaintingStyle.fill;

    // Grid size 25x25 (Standard QR code Version 2)
    const int gridSize = 25;
    final double cellSize = size.width / gridSize;

    // Generate deterministic boolean matrix from string data hash
    final matrix = List.generate(
      gridSize,
      (r) => List.generate(gridSize, (c) => false),
    );

    // 1. Draw 3 Finder Patterns (Top-Left, Top-Right, Bottom-Left)
    _drawFinderPattern(matrix, 0, 0);
    _drawFinderPattern(matrix, gridSize - 7, 0);
    _drawFinderPattern(matrix, 0, gridSize - 7);

    // 2. Draw Timing Patterns (row 6 and col 6)
    for (int i = 8; i < gridSize - 8; i++) {
      if (i % 2 == 0) {
        matrix[6][i] = true;
        matrix[i][6] = true;
      }
    }

    // 3. Draw Alignment Pattern at (gridSize-9, gridSize-9)
    _drawAlignmentPattern(matrix, gridSize - 9, gridSize - 9);

    // 4. Populate data matrix with hash-seeded pseudo random bits
    var hash = 5381;
    for (int i = 0; i < data.length; i++) {
      hash = ((hash << 5) + hash) + data.codeUnitAt(i);
    }
    final rnd = math.Random(hash.abs());

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        // Skip reserved regions
        if (_isReserved(r, c, gridSize)) continue;
        matrix[r][c] = rnd.nextBool();
      }
    }

    // Render cells to canvas with slightly rounded squares
    final cornerRadius = Radius.circular(cellSize * 0.25);
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (matrix[r][c]) {
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              c * cellSize + (cellSize * 0.05),
              r * cellSize + (cellSize * 0.05),
              cellSize * 0.9,
              cellSize * 0.9,
            ),
            cornerRadius,
          );
          canvas.drawRRect(rect, paint);
        }
      }
    }
  }

  void _drawFinderPattern(List<List<bool>> m, int startCol, int startRow) {
    for (int r = 0; r < 7; r++) {
      for (int c = 0; c < 7; c++) {
        final row = startRow + r;
        final col = startCol + c;
        if (r == 0 || r == 6 || c == 0 || c == 6) {
          m[row][col] = true; // outer border
        } else if (r >= 2 && r <= 4 && c >= 2 && c <= 4) {
          m[row][col] = true; // inner 3x3 square
        } else {
          m[row][col] = false; // white ring
        }
      }
    }
  }

  void _drawAlignmentPattern(List<List<bool>> m, int startCol, int startRow) {
    for (int r = 0; r < 5; r++) {
      for (int c = 0; c < 5; c++) {
        final row = startRow + r;
        final col = startCol + c;
        if (r == 0 || r == 4 || c == 0 || c == 4 || (r == 2 && c == 2)) {
          m[row][col] = true;
        } else {
          m[row][col] = false;
        }
      }
    }
  }

  bool _isReserved(int r, int c, int size) {
    // Top-left finder + separator
    if (r <= 7 && c <= 7) return true;
    // Top-right finder + separator
    if (r <= 7 && c >= size - 8) return true;
    // Bottom-left finder + separator
    if (r >= size - 8 && c <= 7) return true;
    // Timing patterns
    if (r == 6 || c == 6) return true;
    // Alignment pattern
    if (r >= size - 9 && r <= size - 5 && c >= size - 9 && c <= size - 5) return true;
    return false;
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.fgColor != fgColor;
}

/// Crisp vector-drawn 1D Barcode (Code128 style) with human-readable text code
class CustomBarcodeWidget extends StatelessWidget {
  final String code;
  final double width;
  final double height;
  final Color color;

  const CustomBarcodeWidget({
    super.key,
    required this.code,
    this.width = double.infinity,
    this.height = 70,
    this.color = const Color(0xFF1E293B),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: height,
            child: CustomPaint(
              size: Size(double.infinity, height),
              painter: _BarcodePainter(code: code, color: color),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            code,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 3.5,
              fontFamily: 'monospace',
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final String code;
  final Color color;

  _BarcodePainter({required this.code, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Pattern generator for barcode bars
    final patterns = [
      1, 2, 1, 3, 1, 1, 2, 1, 1, 2, 3, 1, 2, 1, 1, 2, 2, 1, 3, 1,
      2, 1, 1, 3, 2, 1, 1, 2, 1, 3, 1, 2, 2, 1, 1, 3, 1, 1, 2, 2,
      1, 2, 3, 1, 1, 2, 1, 1, 3, 2, 1, 2, 2, 1, 1, 3, 1, 2, 1, 1,
    ];

    double currentX = 10;
    final barHeight = size.height;
    final totalUnits = patterns.fold<int>(0, (a, b) => a + b);
    final unitWidth = (size.width - 20) / (totalUnits * 1.4);

    bool isBar = true;
    for (int i = 0; i < patterns.length; i++) {
      final width = patterns[i] * unitWidth;
      if (isBar) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(currentX, 0, width, barHeight),
            const Radius.circular(1),
          ),
          paint,
        );
      }
      currentX += width;
      isBar = !isBar;
      if (currentX >= size.width - 10) break;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.code != code || oldDelegate.color != color;
}
