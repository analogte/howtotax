import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Input field สำหรับกรอกจำนวนเงิน
/// ออกแบบให้ใช้งานง่าย ปุ่มใหญ่ สำหรับทุกวัย
class MoneyInputField extends StatefulWidget {
  final String label;
  final String? hint;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final Color? accentColor;
  final String? helpText;
  final IconData? icon;
  final bool showSlider;
  final double sliderStep;

  const MoneyInputField({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 10000000,
    this.accentColor,
    this.helpText,
    this.icon,
    this.showSlider = true,
    this.sliderStep = 10000,
  });

  @override
  State<MoneyInputField> createState() => _MoneyInputFieldState();
}

class _MoneyInputFieldState extends State<MoneyInputField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.value > 0 ? Formatters.currency(widget.value) : '',
    );
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(MoneyInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing && oldWidget.value != widget.value) {
      _controller.text =
          widget.value > 0 ? Formatters.currency(widget.value) : '';
    }
  }

  void _onFocusChange() {
    setState(() {
      _isEditing = _focusNode.hasFocus;
    });

    if (!_focusNode.hasFocus) {
      // Format value when losing focus
      _controller.text =
          widget.value > 0 ? Formatters.currency(widget.value) : '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final value = Formatters.parseCurrency(text);
    if (value >= widget.min && value <= widget.max) {
      widget.onChanged(value);
    }
  }

  void _onSliderChanged(double value) {
    // Round to step
    final rounded = (value / widget.sliderStep).round() * widget.sliderStep;
    widget.onChanged(rounded.clamp(widget.min, widget.max));
    _controller.text = Formatters.currency(rounded);
  }

  void _incrementValue(double amount) {
    final newValue = (widget.value + amount).clamp(widget.min, widget.max);
    widget.onChanged(newValue);
    _controller.text = Formatters.currency(newValue);
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.accentColor ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label row
          Row(
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  color: accentColor,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  widget.label,
                  style: AppTypography.heading3.copyWith(
                    color: accentColor,
                  ),
                ),
              ),
              if (widget.helpText != null)
                Tooltip(
                  message: widget.helpText!,
                  child: Icon(
                    Icons.help_outline,
                    color: AppColors.textHint,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Input field
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: AppTypography.numberLarge.copyWith(
              color: accentColor,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              _ThousandsSeparatorInputFormatter(),
            ],
            decoration: InputDecoration(
              hintText: widget.hint ?? '0',
              hintStyle: AppTypography.numberLarge.copyWith(
                color: AppColors.textHint,
              ),
              suffixText: 'บาท',
              suffixStyle: AppTypography.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              filled: true,
              fillColor: accentColor.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide(
                  color: accentColor,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
            ),
            onChanged: _onTextChanged,
          ),

          // Quick adjust buttons
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _QuickButton(
                label: '-1 แสน',
                onPressed: () => _incrementValue(-100000),
                color: accentColor,
              ),
              const SizedBox(width: AppSpacing.sm),
              _QuickButton(
                label: '-1 หมื่น',
                onPressed: () => _incrementValue(-10000),
                color: accentColor,
              ),
              const SizedBox(width: AppSpacing.sm),
              _QuickButton(
                label: '+1 หมื่น',
                onPressed: () => _incrementValue(10000),
                color: accentColor,
                filled: true,
              ),
              const SizedBox(width: AppSpacing.sm),
              _QuickButton(
                label: '+1 แสน',
                onPressed: () => _incrementValue(100000),
                color: accentColor,
                filled: true,
              ),
            ],
          ),

          // Slider
          if (widget.showSlider) ...[
            const SizedBox(height: AppSpacing.lg),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: accentColor,
                inactiveTrackColor: accentColor.withOpacity(0.2),
                thumbColor: accentColor,
                overlayColor: accentColor.withOpacity(0.1),
                trackHeight: 8,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 14,
                ),
              ),
              child: Slider(
                value: widget.value.clamp(widget.min, widget.max),
                min: widget.min,
                max: widget.max,
                onChanged: _onSliderChanged,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    Formatters.currencyCompact(widget.min),
                    style: AppTypography.bodySmall,
                  ),
                  Text(
                    Formatters.currencyCompact(widget.max),
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Quick adjustment button
class _QuickButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final bool filled;

  const _QuickButton({
    required this.label,
    required this.onPressed,
    required this.color,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? color : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: color,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: filled ? Colors.white : color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Input formatter for thousands separator
class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final digits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    final number = int.tryParse(digits) ?? 0;
    final formatted = NumberFormat('#,###', 'en_US').format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
