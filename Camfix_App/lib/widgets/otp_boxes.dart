import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Controller that lets parent widgets (e.g. an [OtpNumberPad]) drive an
/// [OtpBoxes] widget without needing access to its internal [FocusNode]s.
class OtpController extends ChangeNotifier {
  final List<TextEditingController> _controllers = [];
  final List<FocusNode> _nodes = [];
  int _length = 0;

  void _init(
    int length,
    List<TextEditingController> controllers,
    List<FocusNode> nodes,
  ) {
    _length = length;
    _controllers.clear();
    _controllers.addAll(controllers);
    _nodes.clear();
    _nodes.addAll(nodes);
  }

  /// Append a digit (0–9). Finds first empty box, or replaces last filled.
  void addDigit(String digit) {
    for (int i = 0; i < _length; i++) {
      if (_controllers[i].text.isEmpty) {
        _controllers[i].text = digit;
        if (i < _length - 1) _nodes[i + 1].requestFocus();
        notifyListeners();
        return;
      }
    }
    // All full — replace the last one
    _controllers[_length - 1].text = digit;
    _nodes[_length - 1].requestFocus();
    notifyListeners();
  }

  /// Delete the last filled digit.
  void backspace() {
    for (int i = _length - 1; i >= 0; i--) {
      if (_controllers[i].text.isNotEmpty) {
        _controllers[i].text = '';
        _nodes[i].requestFocus();
        notifyListeners();
        return;
      }
    }
  }

  /// Clears all entered digits.
  void clear() {
    for (final c in _controllers) {
      c.text = '';
    }
    if (_nodes.isNotEmpty) _nodes.first.requestFocus();
    notifyListeners();
  }

  /// Sets the value of the boxes.
  void setValue(String code) {
    clear();
    for (int i = 0; i < code.length && i < _length; i++) {
      _controllers[i].text = code[i];
    }
    if (code.length < _length && code.isNotEmpty) {
      _nodes[code.length].requestFocus();
    }
    notifyListeners();
  }

  String get value => _controllers.map((c) => c.text).join();
}

/// Row of individually-boxed digit fields used for OTP / verification code
/// entry. [length] controls how many boxes are shown (6 for phone/SMS
/// verification, 4 for email verification).
///
/// Pass an [OtpController] to allow an external [OtpNumberPad] to drive input.
class OtpBoxes extends StatefulWidget {
  const OtpBoxes({
    super.key,
    this.length = 6,
    this.onChanged,
    this.initialValue,
    this.controller,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final OtpController? controller;

  /// Pre-fills the boxes (used in dev when the backend returns the code
  /// directly because no SMS provider is wired yet).
  final String? initialValue;

  @override
  State<OtpBoxes> createState() => _OtpBoxesState();
}

class _OtpBoxesState extends State<OtpBoxes> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _nodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _nodes = List.generate(widget.length, (_) => FocusNode());

    // Wire up external controller
    widget.controller?._init(widget.length, _controllers, _nodes);
    widget.controller?.addListener(_onExternalChange);

    final seed = (widget.initialValue ?? '').replaceAll(RegExp(r'\D'), '');
    if (seed.isNotEmpty) {
      for (var i = 0; i < widget.length && i < seed.length; i++) {
        _controllers[i].text = seed[i];
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onChanged?.call(_controllers.map((c) => c.text).join());
        }
      });
    }
  }

  void _onExternalChange() {
    if (mounted) {
      widget.onChanged?.call(widget.controller!.value);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onExternalChange);
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _onChanged(int index, String value) {
    if (value.isNotEmpty && index < widget.length - 1) {
      _nodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _nodes[index - 1].requestFocus();
    }
    widget.onChanged?.call(_controllers.map((c) => c.text).join());
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (i) {
        final hasDigit = _controllers[i].text.isNotEmpty;
        return SizedBox(
          width: 48,
          height: 56,
          child: TextField(
            controller: _controllers[i],
            focusNode: _nodes[i],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: hasDigit
                  ? const Color(
                      0xFF3B82F6,
                    ) // Bright blue when filled (Page 6 mockup)
                  : Colors.white.withValues(alpha: 0.12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.white, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.white, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.white, width: 1.5),
              ),
            ),
            onChanged: (v) {
              setState(() {});
              _onChanged(i, v);
            },
          ),
        );
      }),
    );
  }
}
