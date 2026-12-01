import 'package:material_ui/material_ui.dart';

class PixelColors {
  static const Color bgDeep = Color(0xFF0F0B18);
  static const Color panelDark = Color(0xFF1A1328);
  static const Color panelMid = Color(0xFF281E3B);
  static const Color borderLight = Color(0xFF564674);
  static const Color borderDark = Color(0xFF0A0710);

  static const Color ember = Color(0xFFF67E24);
  static const Color crimson = Color(0xFFDA3038);
  static const Color gold = Color(0xFFFFD444);
  static const Color goldDark = Color(0xFFC48A20);
  static const Color cyan = Color(0xFF5CE1E6);
  static const Color emerald = Color(0xFF44C454);
  static const Color violet = Color(0xFFA855F7);
  static const Color textPrimary = Color(0xFFF4F1FA);
  static const Color textMuted = Color(0xFFA99EC2);
}

String formatTime(double seconds) {
  final total = seconds.floor().clamp(0, 359999);
  final m = (total ~/ 60).toString().padLeft(2, '0');
  final s = (total % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

TextStyle pixelText({
  double size = 14,
  Color color = PixelColors.textPrimary,
  FontWeight weight = FontWeight.w800,
  double letterSpacing = 1.0,
}) {
  final isDarkText = color.computeLuminance() < 0.15;
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: size,
    color: color,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    shadows: isDarkText
        ? null
        : const [
            Shadow(color: Colors.black, offset: Offset(1.5, 1.5)),
          ],
  );
}

class PixelPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double borderWidth;

  const PixelPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = PixelColors.panelDark,
    this.borderColor = PixelColors.borderLight,
    this.borderWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA000000),
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class PixelButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color borderColor;
  final IconData? icon;
  final double height;
  final double fontSize;

  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = PixelColors.ember,
    this.borderColor = PixelColors.gold,
    this.icon,
    this.height = 50,
    this.fontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final bg = enabled ? color : PixelColors.panelMid;
    final border = enabled ? borderColor : PixelColors.borderLight;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.75),
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: PixelColors.textPrimary, size: fontSize + 5),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: pixelText(
                    size: fontSize,
                    color: enabled ? PixelColors.textPrimary : PixelColors.textMuted,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders a crisp nearest-neighbor pixel sprite asset (optionally slicing the first frame of a 4-frame strip).
class PixelSpriteIcon extends StatelessWidget {
  final String assetName;
  final double size;
  final bool isFourFrameStrip;

  const PixelSpriteIcon({
    super.key,
    required this.assetName,
    this.size = 32,
    this.isFourFrameStrip = false,
  });

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      'assets/images/$assetName',
      width: isFourFrameStrip ? size * 4 : size,
      height: size,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.none,
    );

    if (!isFourFrameStrip) return img;
    return ClipRect(
      child: SizedBox(
        width: size,
        height: size,
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          maxWidth: size * 4,
          minWidth: size * 4,
          maxHeight: size,
          minHeight: size,
          child: img,
        ),
      ),
    );
  }
}
