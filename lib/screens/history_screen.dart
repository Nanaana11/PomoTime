import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../services/app_provider.dart';
import '../services/pomodoro_service.dart';
import '../widgets/state_views.dart';

class HistoryScreen extends StatelessWidget {
  final Course course;

  const HistoryScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Riwayat ${course.name}')),
      body: _buildBody(app),
    );
  }

  Widget _buildBody(AppProvider app) {
    if (app.isLoading) return const LoadingView();

    if (app.errorMessage != null) {
      return ErrorView(message: app.errorMessage!, onRetry: app.load);
    }

    final sessions = app.sessionsForCourse(course.id!);

    if (sessions.isEmpty) {
      return const EmptyView(
        message:
            'Belum ada sesi untuk mata kuliah ini.\n'
            'Selesaikan satu sesi fokus untuk mulai mencatat.',
        icon: Icons.history,
      );
    }

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: ListTile(
            leading: const Icon(Icons.timer),
            title: Text('Total: ${totalMinutes(sessions)} menit'),
            subtitle: Text('${sessions.length} sesi fokus selesai'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final session = sessions[index];
              return ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: Text(formatDateTime(session.completedAt)),
                trailing: Text('${session.durationMinutes} menit'),
              );
            },
          ),
        ),
      ],
    );
  }
}
