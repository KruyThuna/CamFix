import 'package:flutter/material.dart';

/// A custom on-screen number pad for OTP entry matching the Page 6 mockup.
/// Grey background container with white rectangular key buttons and dark digits.
class OtpNumberPad extends StatelessWidget {
  const OtpNumberPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
  });

  final void Function(String digit) onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFD2D6DC), // light grey container matching mockup
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow(['1', '2', '3']),
          const SizedBox(height: 8),
          _buildRow(['4', '5', '6']),
          const SizedBox(height: 8),
          _buildRow(['7', '8', '9']),
          const SizedBox(height: 8),
          _buildRow(['', '0', '⌫']),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> items) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: items.map((label) {
        if (label.isEmpty) {
          return const Expanded(
            child: SizedBox(height: 48),
          );
        }
        final isBack = label == '⌫';
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              elevation: 1,
              shadowColor: Colors.black26,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: isBack ? onBackspace : () => onDigit(label),
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  child: isBack
                      ? const Icon(Icons.backspace_outlined,
                          color: Color(0xFF1E293B), size: 22)
                      : Text(
                          label,
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
