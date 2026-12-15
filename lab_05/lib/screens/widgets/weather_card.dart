import 'package:lab_05/domain/weather_repository.dart';
import 'package:material_ui/material_ui.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({
    required this.weather,
    required this.isLoading,
    required this.error,
    required this.onRefresh,
    super.key,
  });

  final CachedWeather? weather;
  final bool isLoading;
  final String? error;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            Icon(Icons.cloud_outlined, size: 34, color: colors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Погода в Києві',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  if (isLoading && weather == null)
                    const Text('Завантаження даних…')
                  else if (error != null && weather == null)
                    Text(error!, style: TextStyle(color: colors.error))
                  else if (weather != null) ...<Widget>[
                    Text(
                      '${weather!.reading.temperature.toStringAsFixed(1)}°C · '
                      'Вологість ${weather!.reading.humidity}%',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weather!.isCached
                          ? 'Показано збережені офлайн-дані'
                          : 'Оновлено через REST API',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Оновити погоду',
              onPressed: isLoading ? null : onRefresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    );
  }
}
