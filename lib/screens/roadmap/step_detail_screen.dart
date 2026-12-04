import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/assessment.dart';
import '../../models/roadmap.dart';
import '../../services/assessment_service.dart';
import '../../services/roadmap_service.dart';
import '../assessment/quiz_screen.dart';
import '../assessment/result_screen.dart';

/// Détail d'une étape : ressources à suivre, progression, bouton « Ready ».
class StepDetailScreen extends StatefulWidget {
  final RoadmapStep step;
  const StepDetailScreen({super.key, required this.step});

  @override
  State<StepDetailScreen> createState() => _StepDetailScreenState();
}

class _StepDetailScreenState extends State<StepDetailScreen> {
  final _svc = RoadmapService();
  late RoadmapStep _step = widget.step;
  bool _busy = false;

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _apply(Roadmap r) {
    final found = r.steps.where((s) => s.id == _step.id);
    if (found.isNotEmpty && mounted) setState(() => _step = found.first);
  }

  Future<void> _refresh() async {
    try {
      _apply(await _svc.get());
    } catch (e) {
      if (mounted) _toast(e.toString());
    }
  }

  Future<void> _toggle(RoadmapResource r, bool value) async {
    if (_step.status != 'IN_PROGRESS') return;
    try {
      _apply(await _svc.tick(r.id, value));
    } catch (e) {
      if (mounted) _toast(e.toString());
    }
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) _toast('Impossible d’ouvrir le lien.');
  }

  /// « Ready » : lance le test du niveau (5 listes), puis met l'étape à jour.
  Future<void> _ready() async {
    setState(() => _busy = true);
    String? skill;
    String? lvl;
    try {
      final r = await _svc.ready(_step.id);
      skill = r['skillId'] as String;
      lvl = r['level'] as String;
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _toast(e.toString());
      }
      return;
    }
    if (mounted) setState(() => _busy = false);

    final tests = AssessmentService();
    while (skill != null && lvl != null) {
      final QuizSession session;
      try {
        session = await tests.start(skill, lvl);
      } catch (e) {
        if (mounted) _toast(e.toString());
        break;
      }
      if (!mounted) return;
      final assessmentId = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => QuizScreen(session: session)),
      );
      if (!mounted) return;
      if (assessmentId == null) break; // test abandonné

      final next = await Navigator.of(context).push<NextTest>(
        MaterialPageRoute(builder: (_) => ResultScreen(assessmentId: assessmentId)),
      );
      if (!mounted) return;
      if (next != null && next.restart) {
        await tests.restart(next.skillId, next.level);
      }
      skill = next?.skillId;
      lvl = next?.level;
    }
    await _refresh();
  }

  IconData _typeIcon(String t) => switch (t) {
    'VIDEO' => Icons.play_circle_outline,
    'COURSE' => Icons.school_outlined,
    'DOC' => Icons.description_outlined,
    _ => Icons.article_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final s = _step;
    final level = AssessmentLabels.levels[s.level] ?? s.level;
    final active = s.status == 'IN_PROGRESS';
    return Scaffold(
      appBar: AppBar(title: Text('${s.skill} · $level')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progression : ${s.progress} %',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: s.progress / 100, minHeight: 8),
                  const SizedBox(height: 8),
                  Text('${s.doneCount} / ${s.totalCount} ressources terminées'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _statusMessage(s),
          const SizedBox(height: 8),
          Text('Ressources',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          for (final r in s.resources)
            Card(
              child: ListTile(
                leading: Checkbox(
                  value: r.done,
                  onChanged: active ? (v) => _toggle(r, v ?? false) : null,
                ),
                title: Text(r.title),
                subtitle: Row(
                  children: [
                    Icon(_typeIcon(r.type), size: 14),
                    const SizedBox(width: 4),
                    Text(r.durationMin == null ? r.type : '${r.type} · ${r.durationMin} min'),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.open_in_new),
                  tooltip: 'Ouvrir',
                  onPressed: () => _open(r.url),
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (active)
            FilledButton.icon(
              onPressed: (s.ready && !_busy) ? _ready : null,
              icon: _busy
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.flag),
              label: Text(s.ready ? 'Ready : passer le test' : 'Terminez toutes les ressources'),
            ),
        ],
      ),
    );
  }

  Widget _statusMessage(RoadmapStep s) {
    String? text;
    IconData icon = Icons.info_outline;
    if (s.status == 'DONE') {
      text = 'Étape validée. Bravo !';
      icon = Icons.check_circle;
    } else if (s.levelStatus == 'FAILED') {
      text = 'Score global insuffisant au dernier essai. Révisez les ressources, '
          'puis refaites le test.';
    } else if (s.levelStatus == 'IN_PROGRESS' && s.listsDone > 0) {
      text = 'Test en cours : ${s.listsDone}/${s.nbLists} listes terminées. '
          'Appuyez sur « Ready » pour continuer.';
    } else if (s.ready) {
      text = 'Vous avez tout terminé. Passez le test pour valider cette étape.';
    }
    if (text == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}