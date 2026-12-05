import 'package:flutter/material.dart';

import '../../models/progress_models.dart';
import '../../services/progress_history_service.dart';
import '../../widgets/async_tab.dart';

class ProgressTrainingTab extends StatelessWidget {
  final ProgressHistoryService service;
  const ProgressTrainingTab({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return AsyncTab<TrainingHistory>(
      load: service.training,
      builder: (context, h) {
        final theme = Theme.of(context);
        if (h.items.isEmpty) {
          return const [
            Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aucune formation enregistrée. Les étapes de ta roadmap '
                    'commencées ou terminées apparaîtront ici.',
                textAlign: TextAlign.center,
              ),
            ),
          ];
        }
        return [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _mini(theme, '${h.started}', 'Commencées'),
                  _mini(theme, '${h.completed}', 'Terminées'),
                  _mini(theme, '${h.ready}', 'Prêt'),
                  _mini(theme, '${h.reassessed}', 'Réévaluées'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final e in h.items) _eventTile(e),
        ];
      },
    );
  }

  Widget _mini(ThemeData theme, String value, String label) => Column(
    children: [
      Text(value,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800)),
      Text(label, style: theme.textTheme.bodySmall),
    ],
  );

  Widget _eventTile(TrainingItem e) {
    final (label, icon, color) = switch (e.eventType) {
      'STARTED' => ('Étape commencée', Icons.play_circle_outline, Colors.blue),
      'COMPLETED' => ('Étape terminée', Icons.check_circle_outline, Colors.green),
      'READY' => ('Prêt pour le test', Icons.flag_outlined, Colors.orange),
      'REASSESSED' => ('Réévaluation', Icons.replay, Colors.purple),
      _ => (e.eventType, Icons.circle_outlined, Colors.grey),
    };
    final parts = [
      label,
      if (e.skillName != null) e.skillName!,
      fmtDate(e.date),
    ];
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(e.title ?? e.skillName ?? label),
        subtitle: Text(parts.join(' · ')),
      ),
    );
  }
}