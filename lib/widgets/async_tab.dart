import 'package:flutter/material.dart';

/// Onglet qui charge ses données (Future), gère le chargement, l'erreur et le « tirer pour actualiser ».
/// [builder] renvoie la liste des widgets à afficher.
class AsyncTab<T> extends StatefulWidget {
  final Future<T> Function() load;
  final List<Widget> Function(BuildContext context, T data) builder;

  const AsyncTab({super.key, required this.load, required this.builder});

  @override
  State<AsyncTab<T>> createState() => _AsyncTabState<T>();
}

class _AsyncTabState<T> extends State<AsyncTab<T>>
    with AutomaticKeepAliveClientMixin {
  late Future<T> _future = widget.load();

  @override
  bool get wantKeepAlive => true;

  Future<void> _reload() async {
    final f = widget.load();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(snap.error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _reload, child: const Text('Réessayer')),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: widget.builder(context, snap.data as T),
          ),
        );
      },
    );
  }
}