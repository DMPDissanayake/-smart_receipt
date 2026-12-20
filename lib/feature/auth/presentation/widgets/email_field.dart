import 'package:flutter/material.dart';
import 'package:smart_receipt/shared/widgets/app_text_field.dart';

/// An email [AppTextField]: email keyboard, no capitalization, autofill.
class EmailField extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  const EmailField({
    super.key,
    required this.controller,
    this.errorText,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    label: 'Email',
    hint: 'you@example.com',
    isEnable: enabled,
    errorText: errorText,
    maxLength: 320,
    inputType: TextInputType.emailAddress,
    textCapitalization: TextCapitalization.none,
    textInputAction: textInputAction,
    autofillHints: const [AutofillHints.email],
    onSubmit: onSubmitted,
  );
}
