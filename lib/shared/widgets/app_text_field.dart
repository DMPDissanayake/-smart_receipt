import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import '../../../utils/enums.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? hint;
  final String? helpText;
  final Function(String)? onTextChanged;
  final int? maxDecimalDigits;
  final Function()? onFocusLoss;
  final String? Function(String?)? validator;
  final TextInputType? inputType;
  final bool? isEnable;
  final bool? isRequired;
  final int? maxLength;
  final String? label;
  final bool? obscureText;
  final String? initialValue;
  final int? maxLines;
  final bool? isCurrency;
  final bool? isPercentage;
  final bool? hideTitle;
  final Color? inputTextColor;
  final FocusNode? focusNode;
  final FilterType? filterType;
  final Function(String)? onSubmit;
  final TextInputFormatter? textInputFormatter;
  final GlobalKey<FormFieldState>? fieldKey;
  final bool? hasInnerShadow;
  final double? height;
  final bool? disallowNegativeCurrency;
  final TextAlign? textAlign;

  /// Keyboard action button (next, done, ...). Defaults to the platform's.
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;

  /// An error to show under the field, e.g. from a bloc's validation
  /// failure. Also marks the border as an error.
  final String? errorText;

  /// What screen readers announce for the field; defaults to [label].
  final String? semanticsLabel;

  const AppTextField({
    super.key,
    this.controller,
    this.disallowNegativeCurrency = false,
    this.height,
    this.hint,
    this.helpText,
    this.label,
    this.isRequired = false,
    this.hideTitle = false,
    this.maxLength = 250,
    this.maxLines = 1,
    this.onTextChanged,
    this.maxDecimalDigits,
    this.onFocusLoss,
    this.inputType,
    this.focusNode,
    this.inputTextColor,
    this.validator,
    this.onSubmit,
    this.initialValue,
    this.filterType,
    this.isEnable = true,
    this.obscureText = false,
    this.isCurrency = false,
    this.isPercentage = false,
    this.textInputFormatter,
    this.fieldKey,
    this.prefixIcon,
    this.suffixIcon,
    this.hasInnerShadow = false,
    this.textAlign,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofillHints,
    this.errorText,
    this.semanticsLabel,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  int totalCount = 0;
  TextEditingController? _controller;
  FocusNode? _focusNode;
  GlobalKey<FormFieldState>? fieldKey = GlobalKey<FormFieldState>();
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      if (widget.initialValue != null) {
        widget.controller!.text = widget.initialValue!;
      }
      _controller = widget.controller;
    } else {
      if (widget.initialValue != null) {
        _controller = TextEditingController(text: widget.initialValue);
      } else {
        _controller = TextEditingController();
      }
    }

    if (widget.focusNode != null) {
      _focusNode = widget.focusNode;
    } else {
      _focusNode = FocusNode();
    }

    _focusNode!.addListener(() {
      if (!_focusNode!.hasFocus) {
        if (widget.onFocusLoss != null) {
          widget.onFocusLoss!();
        }
      }
    });

    if (widget.fieldKey != null) {
      fieldKey = widget.fieldKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.hideTitle != null && !widget.hideTitle!)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: (widget.label != null ? widget.label! : ''),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: AppDimensions.kFontSize14,
                        height: AppDimensions.kLineHeight14(22),
                        letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                        color: widget.isEnable == true
                            ? AppColors.initColors().blackTextColor
                            : AppColors.initColors().blackTextColor.withValues(
                                alpha: 0.4,
                              ),
                      ),
                      children: [
                        TextSpan(
                          text: widget.isRequired! ? ' *' : '',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: AppDimensions.kFontSize16,
                            height: 1.0,
                            letterSpacing: -0.36,
                            color: widget.isEnable == true
                                ? AppColors.initColors().redTextColor1
                                : AppColors.initColors().redTextColor1
                                      .withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        // Container with inset shadow wrapping TextFormField
        Semantics(
          label: widget.semanticsLabel ?? widget.label,
          child: TextFormField(
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            forceErrorText: (widget.errorText?.isNotEmpty ?? false)
                ? ' '
                : null,
            textAlign: widget.textAlign ?? TextAlign.start,
            onChanged: (text) {
              if (_errorMessage.isNotEmpty) {
                setState(() {
                  _errorMessage = '';
                });
              }
              if (widget.isCurrency!) {
                int commaCount = text.split(',').length - 1;
                int dotCount = text.split('.').length - 1;
                setState(() {
                  totalCount = commaCount + dotCount;
                });
              }
              if (widget.onTextChanged != null) {
                widget.onTextChanged!(text);
              }
            },
            key: fieldKey,
            validator: (value) {
              if (widget.validator != null) {
                final error = widget.validator!(value);
                if (error != null && error.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        _errorMessage = error;
                      });
                    }
                  });
                  return ' '; // Return a non-empty, but invisible string to trigger error state for border
                }
              }
              // Clear error if validation passes
              if (_errorMessage.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _errorMessage = '';
                    });
                  }
                });
              }
              return null;
            },
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onFieldSubmitted: (value) {
              if (widget.onSubmit != null) widget.onSubmit!(value);
            },
            focusNode: _focusNode,
            controller: _controller,
            obscureText: widget.obscureText!,
            enabled: widget.isEnable,
            maxLines: widget.maxLines,
            textCapitalization: widget.textCapitalization,
            maxLength: widget.isCurrency!
                ? widget.maxLength != null
                      ? widget.maxLength! + totalCount
                      : null
                : widget.maxLength,
            inputFormatters: [
              if (widget.isPercentage!) _percentageFormatter(),
              if (widget.isCurrency!)
                SimpleCurrencyInputFormatter(
                  allowNegative: !(widget.disallowNegativeCurrency ?? false),
                  maxDecimalDigits: widget.maxDecimalDigits ?? 2,
                  locale: 'en_US',
                ),
              if (widget.isCurrency!)
                SimpleCurrencyInputFormatter(
                  allowNegative: !(widget.disallowNegativeCurrency ?? false),
                  maxDecimalDigits: widget.maxDecimalDigits ?? 2,
                  locale: 'en_US',
                ),
              if (widget.textInputFormatter != null) widget.textInputFormatter!,
              if (widget.filterType == FilterType.decimal)
                FilteringTextInputFormatter.allow(RegExp(r'^[0-9,.]*$')),
              if (widget.filterType == FilterType.letters)
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
              if (widget.filterType == FilterType.alphanumeric)
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
              if (widget.filterType == FilterType.digits)
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              if (widget.filterType == FilterType.amount)
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              if (widget.filterType == FilterType.noDigits)
                FilteringTextInputFormatter.allow(RegExp(r'[^\d]')),
              if (widget.filterType == FilterType.email)
                FilteringTextInputFormatter.deny(RegExp(r'[^\w.@+-]')),
              if (widget.filterType == FilterType.noLeadingSpecialOrSpace)
                _NoLeadingSpecialOrSpaceFormatter(),
              if (widget.filterType == FilterType.noLeadingSpace)
                _NoLeadingSpacesFormatter(),
            ],
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: AppDimensions.kFontSize16,
              height: AppDimensions.kLineHeight14(22),
              letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
              color: widget.isEnable == true
                  ? widget.inputTextColor ??
                        AppColors.initColors().blackTextColor
                  : widget.inputTextColor?.withValues(alpha: 0.4) ??
                        AppColors.initColors().blackTextColor.withValues(
                          alpha: 0.4,
                        ),
            ),
            keyboardType: widget.inputType ?? TextInputType.text,
            decoration: InputDecoration(
              // RTL-friendly padding
              contentPadding: EdgeInsets.only(
                left: 12.w,
                right: 12.w,
                top: 9.h,
                bottom: 9.h,
              ),
              isDense: true,
              counterText: "",
              errorText: null, // We are showing error message on top
              errorStyle: const TextStyle(
                height: 0,
                fontSize: 0,
                color: Colors.transparent,
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.initColors().widgetBorderColor,
                  width: 1.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.initColors().widgetBorderColor,
                  width: 1.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              errorBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.initColors().errorColor,
                  width: 1.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.initColors().errorColor,
                  width: 1.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              disabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.initColors().widgetBorderColor,
                  width: 1.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.initColors().widgetBorderColor,
                  width: 1.w,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8.r)),
              ),
              prefixIcon: widget.prefixIcon,
              prefixIconConstraints: BoxConstraints(minWidth: 25.w),
              suffixIconConstraints: BoxConstraints(minWidth: 25.w),
              suffixIcon: widget.suffixIcon,
              filled: true,
              fillColor: AppColors.initColors().nonChangeWhite,
              hintText: widget.hint,
              hintStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.kFontSize16,
                height: 24 / 22,
                letterSpacing: -0.6,
                color: widget.isEnable == true
                    ? AppColors.initColors().blackTextColor.withValues(
                        alpha: 0.2,
                      )
                    : AppColors.initColors().blackTextColor.withValues(
                        alpha: 0.2,
                      ),
              ),
            ),
          ),
        ),
        if (widget.errorText case final error? when error.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(
                  fontSize: AppDimensions.kFontSize12,
                  color: AppColors.initColors().errorColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NoLeadingSpecialOrSpaceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text.isEmpty) return newValue;

    // If first character is not a letter, reject the change
    if (!RegExp(r'^[a-zA-Z]').hasMatch(text)) {
      return oldValue;
    }

    return newValue;
  }
}

