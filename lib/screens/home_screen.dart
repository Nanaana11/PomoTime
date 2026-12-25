import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../services/app_provider.dart';
import '../widgets/course_form_dialog.dart';
import '../widgets/state_views.dart';
import '../services/timer_provider.dart';
import 'timer_screen.dart';
import 'history_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Membuka form tambah (course == null) atau ubah.
  Future<void> _openForm(BuildContext context, {Course? course}) async {
    final app = context.read<AppProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await showDialog<Course>(
      context: context,
      builder: (_) =>
          CourseFormDialog(course: course, existingNames: app.courseNames),
    );
    if (result == null) return; // pengguna menekan Batal

    try {
      if (course == null) {
        await app.addCourse(result);
        messenger.showSnackBar(
          const SnackBar(content: Text('Mata kuliah ditambahkan')),
        );
      } else {
        await app.updateCourse(result);
        messenger.showSnackBar(
          const SnackBar(content: Text('Mata kuliah diperbarui')),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  Future<void> _confirmDelete(BuildContext context, Course course) async {
    final app = context.read<AppProvider>();
    final messenger = ScaffoldMessenger.of(context);

    // Tidak bisa menghapus matkul saat timer aktif
    if (context.read<TimerProvider>().courseId == course.id) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Hentikan timer mata kuliah ini terlebih dahulu sebelum menghapus.',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus mata kuliah?'),
        content: Text(
          '"${course.name}" beserta semua riwayat sesinya akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await app.deleteCourse(course.id!);
      messenger.showSnackBar(
        const SnackBar(content: Text('Mata kuliah dihapus')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PomoTime'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistik',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: _buildBody(context, app),
    );
  }

  Widget _buildBody(BuildContext context, AppProvider app) {
    if (app.isLoading) return const LoadingView();

    if (app.errorMessage != null) {
      return ErrorView(message: app.errorMessage!, onRetry: app.load);
    }

    if (app.courses.isEmpty) {
      return const EmptyView(
        message: 'Belum ada mata kuliah.\nTekan + untuk menambahkan.',
        icon: Icons.menu_book,
      );
    }
    final activeCourseId = context.select<TimerProvider, int?>(
      (timer) => timer.courseId,
    );

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: ListTile(
            leading: const Icon(
              Icons.local_fire_department,
              color: Colors.orange,
            ),
            title: Text(
              'Hari ini: ${app.todayTotal} / ${app.dailyTarget} menit',
            ),
            subtitle: Text('Streak: ${app.streak} hari'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: app.courses.length,
            itemBuilder: (context, index) {
              final course = app.courses[index];
              final isActive = course.id == activeCourseId;
              final sksText = course.sks == null
                  ? 'SKS: -'
                  : '${course.sks} SKS';
              return ListTile(
                leading: Icon(
                  isActive ? Icons.timer : Icons.book,
                  color: isActive ? Colors.red : null,
                ),
                title: Text(course.name),
                subtitle: Text(
                  isActive ? '$sksText • Sedang berjalan' : sksText,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TimerScreen(course: course),
                  ),
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'riwayat') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HistoryScreen(course: course),
                        ),
                      );
                    }
                    if (value == 'ubah') _openForm(context, course: course);
                    if (value == 'hapus') _confirmDelete(context, course);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'riwayat', child: Text('Riwayat')),
                    PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                    PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
