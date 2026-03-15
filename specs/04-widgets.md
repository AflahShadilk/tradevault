# TradeVault — Widget Library (Section 8)

All widgets live in `lib/presentation/widgets/`. Every widget is `const`-constructible, `StatelessWidget` by default, and named after what it **is** — not what it does internally.

**Naming rule**: No method or helper inside a widget class may be prefixed with `_build`, `_show`, `_render`, or `_make`. Name them for what they produce: `profitChip()`, `headerRow()`, `emptyState()`, etc.

---

### 8.1 GlassCard

```dart
/// A frosted-glass surface card with optional neon border accent.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? accentBorderColor;
  final double borderRadius;
  final List<BoxShadow>? shadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.accentBorderColor,
    this.borderRadius = 16,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: accentBorderColor ?? AppColors.borderSubtle,
          width: accentBorderColor != null ? 1.5 : 1.0,
        ),
        boxShadow: shadow ?? AppShadows.cardLow,
      ),
      child: child,
    );
  }
}
```

---

### 8.2 MetricBox

```dart
/// A KPI tile: label on top, large metric value below, optional trend indicator.
class MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final TrendDirection? trend;
  final String? subtext;

  const MetricBox({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
    this.trend,
    this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelM.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(value, style: AppTypography.displayL.copyWith(color: valueColor)),
              if (trend != null) ...[
                const SizedBox(width: 8),
                trendIndicator(),
              ],
            ],
          ),
          if (subtext != null) ...[
            const SizedBox(height: 4),
            Text(subtext!, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }

  Widget trendIndicator() {
    final isUp = trend == TrendDirection.up;
    return Icon(
      isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
      color: isUp ? AppColors.profitGreen : AppColors.lossRed,
      size: 18,
    );
  }
}

enum TrendDirection { up, down }
```

---

### 8.3 ProfitChip

```dart
/// A compact colour-coded chip that shows a profit or loss figure.
class ProfitChip extends StatelessWidget {
  final double amount;
  final String currencySymbol;

  const ProfitChip({
    super.key,
    required this.amount,
    this.currencySymbol = '\$',
  });

  bool get _isProfit => amount >= 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _isProfit ? AppColors.profitGreenMuted : AppColors.lossRedMuted,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: (_isProfit ? AppColors.profitGreen : AppColors.lossRed).withOpacity(0.3),
        ),
      ),
      child: Text(
        '${_isProfit ? '+' : ''}$currencySymbol${amount.toStringAsFixed(2)}',
        style: AppTypography.monoMedium.copyWith(
          color: _isProfit ? AppColors.profitGreen : AppColors.lossRed,
        ),
      ),
    );
  }
}
```

---

### 8.4 TradeDirectionBadge

```dart
/// Displays a trade direction (BUY/SELL) as a colour-coded pill badge.
class TradeDirectionBadge extends StatelessWidget {
  final TradeDirection direction;

  const TradeDirectionBadge({super.key, required this.direction});

  bool get _isBuy => direction == TradeDirection.buy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _isBuy
            ? AppColors.accentBlue.withOpacity(0.15)
            : AppColors.lossRed.withOpacity(0.15),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 11,
            color: _isBuy ? AppColors.accentBlue : AppColors.lossRed,
          ),
          const SizedBox(width: 4),
          Text(
            _isBuy ? 'BUY' : 'SELL',
            style: AppTypography.labelM.copyWith(
              color: _isBuy ? AppColors.accentBlue : AppColors.lossRed,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
```

---

### 8.5 PrimaryButton

