import '../theme/app_theme.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool obscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextInputType keyboardType;
  final ValueChanged<String>? onChange;
  final String? Function(String?)? validator;
  final bool readOnly;
  final int? maxLines;
  final Color? fillColor;
  final bool? filled;
  final TextAlign textAlign;
  final VoidCallback? onTap;
  final bool isDarkBackground;
  final bool hasBorder; // <-- الجديد
  final String? errorText;
  final double? fontSize;
  final double? hintFontSize;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.focusNode,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.onChange,
    this.validator,
    this.readOnly = false,
    this.maxLines = 1,
    this.fillColor,
    this.filled,
    this.textAlign = TextAlign.start,
    this.onTap,
    this.isDarkBackground = false,
    this.hasBorder = true, // القيمة الافتراضية true
    this.errorText,
    this.fontSize,
    this.hintFontSize,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _focusNode;
  bool isFocused = false;
  String? errorText;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();

    _focusNode.addListener(() {
      setState(() {
        isFocused = _focusNode.hasFocus;
      });
    });
  }

  void _onChanged(String value) {
    if (errorText != null) {
      setState(() {
        errorText = null;
      });
    }
    if (widget.onChange != null) widget.onChange!(value);
  }

  void _validate() {
    if (widget.validator != null) {
      final result = widget.validator!(widget.controller?.text);
      setState(() {
        errorText = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final border = widget.hasBorder
        ? OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Theme.of(context).dividerColor),
    )
        : InputBorder.none;

    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      onChanged: _onChanged,
      validator: widget.validator,
      readOnly: widget.readOnly,
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      onTap: widget.onTap,
      style: context.text.titleMedium!.copyWith(
        color: context.theme.colorScheme.onSurface,
        fontSize: widget.fontSize,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        errorText: widget.errorText ?? errorText,
        labelText: widget.hintText,
        labelStyle: TextStyle(
          color: Theme.of(context).hintColor,
          fontSize: widget.hintFontSize ?? 13,
        ),
        hintStyle: TextStyle(
          color: Theme.of(context).hintColor.withValues(alpha: 0.6),
          fontSize: widget.hintFontSize ?? 13,
        ),
        floatingLabelStyle: TextStyle(
          color: context.colors.primary,
        ),
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.suffixIcon,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        fillColor: widget.fillColor ?? context.theme.cardColor,
        filled: widget.filled ?? true,
        border: border,
        enabledBorder: border,
        focusedBorder: widget.hasBorder
            ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: context.colors.primary,
            width: 1.5,
          ),
        )
            : InputBorder.none,
        errorBorder: widget.hasBorder
            ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red),
        )
            : InputBorder.none,
        focusedErrorBorder: widget.hasBorder
            ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        )
            : InputBorder.none,
      ),
      onEditingComplete: _validate,
    );
  }
}
