import 'package:flutter/material.dart';
import '../models/tax_bracket.dart';
import '../theme/app_theme.dart';

/// Tax bracket staircase chart visualization
/// Replaces the D3.js visualization from the React app
class TaxBracketChart extends StatelessWidget {
  final double netIncome;
  final double income;
  final double expense;
  final double allowance;
  final double tax;
  final bool showBrackets;
  final bool animate;

  const TaxBracketChart({
    super.key,
    required this.netIncome,
    required this.income,
    required this.expense,
    required this.allowance,
    required this.tax,
    this.showBrackets = true,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: TaxBracketPainter(
            netIncome: netIncome,
            income: income,
            expense: expense,
            allowance: allowance,
            tax: tax,
            showBrackets: showBrackets,
          ),
        );
      },
    );
  }
}

/// Custom painter for the tax bracket visualization
class TaxBracketPainter extends CustomPainter {
  final double netIncome;
  final double income;
  final double expense;
  final double allowance;
  final double tax;
  final bool showBrackets;

  TaxBracketPainter({
    required this.netIncome,
    required this.income,
    required this.expense,
    required this.allowance,
    required this.tax,
    required this.showBrackets,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = EdgeInsets.only(left: 60, right: 16, top: 16, bottom: 48);
    final chartWidth = size.width - padding.left - padding.right;
    final chartHeight = size.height - padding.top - padding.bottom;

    // Scale for income (Y-axis)
    final maxScale = income > 0 ? income * 1.4 : 600000;
    double scaleY(double value) => (value / maxScale) * chartHeight;

    // Scale for tax rate (X-axis)
    double scaleX(double rate) => rate * chartWidth;

    canvas.save();
    canvas.translate(padding.left, size.height - padding.bottom);
    canvas.scale(1, -1); // Flip Y-axis

    // Draw tax bracket stairs (background)
    if (showBrackets) {
      _drawTaxBrackets(canvas, scaleX, scaleY, chartWidth, chartHeight);
    }

    // Draw income breakdown bars
    _drawIncomeBar(canvas, scaleY, chartWidth);

    // Draw tax area (filled portion in brackets)
    if (showBrackets && netIncome > 0) {
      _drawTaxArea(canvas, scaleX, scaleY);
    }

    canvas.restore();

    // Draw axes
    _drawAxes(canvas, size, padding, scaleY, scaleX);
  }

  void _drawTaxBrackets(Canvas canvas, double Function(double) scaleX,
      double Function(double) scaleY, double chartWidth, double chartHeight) {
    final bracketPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.tax.withValues(alpha: 0.3);

    final bracketFillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.tax.withValues(alpha: 0.08);

    for (final bracket in thaiTaxBrackets) {
      final x = scaleX(bracket.taxRate);
      final y1 = scaleY(bracket.minNetIncome);
      final y2 = scaleY(bracket.maxNetIncome.clamp(0, 6000000));

      // Draw bracket rectangle
      final rect = Rect.fromLTRB(0, y1, x, y2);
      canvas.drawRect(rect, bracketFillPaint);
      canvas.drawRect(rect, bracketPaint);
    }

    // Draw staircase path
    final stairPath = Path();
    stairPath.moveTo(0, 0);
    for (final bracket in thaiTaxBrackets) {
      stairPath.lineTo(scaleX(bracket.taxRate), scaleY(bracket.minNetIncome));
      stairPath.lineTo(scaleX(bracket.taxRate), scaleY(bracket.maxNetIncome.clamp(0, 6000000)));
    }

    final stairPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = AppColors.tax;

    canvas.drawPath(stairPath, stairPaint);
  }

  void _drawIncomeBar(
      Canvas canvas, double Function(double) scaleY, double chartWidth) {
    final barWidth = chartWidth * 0.4;
    final barX = chartWidth * 0.5;

    // Draw allowance (green)
    if (allowance > 0) {
      final allowancePaint = Paint()
        ..style = PaintingStyle.fill
        ..color = AppColors.allowance;

      final allowanceRect = Rect.fromLTWH(
        barX,
        scaleY(netIncome),
        barWidth,
        scaleY(allowance),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(allowanceRect, Radius.circular(4)),
        allowancePaint,
      );
    }

    // Draw expense (blue)
    if (expense > 0) {
      final expensePaint = Paint()
        ..style = PaintingStyle.fill
        ..color = AppColors.expense;

      final expenseRect = Rect.fromLTWH(
        barX,
        scaleY(netIncome + allowance),
        barWidth,
        scaleY(expense),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(expenseRect, Radius.circular(4)),
        expensePaint,
      );
    }

    // Draw net income area (outline)
    final netIncomePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.income;

    final netIncomeRect = Rect.fromLTWH(
      barX,
      0,
      barWidth,
      scaleY(netIncome),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(netIncomeRect, Radius.circular(4)),
      netIncomePaint,
    );
  }

  void _drawTaxArea(Canvas canvas, double Function(double) scaleX,
      double Function(double) scaleY) {
    final taxPath = Path();
    taxPath.moveTo(0, 0);

    double remainingIncome = netIncome;
    for (final bracket in thaiTaxBrackets) {
      if (remainingIncome <= 0) break;

      final bracketRange = bracket.maxNetIncome - bracket.minNetIncome;
      final incomeInBracket = remainingIncome.clamp(0.0, bracketRange);

      taxPath.lineTo(scaleX(bracket.taxRate), scaleY(bracket.minNetIncome));
      taxPath.lineTo(
          scaleX(bracket.taxRate), scaleY(bracket.minNetIncome + incomeInBracket));

      remainingIncome -= bracketRange;
    }

    taxPath.lineTo(0, scaleY(netIncome));
    taxPath.close();

    final taxFillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.tax.withValues(alpha: 0.6);

    canvas.drawPath(taxPath, taxFillPaint);
  }

  void _drawAxes(Canvas canvas, Size size, EdgeInsets padding,
      double Function(double) scaleY, double Function(double) scaleX) {
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Y-axis labels (income)
    final yLabels = [0, 150000, 300000, 500000];
    for (final value in yLabels) {
      final y = size.height - padding.bottom - scaleY(value.toDouble());
      textPainter.text = TextSpan(
        text: _formatNumber(value),
        style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(padding.left - textPainter.width - 8, y - 6));
    }

    // X-axis labels (tax rate)
    if (showBrackets) {
      final xLabels = [0, 0.1, 0.2, 0.3];
      for (final rate in xLabels) {
        final x = padding.left + scaleX(rate.toDouble());
        textPainter.text = TextSpan(
          text: '${(rate * 100).toInt()}%',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
        );
        textPainter.layout();
        textPainter.paint(
            canvas, Offset(x - textPainter.width / 2, size.height - padding.bottom + 8));
      }
    }

    // Axis titles
    textPainter.text = TextSpan(
      text: 'เงินได้ →',
      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
    );
    textPainter.layout();
    canvas.save();
    canvas.translate(20, size.height / 2 + textPainter.width / 2);
    canvas.rotate(-3.14159 / 2);
    textPainter.paint(canvas, Offset.zero);
    canvas.restore();

    if (showBrackets) {
      textPainter.text = TextSpan(
        text: 'อัตราภาษี →',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(size.width / 2 - textPainter.width / 2, size.height - 16),
      );
    }
  }

  String _formatNumber(int value) {
    if (value >= 1000000) {
      return '${value ~/ 1000000}M';
    } else if (value >= 1000) {
      return '${value ~/ 1000}K';
    }
    return value.toString();
  }

  @override
  bool shouldRepaint(covariant TaxBracketPainter oldDelegate) {
    return oldDelegate.netIncome != netIncome ||
        oldDelegate.income != income ||
        oldDelegate.expense != expense ||
        oldDelegate.allowance != allowance ||
        oldDelegate.tax != tax ||
        oldDelegate.showBrackets != showBrackets;
  }
}
