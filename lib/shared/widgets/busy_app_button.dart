import 'package:flutter/material.dart';
import 'package:smart_receipt/shared/widgets/app_button.dart';
import 'package:smart_receipt/utils/enums.dart';

/// [AppButton] driven by state: shows its spinner while [loading] and is
/// disabled (not tappable) while loading or when [onPressed] is null.
class BusyAppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final Color? color;
  final Color? textColor;

  const BusyAppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.loading = false,
    this.color,
    this.textColor,
  });

  @override
  State<BusyAppButton> createState() => _BusyAppButtonState();
}

class _BusyAppButtonState extends State<BusyAppButton> {
  final _controller = AppButtonController();

  @override
  void initState() {
    super.initState();
    if (widget.loading) _controller.startLoading();
  }

  @override
  void didUpdateWidget(BusyAppButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loading != oldWidget.loading) {
      widget.loading ? _controller.startLoading() : _controller.stopLoading();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onPressed != null && !widget.loading,
    label: widget.loading ? '${widget.text}, in progress' : null,
    child: AppButton(
      buttonText: widget.text,
      controller: _controller,
      buttonColor: widget.color,
      textColor: widget.textColor,
      buttonType: widget.onPressed == null
          ? ButtonType.disabled
          : ButtonType.enabled,
      onTapButton: () => widget.onPressed?.call(),
    ),
  );
}
