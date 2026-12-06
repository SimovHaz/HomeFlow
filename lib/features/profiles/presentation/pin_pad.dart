import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Large, thumb-friendly numeric PIN pad. Calls [onCompleted] once [length]
/// digits are entered, then clears itself.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.length,
    required this.onCompleted,
    this.enabled = true,
  });

  final int length;
  final ValueChanged<String> onCompleted;
  final bool enabled;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _digits = '';

  void _tap(String d) {
    if (!widget.enabled || _digits.length >= widget.length) return;
    HapticFeedback.selectionClick();
    setState(() => _digits += d);
    if (_digits.length == widget.length) {
      final pin = _digits;
      setState(() => _digits = '');
      widget.onCompleted(pin);
    }
  }

  void _backspace() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget key(String label, {VoidCallback? onTap, Widget? child}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: 64,
          child: TextButton(
            onPressed: widget.enabled ? onTap : null,
            child:
                child ??
                Text(label, style: Theme.of(context).textTheme.headlineSmall),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.length; i++)
              Container(
                key: ValueKey('pin-dot-$i'),
                margin: const EdgeInsets.all(8),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _digits.length ? scheme.primary : null,
                  border: Border.all(color: scheme.outline),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        // Digits stay left-to-right even in Arabic, like a phone keypad.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                Row(
                  children: [for (final d in row) key(d, onTap: () => _tap(d))],
                ),
              Row(
                children: [
                  const Expanded(child: SizedBox()),
                  key('0', onTap: () => _tap('0')),
                  key(
                    '',
                    onTap: _backspace,
                    child: const Icon(Icons.backspace_outlined),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
