import 'package:lab_05/domain/smart_device.dart';
import 'package:material_ui/material_ui.dart';

class DeviceCard extends StatelessWidget {
  const DeviceCard({
    required this.device,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final SmartDevice device;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.1),
                    foregroundColor: accent,
                    child: Icon(device.icon),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: 'Дії з пристроєм',
                    onSelected: (action) {
                      if (action == 'edit') onEdit();
                      if (action == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const <PopupMenuEntry<String>>[
                      PopupMenuItem(value: 'edit', child: Text('Редагувати')),
                      PopupMenuItem(value: 'delete', child: Text('Видалити')),
                    ],
                  ),
                  Icon(
                    device.isOn ? Icons.circle : Icons.circle_outlined,
                    size: 12,
                    color: device.isOn ? accent : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(device.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(device.room, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 10),
              Expanded(
                child: Text(
                  device.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                device.value,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: accent, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
