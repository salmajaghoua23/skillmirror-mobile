import 'package:flutter/material.dart';

import '../../models/progress_models.dart';
import '../../services/progress_history_service.dart';
import '../../widgets/async_tab.dart';
import '../../widgets/line_chart.dart';

class ProgressSkillsTab extends StatelessWidget {
  final ProgressHistoryService service;
  const ProgressSkillsTab({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return AsyncTab<List<SkillEvolution>>(
      load: service.skills,
      builder: (context, list) {
        if (list.isEmpty) {
          return const [
            Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aucune compétence suivie pour le moment. '
                    'Confirme ton CV et passe des tests : ton évolution apparaîtra ici.',
                textAlign: TextAlign.center,
              ),
            ),
          ];
        }
        return [for (final s in list) _SkillCard(skill: s)];
      },
    );
  }
}

class _SkillCard extends StatelessWidget {
  final SkillEvolution skill;
  const _SkillCard({required this.skill});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = skill.delta;
    final color = d > 0 ? Colors.green : (d < 0 ? Colors.red : Colors.blueGrey);
    final deltaText = d > 0 ? '+$d' : '$d';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(skill.skillName,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(deltaText,
                      style: TextStyle(
                          color: color, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${levelLabel(skill.currentLabel)} · ${skill.firstLevel} → ${skill.currentLevel}'
                  '${skill.requiredLevel == null ? '' : '  (objectif ${skill.requiredLevel})'}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (skill.currentLevel / 100).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(6),
            ),
            if (skill.points.length >= 2) ...[
              const SizedBox(height: 12),
              MiniLineChart(
                values: skill.points.map((p) => p.level.toDouble()).toList(),
                target: skill.requiredLevel?.toDouble(),
                height: 100,
              ),
              const SizedBox(height: 4),
              Text(
                'Dernière mise à jour : ${fmtDate(skill.points.last.date)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}