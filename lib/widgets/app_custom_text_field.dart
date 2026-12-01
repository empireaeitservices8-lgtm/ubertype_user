import 'package:zipo_user/utils/colors.dart';
import 'package:zipo_user/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final bool? password;
  final int? numberOfLines;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final FocusNode? focusNode;
  final VoidCallback? onSuffixTap;
  final String? Function(String? value)? validator;
  final TextInputType? kbType;
  final String? initialValue;
  final TextEditingController? controller;
  final bool? obscureText;
  final bool isMandatory;
  final bool isEnabled;
  final bool? isTextCapital;
  final VoidCallback? onClick;
  final TextCapitalization textCapitalization;
  final int? minLines;
  final double? suffixWidgetWidth;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? labelStyle;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? hintStyle;
  final bool enableRoundedBorder;
  final bool autoFocus;
  final double borderRadius;
  final EdgeInsetsGeometry? prefixPadding;
  final Color? borderColor;
  final Color? enabledBorderColor;
  final Color? fillColor;
  final Color? cursorColor;
  final double labelSpacing;
  final void Function(String)? onChanged;

  const CustomTextField(
      {super.key,
      this.textStyle,
      this.padding,
      this.label,
      this.hint,
      this.prefixWidget,
      this.suffixWidget,
      this.password,
      this.numberOfLines,
      this.focusNode,
      this.onSuffixTap,
      this.kbType,
      this.initialValue,
      this.controller,
      this.obscureText,
      this.validator,
      this.contentPadding,
      this.labelStyle,
      this.hintStyle,
      this.isMandatory = false,
      this.isEnabled = true,
      this.minLines = 1,
      this.isTextCapital = false,
      this.suffixWidgetWidth = 50,
      this.inputFormatters,
      this.textCapitalization = TextCapitalization.none,
      this.enableRoundedBorder = false,
      this.borderRadius = 30,
      this.onClick,
      this.borderColor,
      this.enabledBorderColor,
      this.fillColor,
      this.cursorColor,
      this.labelSpacing = 8,
      this.prefixPadding,
      this.onChanged,
      this.autoFocus = false});

  @override
  Widget build(BuildContext context) {
    final radius = enableRoundedBorder ? borderRadius : 8.0;
    final focusedColor = borderColor ?? AppColors().colorBlack;
    final normalColor = enabledBorderColor ?? AppColors().colorBCBCBC;

    return Padding(
      padding: padding ?? const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            RichText(
              text: TextSpan(
                text: label,
                style: labelStyle ??
                    tsS12W400.copyWith(color: AppColors().colorBlack),
                children: [
                  if (isMandatory)
                    TextSpan(
                      text: " *",
                      style: tsS12W400.copyWith(color: AppColors().colorDE202B),
                    ),
                ],
              ),
            ),
            SizedBox(height: labelSpacing),
          ],
          GestureDetector(
            onTap: () {
              if (!isEnabled && onClick != null) {
                FocusScope.of(context).unfocus();
                onClick!();
              }
            },
            child: TextFormField(
              autofocus: autoFocus,
              validator: validator,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              cursorColor: cursorColor ?? focusedColor,
              controller: controller,
              initialValue: initialValue,
              onChanged: onChanged,
              scrollPadding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              keyboardType: kbType,
              focusNode: focusNode,
              enabled: isEnabled,
              textCapitalization: textCapitalization,
              inputFormatters: inputFormatters,
              maxLines: numberOfLines ?? 1,
              minLines: minLines,
              obscureText: obscureText ?? password ?? false,
              style: textStyle ??
                  tsS16W500.copyWith(color: AppColors().colorBlack),
              decoration: InputDecoration(
                contentPadding: prefixWidget == null
                    ? contentPadding ??
                        const EdgeInsets.only(
                          left: 12,
                          top: 12,
                          right: 12,
                          bottom: 16,
                        )
                    : contentPadding ??
                        const EdgeInsets.only(
                          left: 12,
                          top: 12,
                          right: 12,
                          bottom: 12,
                        ),
                filled: fillColor != null,
                fillColor: fillColor,
                isDense: true,
                errorMaxLines: 2,
                errorStyle: TextStyle(
                  color: AppColors().colorDE202B,
                  fontSize: 12,
                  height: 1.2,
                ),
                suffixIcon: suffixWidget != null
                    ? InkWell(
                        onTap: onSuffixTap,
                        child: SizedBox(
                          width: suffixWidgetWidth,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 15),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: suffixWidget,
                            ),
                          ),
                        ),
                      )
                    : null,
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors().colorDE202B,
                    width: 1.2,
                  ),
                  borderRadius: BorderRadius.circular(radius),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: focusedColor, width: 1.6),
                  borderRadius: BorderRadius.circular(radius),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors().colorDE202B,
                    width: 1.6,
                  ),
                  borderRadius: BorderRadius.circular(radius),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: normalColor, width: 1.2),
                  borderRadius: BorderRadius.circular(radius),
                ),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: normalColor, width: 1.2),
                  borderRadius: BorderRadius.circular(radius),
                ),
                prefixIcon: prefixWidget != null
                    ? Padding(
                        padding: prefixPadding ??
                            const EdgeInsets.only(left: 12, right: 8),
                        child: prefixWidget,
                      )
                    : null,
                hintText: hint ?? '',
                hintStyle: hintStyle ??
                    tsS15W500.copyWith(color: AppColors().colorBDBDBD),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
