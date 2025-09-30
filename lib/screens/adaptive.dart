import 'package:flutter/material.dart';

class AdaptiveApp extends StatelessWidget {
  const AdaptiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adaptive Desktop/Mobile Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        // Use a compact visual density for desktop, standard for mobile
        visualDensity: VisualDensity.adaptivePlatformDensity,
        // Customize colors for a professional dark theme
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
          primary: Colors.deepPurpleAccent,
          secondary: Colors.tealAccent,
        ),
      ),
      home: const AdaptiveDashboardScreen(),
    );
  }
}

// --- ADAPTIVE DASHBOARD SCREEN ---

// Define a breakpoint for switching between desktop and mobile navigation
const double _kMobileBreakpoint = 600.0;

class AdaptiveDashboardScreen extends StatefulWidget {
  const AdaptiveDashboardScreen({super.key});

  @override
  State<AdaptiveDashboardScreen> createState() =>
      _AdaptiveDashboardScreenState();
}

class _AdaptiveDashboardScreenState extends State<AdaptiveDashboardScreen> {
  int _selectedIndex = 0;

  final List<String> _cardTitles = const [
    'System Health',
    'User Metrics',
    'Storage Usage',
    'Network Status',
    'Task Queue',
    'Log Activity',
  ];

  final List<NavigationRailDestination> _railDestinations = const [
    NavigationRailDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: Text('Dashboard'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.analytics_outlined),
      selectedIcon: Icon(Icons.analytics),
      label: Text('Reports'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.people_alt_outlined),
      selectedIcon: Icon(Icons.people_alt),
      label: Text('Users'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.storage_outlined),
      selectedIcon: Icon(Icons.storage),
      label: Text('Data'),
    ),
  ];

  void _onNavigationChange(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Determine if we are on a wide (desktop) or narrow (mobile) screen
    final bool isWideScreen =
        MediaQuery.of(context).size.width >= _kMobileBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adaptive Admin Panel'),
        // On mobile, the actions are often more prominent
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 16),
        ],
        elevation: 0,
      ),

      // 1. Mobile Navigation: Use BottomNavigationBar for narrow screens
      bottomNavigationBar: !isWideScreen
          ? BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onNavigationChange,
              items: _railDestinations.map((destination) {
                // Convert NavigationRailDestination to BottomNavigationBarItem
                return BottomNavigationBarItem(
                  icon: destination.icon,
                  label: (destination.label as Text).data,
                  activeIcon: destination.selectedIcon,
                );
              }).toList(),
              type: BottomNavigationBarType.fixed, // Use fixed for clarity
              backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant,
            )
          : null, // No bottom navigation for wide screens

      body: Row(
        children: <Widget>[
          // 2. Desktop Navigation: Use NavigationRail for wide screens
          if (isWideScreen)
            NavigationRail(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onNavigationChange,
              labelType: NavigationRailLabelType.all,
              destinations: _railDestinations,
              leading: const Padding(
                padding: EdgeInsets.only(top: 16.0, bottom: 24.0),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.deepPurple,
                  child: Text('AD'),
                ),
              ),
            ),

          if (isWideScreen) const VerticalDivider(thickness: 1, width: 1),

          // 3. Expanded Main Content Area
          Expanded(
            child: Padding(
              // Reduce padding on mobile devices for better space utilization
              padding: EdgeInsets.all(isWideScreen ? 24.0 : 12.0),
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  _DashboardContent(
                    cardTitles: _cardTitles,
                    isMobile: !isWideScreen,
                  ),
                  const Center(
                    child: Text('Reports View', style: TextStyle(fontSize: 24)),
                  ),
                  const Center(
                    child: Text(
                      'Users Management',
                      style: TextStyle(fontSize: 24),
                    ),
                  ),
                  const Center(
                    child: Text(
                      'Data Interface',
                      style: TextStyle(fontSize: 24),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- WIDGET FOR DASHBOARD CONTENT (Sub-View) ---
class _DashboardContent extends StatelessWidget {
  final List<String> cardTitles;
  final bool isMobile;

  const _DashboardContent({required this.cardTitles, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
            // Reduce font size slightly for mobile
            fontSize: isMobile ? 24 : 34,
          ),
        ),
        const SizedBox(height: 20),

        Expanded(
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              // On mobile, max extent is small, effectively forcing 1 column
              // On desktop, cards take up a minimum width of 300px
              maxCrossAxisExtent: isMobile ? 400.0 : 320.0,
              childAspectRatio: isMobile
                  ? 4 / 2.5
                  : 3 / 2, // Taller cards on mobile
              crossAxisSpacing: isMobile ? 12 : 24,
              mainAxisSpacing: isMobile ? 12 : 24,
            ),
            itemCount: cardTitles.length,
            itemBuilder: (context, index) {
              // Note: We intentionally keep the MouseRegion in the card.
              // It will simply be ignored on mobile devices, providing a desktop-first UX.
              return _DashboardCard(
                title: cardTitles[index],
                index: index,
                isMobile: isMobile,
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- WIDGET FOR INDIVIDUAL DASHBOARD CARD (Advanced UI element) ---
class _DashboardCard extends StatefulWidget {
  final String title;
  final int index;
  final bool isMobile;

  const _DashboardCard({
    required this.title,
    required this.index,
    required this.isMobile,
  });

  @override
  State<_DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<_DashboardCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    // Only use MouseRegion if not on mobile (to enable desktop hover effects)
    Widget cardContent = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      // The card lifts slightly only when hovering on desktop
      transform: Matrix4.translationValues(
        0,
        _isHovering && !widget.isMobile ? -5 : 0,
        0,
      ),
      decoration: BoxDecoration(
        color: _isHovering && !widget.isMobile
            ? colorScheme.primary.withOpacity(0.1)
            : colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        boxShadow: _isHovering && !widget.isMobile
            ? [
                BoxShadow(
                  color: colorScheme.primary.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
        border: Border.all(
          color: _isHovering && !widget.isMobile
              ? colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () {
          // Handle card click action
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _getIcon(),
                    size: widget.isMobile ? 28 : 32,
                    color: colorScheme.secondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                        fontSize: widget.isMobile
                            ? 18
                            : 22, // Smaller title on mobile
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '12,345', // Mock data
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                  fontSize: widget.isMobile ? 32 : 40, // Adjust data size
                ),
              ),
              Text(
                _getSubtitle(),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );

    // Apply MouseRegion only on non-mobile screens
    if (!widget.isMobile) {
      return MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
        child: cardContent,
      );
    }

    return cardContent;
  }

  IconData _getIcon() {
    switch (widget.index % 6) {
      case 0:
        return Icons.monitor_heart_outlined;
      case 1:
        return Icons.groups_outlined;
      case 2:
        return Icons.sd_storage_outlined;
      case 3:
        return Icons.signal_cellular_alt;
      case 4:
        return Icons.queue_outlined;
      case 5:
        return Icons.timeline;
      default:
        return Icons.info_outline;
    }
  }

  String _getSubtitle() {
    switch (widget.index % 6) {
      case 0:
        return 'Last 24 hours uptime';
      case 1:
        return 'New signups this month';
      case 2:
        return 'TB of total storage used';
      case 3:
        return 'Average ping latency';
      case 4:
        return 'Items pending processing';
      case 5:
        return 'Critical log events';
      default:
        return 'Data point description';
    }
  }
}
