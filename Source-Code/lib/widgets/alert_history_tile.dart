import 'package:material_ui/material_ui.dart';

import '../models/alert_event.dart';
import '../utils/formatters.dart';

class AlertHistoryTile extends StatelessWidget {
  const AlertHistoryTile({super.key, required this.event});

  final AlertEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: event.type.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(event.type.icon, color: event.type.color),
        ),
        title: Text(
          event.type.label,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(formatAlertTimestamp(event.timestamp)),
            if (event.note != null && event.note!.isNotEmpty)
              Text(
                event.note!,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: event.type.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            event.sourceLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: event.type.color,
            ),
          ),
        ),
      ),
    );
  }
}
