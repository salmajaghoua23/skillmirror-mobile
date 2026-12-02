import 'package:flutter/material.dart';

import '../../models/job_match.dart';
import '../../models/job_offer.dart' show OfferLabels;
import '../../services/matching_service.dart';
import '../../widgets/match_badge.dart';
import 'job_match_detail_screen.dart';

class RecommendedJobsScreen extends StatefulWidget {
  const RecommendedJobsScreen({super.key});

  @override
  State<RecommendedJobsScreen> createState() => _RecommendedJobsScreenState();
}

class _RecommendedJobsScreenState extends State<RecommendedJobsScreen> {
  final _service = MatchingService();

  List<JobMatch> _items = [];
  bool _loading = true;
  String? _error;
  int _minScore = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items =
      refresh ? await _service.refresh() : await _service.offers();
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<JobMatch> get _visible =>
      _items.where((m) => m.matchScore >= _minScore).toList();

  Future<void> _open(JobMatch m) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => JobMatchDetailScreen(match: m)),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offres recommandées'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            onPressed: _loading ? null : () => _load(refresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              children: [
                for (final f in const [
                  (0, 'Toutes'),
                  (50, '≥ 50 %'),
                  (75, '≥ 75 %'),
                ])
                  ChoiceChip(
                    label: Text(f.$2),
                    selected: _minScore == f.$1,
                    onSelected: (_) => setState(() => _minScore = f.$1),
                  ),
              ],
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }
    final items = _visible;
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Aucune offre ne correspond pour le moment.\n'
                'Complète ton profil, confirme ton CV et passe des tests '
                'pour améliorer tes correspondances.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _card(items[i]),
      ),
    );
  }

  Widget _card(JobMatch m) {
    final theme = Theme.of(context);
    final sub = [
      if (m.companyName != null) m.companyName!,
      if (m.location != null && m.location!.isNotEmpty) m.location!,
      if (m.remote) 'Télétravail',
      OfferLabels.contractTypes[m.contractType] ?? m.contractType ?? '',
    ].where((s) => s.isNotEmpty).join(' · ');

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _open(m),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(m.title,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  MatchBadge(score: m.matchScore),
                ],
              ),
              if (sub.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(sub,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ],
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: m.matchScore / 100,
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
                color: MatchBadge.colorFor(m.matchScore),
              ),
              if (m.missingSkills.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('À acquérir : ${m.missingSkills.take(3).join(', ')}',
                    style: theme.textTheme.bodySmall),
              ],
              if (m.applied) ...[
                const SizedBox(height: 6),
                Text('✓ Candidature envoyée',
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.green, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}