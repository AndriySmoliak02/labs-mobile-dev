import 'package:http/http.dart' as http;
import 'package:lab_05/data/security_sensor_repository.dart';
import 'package:lab_05/domain/profile.dart';
import 'package:lab_05/domain/security_sensor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.profile,
    required this.onLogout,
    super.key,
  });

  final UserProfile profile;
  final Future<void> Function() onLogout;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<SecuritySensor> _sensors = <SecuritySensor>[];
  bool _loading = true;
  bool _cached = false;
  String? _error;
  SecuritySensorRepository? _repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _repository?.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final preferences = await SharedPreferences.getInstance();
      _repository ??= SecuritySensorRepository(http.Client(), preferences);
      final snapshot = await _repository!.fetch();
      if (!mounted) return;
      setState(() {
        _sensors = snapshot.sensors;
        _cached = snapshot.isCached;
        _loading = false;
      });
    } on SensorRepositoryException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Безпека дому'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Вийти',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
          IconButton(
            tooltip: 'Оновити',
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? ListView(
                children: <Widget>[
                  const SizedBox(height: 100),
                  Center(child: Text(_error!)),
                  Center(
                    child: TextButton(
                      onPressed: _load,
                      child: const Text('Спробувати ще раз'),
                    ),
                  ),
                ],
              )
            : _sensors.isEmpty
            ? ListView(
                children: const <Widget>[
                  SizedBox(height: 120),
                  Center(child: Text('Немає доступних даних датчиків')),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Text(
                    'Автоматичний вхід · акаунт «${widget.profile.name}»',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _cached
                        ? 'Дані з локального кешу'
                        : 'Останні дані REST API',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 12),
                  ..._sensors.map(_buildSensorCard),
                ],
              ),
      ),
    );
  }

  Widget _buildSensorCard(SecuritySensor sensor) {
    final color = sensor.triggered ? Colors.red : Colors.green;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          foregroundColor: color,
          child: Icon(
            sensor.triggered ? Icons.warning_amber : Icons.shield_outlined,
          ),
        ),
        title: Text(sensor.title),
        subtitle: Text(sensor.location),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              '${sensor.value}${sensor.unit.isEmpty ? '' : ' ${sensor.unit}'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              sensor.triggered
                  ? sensor.id == 'pm25' || sensor.id == 'co'
                        ? 'Підвищений рівень'
                        : 'ТРИВОГА'
                  : sensor.id == 'pm25' || sensor.id == 'co'
                  ? 'У межах порогу'
                  : 'Норма',
            ),
          ],
        ),
      ),
    );
  }
}