class _NoLeadingSpacesFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // Allow empty text
    if (text.isEmpty) return newValue;

    // If first character is a space, reject the change
    if (text.startsWith(' ')) {
      return oldValue;
    }

    return newValue;
  }
}

TextInputFormatter _percentageFormatter() {
  return TextInputFormatter.withFunction((oldValue, newValue) {
    final text = newValue.text;

    // Allow empty input
    if (text.isEmpty) return newValue;

    // Disallow multiple leading zeros (but allow '0' or '0.x')
    if (text.length > 1 && text.startsWith('0') && !text.startsWith('0.')) {
      return oldValue;
    }

    final numValue = double.tryParse(text);
    if (numValue != null && numValue > 100) {
      return oldValue; // Reject if more than 100
    }

    return newValue; // Accept
  });
}

/// A robust currency-like input formatter with grouping separators and
/// a fixed number of decimal digits (max).
///
/// Features
/// - Locale-aware grouping (e.g., 12,345 or 12 345 depending on locale)
/// - Max decimal digits (default 2)
/// - Optional negatives
/// - Preserves caret on edits anywhere in the string
class SimpleCurrencyInputFormatter extends TextInputFormatter {
  final bool allowNegative;
  final int maxDecimalDigits;
  final intl.NumberFormat _intFormatter;

