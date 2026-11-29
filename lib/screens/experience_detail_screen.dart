import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ExperienceDetailScreen extends StatefulWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  State<ExperienceDetailScreen> createState() => _ExperienceDetailScreenState();
}

class _ExperienceDetailScreenState extends State<ExperienceDetailScreen> {
  bool _isDeleting = false;

  String _categoryLabel(String category) {
    const labels = {
      'internship': 'Internship',
      'research': 'Research',
      'volunteer': 'Volunteer',
      'part-time': 'Part-Time',
      'full-time': 'Full-Time',
      'freelance': 'Freelance',
    };
    return labels[category] ?? category;
  }

  Future<void> _deleteExperience() async {
    final id = widget.experience.id;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pengalaman'),
        content: Text(
          'Yakin ingin menghapus "${widget.experience.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final api = context.read<ApiClient>();
    final auth = context.read<AuthState>();
    final messenger = ScaffoldMessenger.of(context);

    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await api.deleteExperience(id, token: auth.token!);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Pengalaman berhasil dihapus')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await auth.logout();
        messenger.showSnackBar(
          const SnackBar(content: Text('Sesi habis, silakan login ulang')),
        );
        if (!mounted) return;
        await ensureLoggedIn(context);
      } else {
        messenger.showSnackBar(
          SnackBar(content: Text('Gagal menghapus (${e.statusCode})')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final experience = widget.experience;
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final period = experience.periodDisplay.isNotEmpty
        ? experience.periodDisplay
        : (experience.isOngoing ? 'Sedang berlangsung' : 'Selesai');

    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        actions: [
          if (isLoggedIn && experience.id != null)
            IconButton(
              icon: _isDeleting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
              tooltip: 'Hapus pengalaman',
              onPressed: _isDeleting ? null : _deleteExperience,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (experience.logo.isNotEmpty) ...[
              Image.network(
                experience.logo,
                height: 120,
                errorBuilder: (_, _, _) =>
                    const Text('Logo tidak dapat dimuat'),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Kategori: ${_categoryLabel(experience.category)}'),
            const SizedBox(height: 8),
            Text('Periode: $period'),
            const SizedBox(height: 8),
            Text(
              'Status: '
              '${experience.isOngoing ? "Masih berlangsung" : "Selesai"}',
            ),
            if (experience.startMonth != null ||
                experience.startYear != null) ...[
              const SizedBox(height: 8),
              Text(
                'Mulai: '
                '${experience.startMonth ?? "-"}/${experience.startYear ?? "-"}',
              ),
            ],
            if (!experience.isOngoing &&
                (experience.endMonth != null ||
                    experience.endYear != null)) ...[
              const SizedBox(height: 8),
              Text(
                'Selesai: '
                '${experience.endMonth ?? "-"}/${experience.endYear ?? "-"}',
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Deskripsi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(experience.description),
            const SizedBox(height: 12),
            Text('Stars: ${experience.starCount}'),
            if (experience.starredByNames.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Disukai oleh: ${experience.starredByNames}'),
            ],
          ],
        ),
      ),
    );
  }
}