```dart
/// The primary action button. Press animates a 0.95x scale for tactile feedback.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isDisabled;
  final IconData? leadingIcon;
  final double? width;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.isDisabled = false,
    this.leadingIcon,
    this.width,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.springCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void handleTap() {
    if (widget.isLoading || widget.isDisabled) return;
    _controller.forward().then((_) {
      _controller.reverse();
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          width: widget.width,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: widget.isDisabled ? AppColors.accentBlueMuted : AppColors.accentBlue,
            borderRadius: BorderRadius.circular(12),
            boxShadow: widget.isDisabled ? null : AppShadows.neonBlue,
          ),
          child: Row(
            mainAxisSize: widget.width != null ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textPrimary),
                )
              else ...[
                if (widget.leadingIcon != null) ...[
                  Icon(widget.leadingIcon, size: 18, color: AppColors.textPrimary),
                  const SizedBox(width: 8),
                ],
                Text(widget.label, style: AppTypography.headingS.copyWith(color: AppColors.textPrimary)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### 8.6 GhostButton

```dart
/// A borderline button for secondary and destructive actions.
class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? borderColor;
  final Color? labelColor;
  final IconData? leadingIcon;

  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.borderColor,
    this.labelColor,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBorder = borderColor ?? AppColors.borderSubtle;
    final resolvedLabel = labelColor ?? AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: resolvedBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 16, color: resolvedLabel),
              const SizedBox(width: 6),
            ],
            Text(label, style: AppTypography.headingS.copyWith(color: resolvedLabel)),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.7 AppDatePicker

```dart
/// A tappable date field that opens a styled bottom-sheet calendar.
class AppDatePicker extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final String placeholder;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const AppDatePicker({
    super.key,
    required this.onDateSelected,
    this.selectedDate,
    this.placeholder = 'Select date',
    this.firstDate,
    this.lastDate,
  });

  String formattedDate() {
    if (selectedDate == null) return placeholder;
    return DateFormat('dd MMM yyyy').format(selectedDate!);
  }

  Future<void> openCalendar(BuildContext context) async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentBlue,
            surface: AppColors.backgroundSurface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (result != null) onDateSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openCalendar(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.backgroundElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text(
              formattedDate(),
              style: AppTypography.bodyM.copyWith(
                color: selectedDate != null ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.8 AppTimePicker

```dart
/// A tappable time field that opens a themed time picker dialog.
class AppTimePicker extends StatelessWidget {
  final TimeOfDay? selectedTime;
  final ValueChanged<TimeOfDay> onTimeSelected;
  final String placeholder;

  const AppTimePicker({
    super.key,
    required this.onTimeSelected,
    this.selectedTime,
    this.placeholder = 'Select time',
  });