  SimpleCurrencyInputFormatter({
    this.allowNegative = true,
    this.maxDecimalDigits = 2,
    String? locale,
  }) : _intFormatter = intl.NumberFormat.decimalPattern(locale);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Fast path: allow empty
    if (newValue.text.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // If user is typing just "-" and we allow negatives, keep it.
    if (allowNegative && newValue.text == '-') {
      return newValue;
    }

    // ---------- 1) Compute caret "logical" position (digits before caret) ----------
    final caret = newValue.selection.end.clamp(0, newValue.text.length);
    final _CaretSnapshot caretSnap = _snapshotCaret(newValue.text, caret);

    // ---------- 2) Normalize text to a clean number string ----------
    final cleaned = _cleanInput(newValue.text, allowNegative: allowNegative);
    if (cleaned == null) {
      // Reject invalid change -> keep old
      return oldValue;
    }

    // Parse sign / integer / fraction and enforce rules
    final parts = _splitParts(cleaned, maxDecimalDigits);

    // Special case: user typed "." at start -> "0."
    final keepTrailingDot = parts.hadDotButNoFraction;

    // ---------- 3) Format integer with grouping ----------
    final formattedInt = parts.intDigits.isEmpty
        ? '0'
        : _intFormatter.format(int.parse(parts.intDigits));

    // Build final formatted string
    String formatted = parts.isNegative ? '-' : '';
    formatted += formattedInt;

    if (parts.fractionDigits.isNotEmpty || keepTrailingDot) {
      formatted += '.';
    }
    if (parts.fractionDigits.isNotEmpty) {
      formatted += parts.fractionDigits;
    }

    // ---------- 4) Rebuild caret position from the snapshot ----------
    final newCaretOffset = _restoreCaret(formatted, caretSnap);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: newCaretOffset.clamp(0, formatted.length),
      ),
      composing: TextRange.empty,
    );
  }

  // ----- Helpers -----

  /// Take a snapshot of where the caret is in terms of:
  /// - whether it's in fraction or integer part
  /// - how many digits before the caret in that part
  /// - whether a dot was present before caret
  _CaretSnapshot _snapshotCaret(String text, int caret) {
    int intDigitsBefore = 0;
    int fracDigitsBefore = 0;
    bool seenDot = false;

    for (int i = 0; i < caret; i++) {
      final ch = text[i];
      if (_isDigit(ch)) {
        if (seenDot) {
          fracDigitsBefore++;
        } else {
          intDigitsBefore++;
        }
      } else if (ch == '.' && !seenDot) {
        seenDot = true;
      }
      // ignore separators, minus, spaces
    }

    return _CaretSnapshot(
      intDigitsBefore: intDigitsBefore,
      fracDigitsBefore: fracDigitsBefore,
      caretInFraction: seenDot,
    );
  }

  /// Remove everything except digits, at most one leading '-', and at most one '.'.
  /// Returns null if invalid (e.g., disallowed negative).
  String? _cleanInput(String raw, {required bool allowNegative}) {
    final sb = StringBuffer();
    bool isNegative = false;
    bool hasDot = false;

    for (int i = 0; i < raw.length; i++) {
      final ch = raw[i];
      if (_isDigit(ch)) {
        sb.write(ch);
      } else if (ch == '.') {
        if (hasDot) continue; // skip extra dots
        hasDot = true;
        sb.write('.');
      } else if (ch == '-') {
        // Only allow a single leading '-'
        if (i == 0 && !isNegative) {
          isNegative = true;
          if (!allowNegative) return null;
          sb.write('-');
        }
        // ignore any other '-'
      } else {
        // skip grouping, spaces, letters, etc.
      }
    }

    // An input of just "-" is allowed so far (handled earlier).
    return sb.toString();
  }

  /// Enforce max decimals, normalize leading zeros, detect trailing dot case.
  _Parts _splitParts(String cleaned, int maxDecimalDigits) {
    bool isNegative = cleaned.startsWith('-');
    String s = isNegative ? cleaned.substring(1) : cleaned;

    int firstDot = s.indexOf('.');
    String intPart, fracPart;

    if (firstDot == -1) {
      intPart = s;
      fracPart = '';
    } else {
      intPart = s.substring(0, firstDot);
      fracPart = s.substring(firstDot + 1);
    }

    // Strip leading zeros in integer part (but keep at least '0')
    intPart = intPart.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (intPart.isEmpty) intPart = '0';

    // Limit fraction length
    bool hadDotButNoFraction = (firstDot != -1) && fracPart.isEmpty;
    if (fracPart.length > maxDecimalDigits) {
      fracPart = fracPart.substring(0, maxDecimalDigits);
    }

    return _Parts(
      isNegative: isNegative,
      intDigits: intPart,
      fractionDigits: fracPart,
      hadDotButNoFraction: hadDotButNoFraction,
    );
  }

  /// Recreate the caret position by counting digits (skip separators) and dot presence.
  int _restoreCaret(String formatted, _CaretSnapshot snap) {
    final hasDot = formatted.contains('.');
    if (snap.caretInFraction) {
      // Place in fraction:
      if (!hasDot) {
        // No dot anymore? place at end.
        return formatted.length;
      }
      final dotIndex = formatted.indexOf('.');
      int taken = 0;
      int pos = dotIndex + 1;
      while (pos < formatted.length && taken < snap.fracDigitsBefore) {
        final ch = formatted[pos];
        if (_isDigit(ch)) taken++;
        pos++;
      }
      return pos;
    } else {
      // Place in integer:
      // Skip leading '-' if present
      int start = formatted.startsWith('-') ? 1 : 0;
      int taken = 0;
      int pos = start;
      while (pos < formatted.length) {
        final ch = formatted[pos];
        if (ch == '.') break;
        if (_isDigit(ch)) {
          if (taken == snap.intDigitsBefore) break;
          taken++;
        }
        pos++;
      }
      // If we didn't reach the desired count (e.g., shorter now), place as far as possible.
      while (pos < formatted.length && formatted[pos] == ',') {
        pos++; // avoid getting stuck on a comma
      }
      return pos;
    }
  }

  bool _isDigit(String ch) =>
      ch.codeUnitAt(0) ^ 0x30 <= 9 && ch.codeUnitAt(0) ^ 0x30 >= 0;
}

class _Parts {
  final bool isNegative;
  final String intDigits;
  final String fractionDigits;
  final bool hadDotButNoFraction;

  _Parts({
    required this.isNegative,
    required this.intDigits,
    required this.fractionDigits,
    required this.hadDotButNoFraction,
  });
}

class _CaretSnapshot {
  final int intDigitsBefore;
  final int fracDigitsBefore;
  final bool caretInFraction;
  _CaretSnapshot({
    required this.intDigitsBefore,
    required this.fracDigitsBefore,
    required this.caretInFraction,
  });
}
