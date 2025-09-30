import 'package:flutter/material.dart';

class DesktopApp extends StatelessWidget {
  const DesktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Advanced Desktop Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        // Use a compact visual density for a desktop-friendly feel
        visualDensity: VisualDensity.compact,
        // Customize colors for a professional dark theme
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
          primary: Colors.deepPurpleAccent,
          secondary: Colors.tealAccent,
        ),
        // Enhance scrolling for desktop with a mouse wheel
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
      ),
      home: const DesktopDashboardScreen(),
    );
  }
}

// --- DESKTOP DASHBOARD SCREEN ---

class DesktopDashboardScreen extends StatefulWidget {
  const DesktopDashboardScreen({super.key});

  @override
  State<DesktopDashboardScreen> createState() => _DesktopDashboardScreenState();
}

class _DesktopDashboardScreenState extends State<DesktopDashboardScreen> {
  int _selectedIndex = 0;
  final List<String> _cardTitles = const [
    'System Health',
    'User Metrics',
    'Storage Usage',
    'Network Status',
    'Task Queue',
    'Log Activity',
  ];

  @override
  Widget build(BuildContext context) {
    // The main desktop layout usually consists of a fixed sidebar and an expanded content area.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel v1.2'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // Action for settings
            },
          ),
          const SizedBox(width: 16),
        ],
        elevation: 0,
      ),
      body: Row(
        children: <Widget>[
          // 1. Navigation Sidebar (using NavigationRail for a clean desktop look)
          NavigationRail(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: const <NavigationRailDestination>[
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
            ],
            // Add a separator for better visual grouping
            leading: const Padding(
              padding: EdgeInsets.only(top: 16.0, bottom: 24.0),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.deepPurple,
                child: Text('AD'),
              ),
            ),
          ),
          // 2. Vertical Divider to separate the rail from the main content
          const VerticalDivider(thickness: 1, width: 1),

          // 3. Expanded Main Content Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  _DashboardContent(cardTitles: _cardTitles),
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

  const _DashboardContent({required this.cardTitles});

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
          ),
        ),
        const SizedBox(height: 20),
        // Use GridView for responsive card layout
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              // Cards will take up a minimum width of 300px before wrapping
              maxCrossAxisExtent: 320.0,
              childAspectRatio: 3 / 2, // Aspect ratio for card size
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
            ),
            itemCount: cardTitles.length,
            itemBuilder: (context, index) {
              return _DashboardCard(title: cardTitles[index], index: index);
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

  const _DashboardCard({required this.title, required this.index});

  @override
  State<_DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<_DashboardCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    // Use MouseRegion to implement desktop hover effects (crucial for UX)
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        // The card lifts slightly and changes background on hover
        transform: Matrix4.translationValues(0, _isHovering ? -5 : 0, 0),
        decoration: BoxDecoration(
          color: _isHovering
              ? colorScheme.primary.withOpacity(0.1)
              : colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          boxShadow: _isHovering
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
            color: _isHovering ? colorScheme.primary : Colors.transparent,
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
                    Icon(_getIcon(), size: 32, color: colorScheme.secondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '12,345', // Mock data
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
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
      ),
    );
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
