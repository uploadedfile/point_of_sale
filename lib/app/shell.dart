import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'about_screen.dart';
import '../features/customers/presentation/customer_screen.dart';
import '../features/products/presentation/product_screen.dart';
import '../features/sales/presentation/sale_screen.dart';
import '../features/sales/presentation/cash_screen.dart';
import '../features/reports/presentation/home_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/movements/presentation/movement_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  final _showMoreHeaderLogo = ValueNotifier<bool>(false);
  bool _hideSidebarBrand = false;
  bool _showSidebarPf = false;
  final _sidebarBrandKey = GlobalKey();
  final _moreHeaderLogoKey = GlobalKey();

  late final _pages = [
    HomeScreen(),
    SaleScreen(),
    CustomerScreen(),
    _MorePage(logoKey: _moreHeaderLogoKey, showLogo: _showMoreHeaderLogo),
  ];

  @override
  void dispose() {
    _showMoreHeaderLogo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useSideNavigation = constraints.maxWidth >= 850;
        return Scaffold(
          body: Row(
            children: [
              if (useSideNavigation)
                _GlassSideBar(
                  selectedIndex: _selectedIndex,
                  brandKey: _sidebarBrandKey,
                  hideBrand: _hideSidebarBrand,
                  showPf: _showSidebarPf,
                  onSelected: (index) => _selectPage(index, true),
                )
              else
                const SizedBox.shrink(),
              Expanded(
                child: _AnimatedPageStack(
                  index: _selectedIndex,
                  children: _pages,
                ),
              ),
            ],
          ),
          bottomNavigationBar: useSideNavigation
              ? null
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(36),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                        child: DecoratedBox(
                          decoration: _glassDecoration(context, 36),
                          child: _GlassTabBar(
                            selectedIndex: _selectedIndex,
                            onSelected: (index) => _selectPage(index, false),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _selectPage(int index, bool sideNavigation) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
      if (index == 3) {
        _showMoreHeaderLogo.value = !sideNavigation;
        _hideSidebarBrand = sideNavigation;
        if (sideNavigation) _showSidebarPf = false;
      } else {
        _hideSidebarBrand = false;
        _showSidebarPf = false;
      }
    });
    if (index == 3 && sideNavigation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _animateBrandToMoreHeader();
      });
    }
  }

  void _animateBrandToMoreHeader() {
    if (!mounted) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    final overlayRenderObject = overlay.context.findRenderObject();
    final sourceRenderObject = _sidebarBrandKey.currentContext
        ?.findRenderObject();
    final targetRenderObject = _moreHeaderLogoKey.currentContext
        ?.findRenderObject();
    if (overlayRenderObject is! RenderBox ||
        sourceRenderObject is! RenderBox ||
        targetRenderObject is! RenderBox ||
        !sourceRenderObject.hasSize ||
        !targetRenderObject.hasSize) {
      return;
    }

    final sourceRect =
        sourceRenderObject.localToGlobal(
          Offset.zero,
          ancestor: overlayRenderObject,
        ) &
        sourceRenderObject.size;
    final targetRect =
        targetRenderObject.localToGlobal(
          Offset.zero,
          ancestor: overlayRenderObject,
        ) &
        targetRenderObject.size;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _BrandFlight(
        sourceRect: sourceRect,
        targetRect: targetRect,
        onCompleted: () {
          if (mounted) {
            setState(() {
              _hideSidebarBrand = false;
              _showSidebarPf = true;
            });
            _showMoreHeaderLogo.value = true;
          }
          if (entry.mounted) entry.remove();
        },
      ),
    );
    overlay.insert(entry);
  }
}

