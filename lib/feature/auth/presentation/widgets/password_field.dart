import 'package:flutter/material.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/shared/widgets/app_text_field.dart';

/// A password [AppTextField] with a show/hide toggle.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? errorText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool isNewPassword;
  final FocusNode? focusNode;
  final bool enabled;

  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.errorText,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.isNewPassword = false,
    this.focusNode,
    this.enabled = true,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      label: widget.label,
      hint: widget.label,
      obscureText: !_visible,
      isEnable: widget.enabled,
      focusNode: widget.focusNode,
      errorText: widget.errorText,
      maxLength: 128,
      inputType: TextInputType.visiblePassword,
      textCapitalization: TextCapitalization.none,
      textInputAction: widget.textInputAction,
      autofillHints: [
        widget.isNewPassword
            ? AutofillHints.newPassword
            : AutofillHints.password,
      ],
      onSubmit: widget.onSubmitted,
      suffixIcon: IconButton(
        tooltip: _visible ? 'Hide password' : 'Show password',
        icon: Icon(
          _visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.initColors().blackTextColor.withValues(alpha: 0.5),
        ),
        onPressed: () => setState(() => _visible = !_visible),
      ),
    );
  }
}
