import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    return '${localDate.day}/${localDate.month}/${localDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail;
    final startedAt = experience.startedAt;
    final endedAt = experience.endedAt;

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              experience.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(experience.description),
            const SizedBox(height: 12),
            Text(
              'Position: ${experience.role.isEmpty ? '-' : experience.role}',
            ),
            const SizedBox(height: 12),
            Text('Category: ${experience.category}'),
            const SizedBox(height: 12),
            Text(
              'Start Date: ${startedAt == null ? '-' : _formatDate(startedAt)}',
            ),
            const SizedBox(height: 12),
            Text(
              'End Date: ${endedAt == null ? 'Present' : _formatDate(endedAt)}',
            ),
            const SizedBox(height: 12),
            SelectableText('ID: ${experience.id ?? '-'}'),
            const SizedBox(height: 12),
            if (thumbnail != null && thumbnail.isNotEmpty) ...[
              SelectableText('Thumbnail URL: $thumbnail'),
              const SizedBox(height: 16),
              Image.network(
                thumbnail,
                errorBuilder: (context, error, stackTrace) =>
                    const Text('Gambar tidak dapat dimuat.'),
              ),
            ] else
              const Text('Thumbnail: -'),
          ],
        ),
      ),
    );
  }
}
