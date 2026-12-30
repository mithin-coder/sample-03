import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.isListening});

  final bool isListening;

  @override
  Widget build(BuildContext context) {
    final bg = isListening
        ? Colors.teal.withValues(alpha: 0.16)
        : Colors.grey.withValues(alpha: 0.18);
    final fg = isListening ? Colors.teal : Colors.grey;

    return Semantics(
      label: isListening ? 'Sound monitor is live' : 'Sound monitor is idle',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: fg.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: fg),
            ),
            const SizedBox(width: 6),
            Text(
              isListening ? 'LIVE' : 'IDLE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: fg,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