  String formattedTime() {
    if (selectedTime == null) return placeholder;
    final hour = selectedTime!.hour.toString().padLeft(2, '0');
    final minute = selectedTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> openTimePicker(BuildContext context) async {
    final result = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentBlue,
            surface: AppColors.backgroundSurface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (result != null) onTimeSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openTimePicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.backgroundElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_outlined, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text(
              formattedTime(),
              style: AppTypography.mono.copyWith(
                color: selectedTime != null ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.9 AppTextField

```dart
/// A styled text field consistent with the app's dark surface language.
class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final IconData? trailingIcon;
  final bool obscureText;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.trailingIcon,
    this.obscureText = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelM.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          obscureText: obscureText,
          maxLines: maxLines,
          style: AppTypography.bodyL.copyWith(color: AppColors.textPrimary),
          cursorColor: AppColors.accentBlue,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.bodyM.copyWith(color: AppColors.textMuted),
            suffixIcon: trailingIcon != null
                ? Icon(trailingIcon, color: AppColors.textSecondary, size: 18)
                : null,
            filled: true,
            fillColor: AppColors.backgroundElevated,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderFocus, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.lossRed),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.lossRed, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          ),
        ),
      ],
    );
  }
}
```

---

### 8.10 TradeLogTile

```dart
/// A single row in the trade history list. Shows symbol, direction, time held, and P&L.
class TradeLogTile extends StatelessWidget {
  final Trade trade;
  final VoidCallback onTap;

  const TradeLogTile({super.key, required this.trade, required this.onTap});

  String holdingLabel() {
    final duration = trade.holdingDuration;
    if (duration.inDays > 0) return '${duration.inDays}d ${duration.inHours.remainder(24)}h';
    if (duration.inHours > 0) return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    return '${duration.inMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            symbolAvatar(),
            const SizedBox(width: 12),
            Expanded(child: tradeInfo()),
            ProfitChip(amount: trade.profit),
          ],
        ),
      ),
    );
  }

  Widget symbolAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      alignment: Alignment.center,
      child: Text(
        trade.symbol.length > 3 ? trade.symbol.substring(0, 3) : trade.symbol,
        style: AppTypography.labelM.copyWith(color: AppColors.textPrimary, letterSpacing: 0),
      ),
    );
  }

  Widget tradeInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(trade.symbol, style: AppTypography.headingS.copyWith(color: AppColors.textPrimary)),
            const SizedBox(width: 8),
            TradeDirectionBadge(direction: trade.direction),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Text(
              DateFormat('dd MMM · HH:mm').format(trade.openTime),
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(width: 8),
            Text(
              '· ${holdingLabel()}',
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
```

---

### 8.11 CsvDropZone

```dart
/// A dashed-border drop zone for MT5 CSV file imports.
class CsvDropZone extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDragging;

  const CsvDropZone({super.key, required this.onTap, this.isDragging = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.enterCurve,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          color: isDragging ? AppColors.accentBlue.withOpacity(0.08) : AppColors.backgroundSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDragging ? AppColors.accentBlue : AppColors.borderSubtle,
            width: isDragging ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(Icons.upload_file_outlined, size: 40,
                color: isDragging ? AppColors.accentBlue : AppColors.textSecondary),
            const SizedBox(height: 12),
            Text('Import MT5 Statement',
                style: AppTypography.headingM.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text('Tap to browse or drop your CSV file here',
                style: AppTypography.bodyM.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.12 EmotionSelector

```dart
/// A horizontally scrollable set of emotion chips for per-trade annotation.
class EmotionSelector extends StatelessWidget {
  final TradeEmotion? selected;
  final ValueChanged<TradeEmotion> onSelected;

  const EmotionSelector({super.key, required this.onSelected, this.selected});

  static const _options = [
    (TradeEmotion.calm,       '😌 Calm'),
    (TradeEmotion.confident,  '💪 Confident'),
    (TradeEmotion.anxious,    '😰 Anxious'),
    (TradeEmotion.fearful,    '😨 Fearful'),
    (TradeEmotion.greedy,     '🤑 Greedy'),
    (TradeEmotion.revengeful, '😤 Revenge'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _options.map((option) {
          final (emotion, label) = option;
          final isActive = selected == emotion;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(emotion),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.accentBlue.withOpacity(0.15) : AppColors.backgroundElevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? AppColors.accentBlue : AppColors.borderSubtle,
                    width: isActive ? 1.5 : 1.0,
                  ),
                ),
                child: Text(label, style: AppTypography.bodyM.copyWith(
                  color: isActive ? AppColors.accentBlue : AppColors.textSecondary,
                )),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
```

---

### 8.13 ProgressRing

```dart
/// A circular progress ring that animates to a completion percentage.
class ProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final Color fillColor;
  final Widget? center;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 80,
    this.strokeWidth = 6,
    this.trackColor = AppColors.borderSubtle,
    this.fillColor = AppColors.accentBlue,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progress.clamp(0.0, 1.0)),
            duration: AppMotion.slow,
            curve: AppMotion.springCurve,
            builder: (context, value, _) => CustomPaint(
              size: Size(size, size),
              painter: _RingPainter(
                progress: value,
                strokeWidth: strokeWidth,
                trackColor: trackColor,
                fillColor: fillColor,
              ),
            ),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color fillColor;

  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final fillPaint = Paint()
      ..color = fillColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
```

---

### 8.14 SectionHeader

```dart
/// A section heading row with an optional trailing action link.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTypography.headingM.copyWith(color: AppColors.textPrimary)),
        if (actionLabel != null)
          GestureDetector(
            onTap: onActionTap,
            child: Text(actionLabel!,
                style: AppTypography.labelM.copyWith(color: AppColors.accentBlue)),
          ),
      ],
    );
  }
}
```

---

### 8.15 AppSnackBar

```dart
/// Displays a globally consistent snack bar. Call from anywhere in the app.
abstract class AppSnackBar {
  static void success(BuildContext context, String message) {
    _show(context, message, AppColors.profitGreen, Icons.check_circle_outline);
  }

  static void error(BuildContext context, String message) {
    _show(context, message, AppColors.lossRed, Icons.error_outline);
  }

  static void info(BuildContext context, String message) {
    _show(context, message, AppColors.accentBlue, Icons.info_outline);
  }

  static void _show(BuildContext context, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: AppTypography.bodyM.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
        backgroundColor: AppColors.backgroundSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color.withOpacity(0.4)),
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
```
