import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_provider.dart';
import '../services/pomodoro_service.dart';
import '../widgets/state_views.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    final target = context.read<AppProvider>().dailyTarget;
    _targetController = TextEditingController(text: target.toString());
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _saveTarget() async {
    if (!_formKey.currentState!.validate()) return;

    final app = context.read<AppProvider>();
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus(); // tutup keyboard

    try {
      await app.setDailyTarget(int.parse(_targetController.text.trim()));
      messenger.showSnackBar(const SnackBar(content: Text('Target disimpan')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: _buildBody(app),
    );
  }

  Widget _buildBody(AppProvider app) {
    if (app.isLoading) return const LoadingView();

    if (app.errorMessage != null) {
      return ErrorView(message: app.errorMessage!, onRetry: app.load);
    }

    final progress = (app.todayTotal / app.dailyTarget)
        .clamp(0.0, 1.0)
        .toDouble();
    final remaining = app.dailyTarget - app.todayTotal;

    List<Widget> buildDailyBars(AppProvider app) {
      // thisWeek urut dari hari senin ke minggu
      final days = app.thisWeek;

      return [
        for (final day in days)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(width: 40, child: Text(dayName(day.key))),
                Expanded(
                  child: LinearProgressIndicator(
                    // Bar penuh = target harian tercapai
                    value: (day.value / app.dailyTarget)
                        .clamp(0.0, 1.0)
                        .toDouble(),
                    minHeight: 14,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    '${day.value} m',
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
      ];
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ===== Ringkasan =====
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hari ini',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text('${app.todayTotal} / ${app.dailyTarget} menit'),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 8),
                Text(
                  remaining <= 0
                      ? 'Target hari ini tercapai!'
                      : 'Kurang $remaining menit lagi',
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Card(
                child: ListTile(
                  title: const Text('Minggu ini'),
                  subtitle: Text('${app.weekTotal} menit'),
                ),
              ),
            ),
            Expanded(
              child: Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.local_fire_department,
                    color: Colors.orange,
                  ),
                  title: const Text('Streak'),
                  subtitle: Text('${app.streak} hari'),
                ),
              ),
            ),
          ],
        ),

        // ===== Form target =====
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _targetController,
                      decoration: const InputDecoration(
                        labelText: 'Target harian (menit)',
                        isDense: true,
                      ),
                      keyboardType: TextInputType.number,
                      validator: validateDailyTarget,
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    onPressed: _saveTarget,
                    icon: const Icon(Icons.check),
                    tooltip: 'Simpan target',
                  ),
                ],
              ),
            ),
          ),
        ),

        // ===== Rincian menit fokus 1 minggu =====
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rincian Mingguan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (app.sessions.isEmpty)
                  const EmptyView(
                    message: 'Belum ada sesi fokus',
                    icon: Icons.bar_chart,
                  )
                else
                  ...buildDailyBars(app),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
