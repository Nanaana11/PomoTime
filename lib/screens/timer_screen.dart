import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../services/app_provider.dart';
import '../services/pomodoro_service.dart';
import '../services/timer_provider.dart';
import 'history_screen.dart';

class TimerScreen extends StatelessWidget {
  final Course course;

  const TimerScreen({super.key, required this.course});

  String _phaseLabel(TimerPhase phase) {
    return switch (phase) {
      TimerPhase.focus => 'Fokus',
      TimerPhase.shortBreak => 'Istirahat Pendek',
      TimerPhase.longBreak => 'Istirahat Panjang',
    };
  }

  Future<void> _stop(BuildContext context, TimerProvider timer) async {
    // Konfirmasi hanya saat fokus sedang berjalan (sesi akan hilang)
    if (!(timer.isRunning && timer.isFocus)) {
      timer.stop();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hentikan sesi fokus?'),
        content: const Text('Sesi yang dihentikan tidak akan dihitung.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hentikan'),
          ),
        ],
      ),
    );
    if (confirmed == true) timer.stop();
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final app = context.read<AppProvider>();
    final id = course.id!;

    final isMine = timer.courseId == id;
    final usedByOther = timer.isUsedByOther(id);

    // Jika timer bukan milik mata kuliah ini, tampilkan keadaan awal
    final phase = isMine ? timer.phase : TimerPhase.focus;
    final remaining = isMine
        ? timer.remaining
        : const Duration(minutes: focusMinutes);
    final count = isMine ? timer.completedFocusCount : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(course.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => HistoryScreen(course: course)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Stack(
          children: [
            Align(
              alignment: const Alignment(0, -0.2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _phaseLabel(phase),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatDuration(remaining),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 88,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Sesi fokus selesai: $count'),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      if (!(isMine && timer.isRunning))
                        FilledButton.icon(
                          onPressed: usedByOther ? null : () => timer.start(id),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Mulai'),
                        ),
                      if (isMine)
                        OutlinedButton.icon(
                          onPressed: () => _stop(context, timer),
                          icon: const Icon(Icons.stop),
                          label: const Text('Hentikan'),
                        ),
                      if (isMine && !timer.isFocus)
                        TextButton(
                          onPressed: timer.skipBreak,
                          child: const Text('Lewati Istirahat'),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Peringatan menempel di atas, tidak menggeser timer
            if (usedByOther)
              Align(
                alignment: Alignment.topCenter,
                child: Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Hentikan timer di ${app.courseName(timer.courseId!)} terlebih dahulu.',
                      style: TextStyle(color: Colors.red.shade800),
                      textAlign: TextAlign.left,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
