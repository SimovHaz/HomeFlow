import 'package:material_ui/material_ui.dart';

/// Owns a [TextEditingController] for a dialog or sheet built inline.
///
/// Disposing a controller right after `await showDialog(...)` crashes: the
/// dialog's closing animation still shows the text field, which still uses
/// the controller (`'_dependents.isEmpty': is not true`). Here the controller
/// lives as long as the dialog's widgets and is disposed with them.
class TextControllerScope extends StatefulWidget {
  const TextControllerScope({
    super.key,
    required this.initialText,
    required this.builder,
  });

  final String initialText;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<TextControllerScope> createState() => _TextControllerScopeState();
}

class _TextControllerScopeState extends State<TextControllerScope> {
  late final _controller = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
