import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../screens/settings_screen.dart';
import '../services/auth_service.dart';
import '../services/push_notification_service.dart';
import 'dash_widgets.dart';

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
      builder: (_, n, __) =>
          Badge(isLabelVisible: n > 0, smallSize: 9, child: icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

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
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.cardBorder)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTo,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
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
              decoration: const BoxDecoration(gradient: heroGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Icon(widget.roleIcon, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text('SkillMirror',
                      style: t.titleLarge?.copyWith(
                          color: Colors.white, fontWeight: FontWeight.w800)),
                  Text('Espace ${widget.roleLabel.toLowerCase()}',
                      style: t.bodyMedium
                          ?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final e in widget.menuEntries)
                    ListTile(
                      leading: Icon(e.icon, color: AppColors.primary),
                      title: Text(e.label),
                      onTap: () => closeThen(e.onTap),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.palette_outlined, color: AppColors.primary),
              title: const Text('Apparence'),
              onTap: () => closeThen((c) => pushScreen(c, const SettingsScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Déconnexion',
                  style: TextStyle(color: AppColors.danger)),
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