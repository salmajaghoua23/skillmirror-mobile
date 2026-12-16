import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../screens/settings_screen.dart';
import '../services/auth_service.dart';
import '../services/push_notification_service.dart';

/// Permet aux pages d'un onglet de piloter le shell (ouvrir le menu, changer d'onglet).
class ShellController {
  ShellController(this._goTo, this._openMenu);
  final void Function(int) _goTo;
  final VoidCallback _openMenu;

  void goTo(int index) => _goTo(index);
  void openMenu() => _openMenu();
}

/// Un onglet de la barre de navigation du bas.
class NavDest {
  const NavDest({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
    this.badge,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function(ShellController controller) builder;

  /// Compteur affiché en pastille sur l'icône (ex. messages non lus).
  final ValueListenable<int>? badge;
}

/// Une entrée du menu latéral.
class MenuEntry {
  const MenuEntry(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final void Function(BuildContext context) onTap;
}

/// Ouvre un écran par-dessus le shell puis rafraîchit les compteurs.
Future<void> pushScreen(BuildContext context, Widget screen) async {
  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  PushNotificationService.refreshUnread();
}

/// Coque commune : barre de navigation en bas + menu latéral.
class RoleShell extends StatefulWidget {
  const RoleShell({
    super.key,
    required this.roleLabel,
    required this.roleIcon,
    required this.destinations,
    required this.menuEntries,
  });

  final String roleLabel;
  final IconData roleIcon;
  final List<NavDest> destinations;
  final List<MenuEntry> menuEntries;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _index = 0;
  late final List<bool> _built =
  List<bool>.generate(widget.destinations.length, (i) => i == 0);
  late final ShellController _controller =
  ShellController(_goTo, () => _scaffoldKey.currentState?.openDrawer());

  void _goTo(int i) {
    if (i == _index) return;
    setState(() {
      _index = i;
      _built[i] = true;
    });
    PushNotificationService.refreshUnread();
  }

  Widget _icon(NavDest d, bool selected) {
    final icon = Icon(selected ? d.selectedIcon : d.icon);
    final badge = d.badge;
    if (badge == null) return icon;
    return ValueListenableBuilder<int>(
      valueListenable: badge,
      builder: (_, n, __) => Badge(
        isLabelVisible: n > 0,
        smallSize: 9,
        child: icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(0); // retour => onglet Accueil
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildDrawer(context),
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < widget.destinations.length; i++)
              _built[i]
                  ? widget.destinations[i].builder(_controller)
                  : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _goTo,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 66,
          backgroundColor: cs.surface,
          indicatorColor: cs.primaryContainer,
          destinations: [
            for (final d in widget.destinations)
              NavigationDestination(
                icon: _icon(d, false),
                selectedIcon: _icon(d, true),
                label: d.label,
              ),
          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    void closeThen(void Function(BuildContext) action) {
      Navigator.of(context).pop(); // ferme le drawer
      action(context);
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primary, cs.tertiary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: cs.onPrimary.withOpacity(0.18),
                    child: Icon(widget.roleIcon, color: cs.onPrimary),
                  ),
                  const SizedBox(height: 12),
                  Text('SkillMirror',
                      style: t.titleLarge?.copyWith(
                          color: cs.onPrimary, fontWeight: FontWeight.w800)),
                  Text('Espace ${widget.roleLabel.toLowerCase()}',
                      style: t.bodyMedium
                          ?.copyWith(color: cs.onPrimary.withOpacity(0.85))),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final e in widget.menuEntries)
                    ListTile(
                      leading: Icon(e.icon),
                      title: Text(e.label),
                      onTap: () => closeThen(e.onTap),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Apparence'),
              onTap: () => closeThen((c) => pushScreen(c, const SettingsScreen())),
            ),
            ListTile(
              leading: Icon(Icons.logout, color: cs.error),
              title: Text('Déconnexion', style: TextStyle(color: cs.error)),
              onTap: () {
                Navigator.of(context).pop();
                AuthService().signOut();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Tuile d'accès rapide (icône colorée + titre + sous-titre), avec animation d'apparition.
class QuickTile extends StatelessWidget {
  const QuickTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.index = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int index;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: child),
      ),
      child: Material(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 22, color: cs.onPrimaryContainer),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bandeau d'en-tête dégradé utilisé en haut des pages d'accueil.
class GradientHeader extends StatelessWidget {
  const GradientHeader({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, cs.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: t.headlineSmall
                  ?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: t.bodyMedium?.copyWith(color: cs.onPrimary.withOpacity(0.9))),
        ],
      ),
    );
  }
}