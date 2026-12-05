import 'package:flutter/material.dart';

import '../../models/progress_models.dart';
import '../../services/progress_history_service.dart';
import '../../widgets/async_tab.dart';

class ProgressAssessmentsTab extends StatelessWidget {
  final ProgressHistoryService service;
  const ProgressAssessmentsTab({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return AsyncTab<AssessmentHistory>(
      load: service.assessments,
      builder: (context, h) {
        final theme = Theme.of(context);
        if (h.total == 0 && h.levels.isEmpty) {
          return const [
            Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aucune évaluation pour le moment. '
                    'Passe un test depuis « Tests de compétences ».',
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
                  _mini(theme, '${h.completed}', 'Terminés'),
                  _mini(theme, '${h.levelsPassed}', 'Niveaux validés'),
                  _mini(theme, '${h.averageScore.round()} %', 'Moyenne'),
                  _mini(theme, '${h.bestScore.round()} %', 'Meilleur'),
                ],
              ),
            ),
          ),
          if (h.levels.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Niveaux',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final l in h.levels) _levelTile(theme, l),
          ],
          if (h.items.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Tests récents',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final a in h.items) _itemTile(a),
          ],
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

  Widget _levelTile(ThemeData theme, LevelStatusItem l) {
    final (label, color) = switch (l.status) {
      'PASSED' => ('Validé', Colors.green),
      'FAILED' => ('Échoué', Colors.red),
      _ => ('En cours', Colors.blue),
    };
    return Card(
      child: ListTile(
        title: Text('${l.skillName} · ${levelLabel(l.level)}'),
        subtitle: Text(
          'Listes ${l.listsDone}/${l.listsTotal} · Score ${l.score.round()} % · Essai ${l.attempt}',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ),
    );
  }

  Widget _itemTile(AssessmentItem a) {
    final done = a.status == 'COMPLETED';
    final date = a.finishedAt ?? a.startedAt;
    return Card(
      child: ListTile(
        leading: Icon(
          done ? Icons.check_circle_outline : Icons.hourglass_empty,
          color: done ? Colors.green : Colors.orange,
        ),
        title: Text(a.skillName),
        subtitle: Text(
          '${levelLabel(a.level)} · Liste ${a.listNo ?? '-'}'
              '${date == null ? '' : ' · ${fmtDate(date)}'}',
        ),
        trailing: Text(
          a.score == null ? '—' : '${a.score!.round()} %',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}