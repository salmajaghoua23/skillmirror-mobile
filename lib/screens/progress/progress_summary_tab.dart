import 'package:flutter/material.dart';

import '../../models/progress_models.dart';
import '../../services/progress_history_service.dart';
import '../../widgets/async_tab.dart';
import '../../widgets/line_chart.dart';

class ProgressSummaryTab extends StatelessWidget {
  final ProgressHistoryService service;
  const ProgressSummaryTab({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return AsyncTab<ProgressOverview>(
      load: service.overview,
      builder: (context, o) => [
        _stats(o),
        const SizedBox(height: 16),
        _scoreCard(context, o.score),
        const SizedBox(height: 16),
        _goalCard(context, o.goal),
      ],
    );
  }

  Widget _stats(ProgressOverview o) {
    final s = o.summary;
    final tiles = <Widget>[
      _StatTile(
        icon: Icons.speed,
        value: '${o.score.current.round()}',
        label: 'Score actuel (${fmtDelta(o.score.delta)})',
      ),
      _StatTile(
        icon: Icons.quiz_outlined,
        value: '${s.assessmentsDone}',
        label: 'Tests terminés',
      ),
      _StatTile(
        icon: Icons.verified_outlined,
        value: '${s.levelsPassed}',
        label: 'Niveaux validés',
      ),
      _StatTile(
        icon: Icons.percent,
        value: '${s.averageAssessmentScore.round()} %',
        label: 'Moyenne des tests',
      ),
      _StatTile(
        icon: Icons.trending_up,
        value: '${s.skillsImproved}',
        label: 'Compétences améliorées',
      ),
      _StatTile(
        icon: Icons.school_outlined,
        value: '${s.trainingsCompleted}',
        label: 'Étapes terminées',
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: tiles,
    );
  }

  Widget _scoreCard(BuildContext context, ScoreHistory h) {
    final theme = Theme.of(context);
    final (icon, color) = switch (h.trend) {
      'UP' => (Icons.trending_up, Colors.green),
      'DOWN' => (Icons.trending_down, Colors.red),
      _ => (Icons.trending_flat, Colors.blueGrey),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Évolution du score',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Icon(icon, color: color),
              ],
            ),
            const SizedBox(height: 12),
            if (h.points.length >= 2)
              MiniLineChart(values: h.points.map((p) => p.global).toList())
            else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Le graphique apparaîtra après ta prochaine mise à jour '
                      '(test, CV, formation).',
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Début ${h.first.round()}  →  Maintenant ${h.current.round()} '
                  '(${fmtDelta(h.delta)})  ·  Meilleur ${h.best.round()}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _goalCard(BuildContext context, GoalProgress g) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: g.total == 0
            ? const Text('Aucun objectif analysé pour le moment. '
            'Renseigne ton objectif professionnel et lance l’analyse '
            'depuis « Mon score ».')
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Objectif : ${g.targetRole}',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (g.currentPercent / 100).clamp(0.0, 1.0),
              minHeight: 10,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 6),
            Text(
              '${g.currentPercent.toStringAsFixed(1)} %  ·  '
                  '${g.reached}/${g.total} compétences atteintes  ·  '
                  '${fmtDelta(g.delta)} depuis le début',
              style: theme.textTheme.bodySmall,
            ),
            if (g.points.length >= 2) ...[
              const SizedBox(height: 12),
              MiniLineChart(
                values: g.points.map((p) => p.percent).toList(),
                height: 110,
                color: Colors.teal,
              ),
            ],
            if (g.remaining.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Il reste à progresser',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              for (final r in g.remaining)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(child: Text(r.skillName)),
                      Text('${r.currentLevel}/${r.requiredLevel}',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _StatTile({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  Text(label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}