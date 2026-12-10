import 'package:flutter/widgets.dart';

class const KeyValue(
  final String label,
  final String value, {
  final Color? color,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontVariations: [.weight(700)])),
          Text(value, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