class _AnimatedPageStack extends StatelessWidget {
  const _AnimatedPageStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: List.generate(children.length, (pageIndex) {
          final isSelected = pageIndex == index;
          final direction = pageIndex < index ? -1.0 : 1.0;
          return Positioned.fill(
            child: IgnorePointer(
              ignoring: !isSelected,
              child: Semantics(
                hidden: !isSelected,
                child: AnimatedSlide(
                  offset: isSelected
                      ? Offset.zero
                      : Offset(direction * 0.035, 0),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: isSelected ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: children[pageIndex],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

BoxDecoration _glassDecoration(BuildContext context, double radius) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final base = isDark ? const Color(0xD9172220) : const Color(0xBFFFFFFF);
  final border = isDark
      ? const Color(0x26FFFFFF)
      : Colors.white.withValues(alpha: 0.95);
  return BoxDecoration(
    color: base,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: border, width: 1.4),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.center,
      colors: [
        isDark ? const Color(0xF21B2724) : Colors.white.withValues(alpha: 0.94),
        isDark ? const Color(0xCC101715) : Colors.white.withValues(alpha: 0.60),
      ],
    ),
    boxShadow: [
      BoxShadow(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
        blurRadius: 32,
        offset: const Offset(0, 10),
      ),
      const BoxShadow(
        color: Color(0xBFFFFFFF),
        blurRadius: 1,
        offset: Offset(0, -1),
      ),
    ],
  );
}

class _GlassSideBar extends StatelessWidget {
  const _GlassSideBar({
    required this.selectedIndex,
    required this.brandKey,
    required this.hideBrand,
    required this.showPf,
    required this.onSelected,
  });

  final int selectedIndex;
  final GlobalKey brandKey;
  final bool hideBrand;
  final bool showPf;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      right: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Container(
              width: 96,
              decoration: _glassDecoration(context, 30),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                    child: Opacity(
                      opacity: hideBrand ? 0 : 1,
                      child: SizedBox(
                        key: brandKey,
                        width: 48,
                        height: 48,
                        child: showPf
                            ? const _BrandMark()
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/branding/punto_fresco_icon.png',
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  semanticLabel: 'Punto Fresco',
                                ),
                              ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, _) {
                        const itemHeight = 72.0;
                        final indicatorTop =
                            itemHeight * selectedIndex + (itemHeight - 58) / 2;
                        return Stack(
                          children: [
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 520),
                              curve: Curves.easeOutBack,
                              top: indicatorTop,
                              left: 8,
                              right: 8,
                              height: 58,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.98),
                                      scheme.primaryContainer.withValues(
                                        alpha: 0.92,
                                      ),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.98),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: scheme.primary.withValues(
                                        alpha: 0.16,
                                      ),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Column(
                              children: List.generate(
                                _GlassTabBar.tabs.length,
                                (index) {
                                  final tab = _GlassTabBar.tabs[index];
                                  final selected = selectedIndex == index;
                                  return SizedBox(
                                    height: itemHeight,
                                    child: Semantics(
                                      button: true,
                                      selected: selected,
                                      label: tab.label,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(28),
                                        onTap: () => onSelected(index),
                                        child: Center(
                                          child: AnimatedScale(
                                            duration: const Duration(
                                              milliseconds: 260,
                                            ),
                                            curve: Curves.easeOutBack,
                                            scale: selected ? 1.06 : 1,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  selected
                                                      ? tab.activeIcon
                                                      : tab.icon,
                                                  color: selected
                                                      ? scheme.primary
                                                      : scheme.onSurfaceVariant,
                                                  size: 22,
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  tab.label,
                                                  style: TextStyle(
                                                    color: selected
                                                        ? scheme.primary
                                                        : scheme
                                                              .onSurfaceVariant,
                                                    fontSize: 10,
                                                    fontWeight: selected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassTabBar extends StatelessWidget {
  const _GlassTabBar({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const tabs = [
    (
      label: 'Inicio',
      icon: Icons.house_outlined,
      activeIcon: Icons.house_rounded,
    ),
    (
      label: 'Vender',
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag,
    ),
    (label: 'Clientes', icon: Icons.person_outline, activeIcon: Icons.person),
    (
      label: 'Más',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = constraints.maxWidth / tabs.length;
        final indicatorWidth = itemWidth - 10;
        final indicatorLeft = itemWidth * selectedIndex + 5;

        return SizedBox(
          height: 70,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutBack,
                left: indicatorLeft,
                top: 6,
                width: indicatorWidth,
                height: 58,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.98),
                        scheme.primaryContainer.withValues(alpha: 0.92),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.98),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.20),
                        blurRadius: 18,
                        spreadRadius: 1,
                        offset: const Offset(0, 5),
                      ),
                      const BoxShadow(
                        color: Color(0xAFFFFFFF),
                        blurRadius: 2,
                        offset: Offset(0, -1),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(tabs.length, (index) {
                  final tab = tabs[index];
                  final selected = selectedIndex == index;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label: tab.label,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(32),
                        onTap: () => onSelected(index),
                        child: SizedBox(
                          height: 70,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutBack,
                                scale: selected ? 1.08 : 1,
                                child: Icon(
                                  selected ? tab.activeIcon : tab.icon,
                                  color: selected
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant.withValues(
                                          alpha: 0.78,
                                        ),
                                  size: 23,
                                ),
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                child: selected
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 1),
                                        child: Text(
                                          tab.label,
                                          style: TextStyle(
                                            color: scheme.primary,
                                            fontSize: 10,
                                            height: 1.1,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      )
                                    : const SizedBox(height: 0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BrandFlight extends StatefulWidget {
  const _BrandFlight({
    required this.sourceRect,
    required this.targetRect,
    required this.onCompleted,
  });

  final Rect sourceRect;
  final Rect targetRect;
  final VoidCallback onCompleted;

  @override
  State<_BrandFlight> createState() => _BrandFlightState();
}

class _BrandFlightState extends State<_BrandFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onCompleted();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final progress = _progress.value;
        final rect = Rect.lerp(widget.sourceRect, widget.targetRect, progress)!;
        final iconOpacity = (1 - progress / 0.72).clamp(0.0, 1.0);
        final logoOpacity = ((progress - 0.28) / 0.72).clamp(0.0, 1.0);
        return Positioned.fromRect(
          rect: rect,
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                20 * progress + 12 * (1 - progress),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: iconOpacity,
                    child: Image.asset(
                      'assets/branding/punto_fresco_icon.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Opacity(
                    opacity: logoOpacity,
                    child: Image.asset(
                      'assets/branding/punto_fresco_logo.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.96),
                scheme.primaryContainer.withValues(alpha: 0.76),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.98),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.16),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'PF',
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              Positioned(
                right: 7,
                bottom: 6,
                child: Icon(
                  Icons.eco_rounded,
                  color: scheme.tertiary,
                  size: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MorePage extends StatelessWidget {
  const _MorePage({required this.logoKey, required this.showLogo});

  final GlobalKey logoKey;
  final ValueListenable<bool> showLogo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Más')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1200 / 360,
              child: ValueListenableBuilder<bool>(
                valueListenable: showLogo,
                builder: (context, visible, child) =>
                    Opacity(opacity: visible ? 1 : 0, child: child),
                child: Image.asset(
                  key: logoKey,
                  'assets/branding/punto_fresco_logo.png',
                  fit: BoxFit.cover,
                  semanticLabel: 'Punto Fresco: ventas, inventario y cuentas',
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('GESTIÓN', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.inventory_2_outlined,
            title: 'Inventario',
            subtitle: 'Productos, precios y existencias',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProductScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Caja',
            subtitle: 'Ventas y gastos',
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const CashScreen())),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.history,
            title: 'Movimientos',
            subtitle: 'Historial general y corrección de registros',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MovementScreen()),
            ),
          ),
          const SizedBox(height: 24),
          Text('APLICACIÓN', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.settings_outlined,
            title: 'Configuración',
            subtitle: 'Respaldo, restauración y tasa de cambio',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.info_outline,
            title: 'Acerca de',
            subtitle: 'Autor, colaboraciones y créditos de la app',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.10),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
