import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'form_validators.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://eukkhlbgmcnhstdfmeea.supabase.co',
    publishableKey: 'sb_publishable_lEJEIHL2_d22-lQFfSLEig_J60MEAEC',
  );
  runApp(const MyTrendingWebApp());
}

final supabase = Supabase.instance.client;

const List<Map<String, String>> _ascaBuiltInGalleryAssets = [
  {'path': 'assets/Home_page.jpg', 'name': 'Home_page'},
  {
    'path': 'assets/The Chair and his Vice.jpg',
    'name': 'The Chair and his Vice',
  },
  {'path': 'assets/Ardaita.jpg', 'name': 'Ardaita'},
  {'path': 'assets/ASCA.jpg', 'name': 'New logo'},
  {'path': 'assets/Finance Team.jpg', 'name': 'Finance Team'},
  {'path': 'assets/Legal Team.jpg', 'name': 'Legal Team'},
  {'path': 'assets/Operational Team.jpg', 'name': 'Operational Team'},
  {'path': 'assets/Public relations team.jpg', 'name': 'Public relations team'},
  {'path': 'assets/Team Adama.jpg', 'name': 'Team Adama'},
  {'path': 'assets/Team Addis Ababa (2).jpg', 'name': 'Team Addis Ababa (2)'},
  {'path': 'assets/Team Addis Ababa.jpg', 'name': 'Team Addis Ababa'},
  {'path': 'assets/Team Adraita.jpg', 'name': 'Team Adraita'},
  {'path': 'assets/Team Ardaita (2).jpg', 'name': 'Team Ardaita (2)'},
  {'path': 'assets/Team Ardaita.jpg', 'name': 'Team Ardaita'},
  {'path': 'assets/Team Assela.jpg', 'name': 'Team Assela'},
  {'path': 'assets/Team Hawasa.jpg', 'name': 'Team Hawasa'},
];

class MyTrendingWebApp extends StatelessWidget {
  const MyTrendingWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ardaita and Surrounding Charity Association',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          primary: const Color(0xFF2E7D32),
          secondary: const Color(0xFF1B5E20),
          surface: const Color(0xFFFCF7EE),
        ),
        scaffoldBackgroundColor: const Color(0xFFFCF7EE),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2E7D32),
          foregroundColor: Colors.white,
          elevation: 2,
          titleSpacing: 20,
          toolbarHeight: 74,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.w800,
            fontSize: 48,
            letterSpacing: -0.8,
          ),
          displayMedium: TextStyle(
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.w800,
            fontSize: 32,
            letterSpacing: -0.6,
          ),
          titleLarge: TextStyle(
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            height: 1.58,
            color: Color(0xFF1F2A1F),
          ),
        ),
        dividerColor: Colors.green.shade200,
      ),
      home: const MainLayout(),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class HoverableFloatingMenu extends StatefulWidget {
  final Widget child;
  const HoverableFloatingMenu({super.key, required this.child});

  @override
  State<HoverableFloatingMenu> createState() => _HoverableFloatingMenuState();
}

class _HoverableFloatingMenuState extends State<HoverableFloatingMenu> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovering ? -2 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: _isHovering
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

class HoverDropdownItem {
  final String label;
  final VoidCallback onPressed;

  const HoverDropdownItem({required this.label, required this.onPressed});
}

class HoverDropdownMenu extends StatefulWidget {
  final String label;
  final bool isSelected;
  final List<HoverDropdownItem> items;

  const HoverDropdownMenu({
    super.key,
    required this.label,
    required this.isSelected,
    required this.items,
  });

  @override
  State<HoverDropdownMenu> createState() => _HoverDropdownMenuState();
}

class _HoverDropdownMenuState extends State<HoverDropdownMenu> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  Timer? _closeTimer;

  void _cancelClose() {
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _scheduleClose() {
    _cancelClose();
    _closeTimer = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        _close();
      }
    });
  }

  void _close() {
    _cancelClose();
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) {
      setState(() => _isOpen = false);
    }
  }

  void _open() {
    if (_overlayEntry != null) return;

    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          width: 220,
          child: CompositedTransformFollower(
            link: _layerLink,
            offset: const Offset(0, 42),
            child: MouseRegion(
              onEnter: (_) => _cancelClose(),
              onExit: (_) => _scheduleClose(),
              child: Material(
                elevation: 8,
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: widget.items
                        .map(
                          (item) => InkWell(
                            onTap: () {
                              item.onPressed();
                              _close();
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Text(
                                item.label,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  @override
  Widget build(BuildContext context) {
    final trigger = HoverableFloatingMenu(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? Colors.white.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: TextStyle(
                color: widget.isSelected ? Colors.white : Colors.green.shade100,
                fontWeight: widget.isSelected
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: widget.isSelected ? Colors.white : Colors.green.shade100,
              size: 20,
            ),
          ],
        ),
      ),
    );

    return CompositedTransformTarget(
      link: _layerLink,
      child: MouseRegion(
        onEnter: (_) {
          _cancelClose();
          if (!_isOpen) _open();
        },
        onExit: (_) => _scheduleClose(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: InkWell(
            onTap: () {
              if (_isOpen) {
                _close();
              } else {
                _open();
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: trigger,
          ),
        ),
      ),
    );
  }
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  int? _aboutUsSubTab;
  int? _resourcesSubTab;
  int? _volunteerSubTab;

  List<Widget> get _pages => [
    HomePage(
      onNavigate: (index, [subTab]) {
        setState(() {
          _selectedIndex = index;
          if (index == 1) _aboutUsSubTab = subTab;
          if (index == 2) _resourcesSubTab = subTab;
          if (index == 3) _volunteerSubTab = subTab;
        });
      },
    ),
    AboutUsPage(initialSubTab: _aboutUsSubTab),
    ResourcesWrapper(initialSubTab: _resourcesSubTab),
    VolunteerWrapper(initialSubTab: _volunteerSubTab),
    const ContactUsPage(),
    const DonatePage(),
  ];

  List<Widget> _buildDesktopActions() => [
    _buildTopMenuItem(0, 'Home'),
    _buildAboutUsMenu(),
    _buildResourcesMenu(),
    _buildVolunteerMenu(),
    _buildTopMenuItem(4, 'Contact Us'),
    _buildTopMenuItem(5, 'Donate'),
    const SizedBox(width: 20),
  ];

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 980;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: isCompact ? 42 : 50,
              height: isCompact ? 42 : 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/ASCA.jpg',
                  width: isCompact ? 42 : 50,
                  height: isCompact ? 42 : 50,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (!isCompact) ...[
              const SizedBox(width: 12),
              const Text(
                'Ardaita and Surrounding Charity Association',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ],
        ),
        automaticallyImplyLeading: false,
        actions: isCompact
            ? [
                IconButton(
                  icon: const Icon(Icons.menu_rounded, color: Colors.white),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  tooltip: 'Open navigation menu',
                ),
                const SizedBox(width: 8),
              ]
            : _buildDesktopActions(),
      ),
      drawer: isCompact
          ? Drawer(
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  children: [
                    _buildDrawerItem('Home', 0),
                    ExpansionTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('About Us'),
                      initiallyExpanded: _selectedIndex == 1,
                      children: [
                        _buildDrawerSubItem('Who We Are', 1, 0),
                        _buildDrawerSubItem('What We Do', 1, 1),
                        _buildDrawerSubItem('Initiatives', 1, 2),
                      ],
                    ),
                    ExpansionTile(
                      leading: const Icon(Icons.folder_open_outlined),
                      title: const Text('Resources'),
                      initiallyExpanded: _selectedIndex == 2,
                      children: [
                        _buildDrawerSubItem('Documents', 2, 0),
                        _buildDrawerSubItem('Gallery', 2, 1),
                      ],
                    ),
                    ExpansionTile(
                      leading: const Icon(Icons.volunteer_activism_outlined),
                      title: const Text('Volunteer'),
                      initiallyExpanded: _selectedIndex == 3,
                      children: [
                        _buildDrawerSubItem('Become a Volunteer', 3, 0),
                      ],
                    ),
                    _buildDrawerItem('Contact Us', 4),
                    _buildDrawerItem('Donate', 5),
                  ],
                ),
              ),
            )
          : null,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: _pages[_selectedIndex],
      ),
    );
  }

  Widget _buildDrawerItem(String label, int index) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          color: isSelected ? const Color(0xFF2E7D32) : Colors.black87,
        ),
      ),
      selected: isSelected,
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        Navigator.of(context).pop();
      },
    );
  }

  Widget _buildDrawerSubItem(String label, int index, int subTab) {
    final currentSubTab = index == 1
        ? _aboutUsSubTab
        : index == 2
        ? _resourcesSubTab
        : _volunteerSubTab;

    final isSelected = _selectedIndex == index && currentSubTab == subTab;

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 72, right: 16),
      dense: true,
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? const Color(0xFF2E7D32) : Colors.black87,
        ),
      ),
      selected: isSelected,
      onTap: () {
        setState(() {
          _selectedIndex = index;
          if (index == 1) _aboutUsSubTab = subTab;
          if (index == 2) _resourcesSubTab = subTab;
          if (index == 3) _volunteerSubTab = subTab;
        });
        Navigator.of(context).pop();
      },
    );
  }

  Widget _buildTopMenuItem(int index, String label) {
    bool isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: HoverableFloatingMenu(
        child: TextButton(
          onPressed: () => setState(() => _selectedIndex = index),
          style: TextButton.styleFrom(
            foregroundColor: isSelected ? Colors.white : Colors.green.shade100,
            backgroundColor: isSelected
                ? Colors.white.withOpacity(0.12)
                : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            minimumSize: const Size(0, 42),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 14,
              letterSpacing: 0.12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAboutUsMenu() {
    final isSelected = _selectedIndex == 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: HoverDropdownMenu(
        label: 'About Us',
        isSelected: isSelected,
        items: [
          HoverDropdownItem(
            label: 'Who We Are',
            onPressed: () {
              setState(() {
                _selectedIndex = 1;
                _aboutUsSubTab = 0;
              });
            },
          ),
          HoverDropdownItem(
            label: 'What We Do',
            onPressed: () {
              setState(() {
                _selectedIndex = 1;
                _aboutUsSubTab = 1;
              });
            },
          ),
          HoverDropdownItem(
            label: 'Initiatives',
            onPressed: () {
              setState(() {
                _selectedIndex = 1;
                _aboutUsSubTab = 2;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResourcesMenu() {
    final isSelected = _selectedIndex == 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: HoverDropdownMenu(
        label: 'Resources',
        isSelected: isSelected,
        items: [
          HoverDropdownItem(
            label: 'Documents',
            onPressed: () {
              setState(() {
                _selectedIndex = 2;
                _resourcesSubTab = 0;
              });
            },
          ),
          HoverDropdownItem(
            label: 'Gallery',
            onPressed: () {
              setState(() {
                _selectedIndex = 2;
                _resourcesSubTab = 1;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVolunteerMenu() {
    final isSelected = _selectedIndex == 3;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: HoverDropdownMenu(
        label: 'Volunteer',
        isSelected: isSelected,
        items: [
          HoverDropdownItem(
            label: 'Become a Volunteer',
            onPressed: () {
              setState(() {
                _selectedIndex = 3;
                _volunteerSubTab = 0;
              });
            },
          ),
        ],
      ),
    );
  }
}

class ResourcesWrapper extends StatefulWidget {
  final int? initialSubTab;
  const ResourcesWrapper({super.key, this.initialSubTab});

  @override
  State<ResourcesWrapper> createState() => _ResourcesWrapperState();
}

class _ResourcesWrapperState extends State<ResourcesWrapper> {
  int? selectedSubTab;

  @override
  void initState() {
    super.initState();
    selectedSubTab = widget.initialSubTab;
  }

  @override
  void didUpdateWidget(ResourcesWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSubTab != oldWidget.initialSubTab) {
      selectedSubTab = widget.initialSubTab;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/Home_page.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.35),
                ],
              ),
            ),
          ),
        ),
        Column(
          children: [
            Expanded(
              child: selectedSubTab == null
                  ? const Center(
                      child: Text(
                        'Select a resource section to view details',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.93),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: selectedSubTab == 0
                            ? const ResourcesPage()
                            : const GalleryPage(),
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class VolunteerWrapper extends StatefulWidget {
  final int? initialSubTab;
  const VolunteerWrapper({super.key, this.initialSubTab});

  @override
  State<VolunteerWrapper> createState() => _VolunteerWrapperState();
}

class _VolunteerWrapperState extends State<VolunteerWrapper> {
  int? selectedSubTab;

  @override
  void initState() {
    super.initState();
    selectedSubTab = widget.initialSubTab;
  }

  @override
  void didUpdateWidget(VolunteerWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSubTab != oldWidget.initialSubTab) {
      selectedSubTab = widget.initialSubTab;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/Home_Page.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.35),
                ],
              ),
            ),
          ),
        ),
        Column(
          children: [
            Expanded(
              child: selectedSubTab == null
                  ? const Center(
                      child: Text(
                        'Select a section to start volunteering',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.93),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const AnimatedSwitcher(
                        duration: Duration(milliseconds: 300),
                        child: BecomeVolunteerPage(),
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class HomePage extends StatelessWidget {
  final Function(int, [int?]) onNavigate;
  const HomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Dynamic Home Hero Slideshow
          _HomeWebsiteVisuals(onNavigate: onNavigate),

          // Features/Stats Summary
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 40),
            child: Wrap(
              spacing: 32,
              runSpacing: 32,
              alignment: WrapAlignment.center,
              children: [
                _buildStatItem(
                  context,
                  Icons.people,
                  '1000+',
                  'Lives Impacted',
                ),
                _buildStatItem(
                  context,
                  Icons.school,
                  '20+',
                  'Education Programs',
                ),
                _buildStatItem(context, Icons.eco, '100+', 'Green Initiatives'),
                _buildStatItem(
                  context,
                  Icons.trending_up,
                  '24/7',
                  'Community Support',
                ),
              ],
            ),
          ),

          // Short About Section
          Container(
            padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 40),
            color: Colors.white,
            child: Column(
              children: [
                Text(
                  'Who We Are',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 24),
                const MaxWidthContainer(
                  child: Text(
                    'Ardaita and Surrounding Charity Association is a community-driven organization dedicated to fostering sustainable progress, equitable education, and accessible healthcare in the Ardaita region.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: () => onNavigate(1, 0),
                  child: const Text(
                    'Read our full story →',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Call to Action Bottom
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 40),
            decoration: BoxDecoration(color: Colors.green.shade50),
            child: Column(
              children: [
                const Text(
                  'Join us in making a difference',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () => onNavigate(4), // Contact
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 20,
                    ),
                  ),
                  child: const Text(
                    'Get Involved Today',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 40),
            color: Colors.green.shade900,
            width: double.infinity,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.green.shade900,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/ASCA.jpg',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ardaita and Surrounding Charity Association',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Empowering Communities Together',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  '© 2026 Ardaita and Surrounding Charity Association. All rights reserved.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ardaita, Ethiopia | info@ardaita-asca.org',
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, size: 48, color: Colors.green.shade700),
        const SizedBox(height: 12),
        Text(
          value,
          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
      ],
    );
  }
}

class _HomeWebsiteVisuals extends StatefulWidget {
  final Function(int, [int?]) onNavigate;

  const _HomeWebsiteVisuals({required this.onNavigate});

  @override
  State<_HomeWebsiteVisuals> createState() => _HomeWebsiteVisualsState();
}

class _HomeWebsiteVisualsState extends State<_HomeWebsiteVisuals> {
  final PageController _pageController = PageController();

  Map<String, dynamic>? _section;
  List<Map<String, dynamic>> _images = [];

  Timer? _slideshowTimer;
  int _currentIndex = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadVisuals();
  }

  Future<void> _loadVisuals() async {
    try {
      final section = await supabase
          .from('website_visual_sections')
          .select()
          .eq('section_key', 'home-featured')
          .eq('page_key', 'home')
          .eq('is_active', true)
          .eq('is_published', true)
          .maybeSingle();

      if (section == null) {
        if (mounted) {
          setState(() {
            _section = null;
            _images = [];
            _loading = false;
          });
        }
        return;
      }

      final assignments = await supabase
          .from('website_visual_images')
          .select('gallery_image_id, sort_order, caption, target_url')
          .eq('section_id', section['id'])
          .eq('is_active', true)
          .order('sort_order', ascending: true);

      final assignmentList = List<Map<String, dynamic>>.from(assignments);

      final imageIds = assignmentList
          .map((item) => item['gallery_image_id'].toString())
          .toSet()
          .toList();

      if (imageIds.isEmpty) {
        if (mounted) {
          setState(() {
            _section = section;
            _images = [];
            _loading = false;
          });
        }
        return;
      }

      final galleryRows = await supabase
          .from('gallery_images')
          .select('id, title, storage_path, is_published')
          .inFilter('id', imageIds)
          .eq('is_published', true);

      final galleryImages = List<Map<String, dynamic>>.from(galleryRows);

      final galleryById = {
        for (final image in galleryImages) image['id'].toString(): image,
      };

      final displayImages = <Map<String, dynamic>>[];

      for (final assignment in assignmentList) {
        final galleryImage =
            galleryById[assignment['gallery_image_id'].toString()];

        if (galleryImage != null) {
          displayImages.add({
            ...galleryImage,
            'caption': assignment['caption'],
            'target_url': assignment['target_url'],
          });
        }
      }

      if (!mounted) return;

      setState(() {
        _section = section;
        _images = displayImages;
        _loading = false;
      });

      _startSlideshow();
    } catch (e) {
      debugPrint('Could not load Home website visuals: $e');

      if (mounted) {
        setState(() {
          _loading = false;
          _images = [];
        });
      }
    }
  }

  void _startSlideshow() {
    _slideshowTimer?.cancel();

    if (_images.length < 2) return;

    final interval = (_section?['slideshow_interval'] as num?)?.toInt() ?? 5;

    _slideshowTimer = Timer.periodic(Duration(seconds: interval.clamp(2, 60)), (
      _,
    ) {
      if (!mounted || !_pageController.hasClients) return;

      _currentIndex = (_currentIndex + 1) % _images.length;

      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _slideshowTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    final heroHeight = isMobile ? 560.0 : 520.0;
    final horizontalPadding = isMobile ? 20.0 : 40.0;
    final headlineSize = isMobile ? 34.0 : 54.0;
    final subtitleSize = isMobile ? 16.0 : 23.0;

    final hasDynamicImages =
        !_loading && _section != null && _images.isNotEmpty;

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background: dynamic slideshow or static fallback image.
          if (hasDynamicImages)
            PageView.builder(
              controller: _pageController,
              itemCount: _images.length,
              onPageChanged: (index) {
                _currentIndex = index;
              },
              itemBuilder: (context, index) {
                final image = _images[index];

                final imageUrl = supabase.storage
                    .from('Gallery')
                    .getPublicUrl(image['storage_path'].toString());

                return Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/Home_page.jpg',
                      fit: BoxFit.cover,
                    );
                  },
                );
              },
            )
          else
            Image.asset(
              'assets/Home_page.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),

          // Dark gradient to keep the text readable.
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.72),
                    Colors.black.withOpacity(0.24),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),

          // Existing headline, description, and navigation buttons.
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: isMobile ? 16 : 32),

                    Text(
                      'Empowering ASCA Together',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: headlineSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.1,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'Unity, Development, and Sustainable Growth for our Community',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: subtitleSize,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.05,
                      ),
                    ),

                    SizedBox(height: isMobile ? 28 : 36),

                    Wrap(
                      spacing: 20,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: () => widget.onNavigate(1, 2),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 20 : 32,
                              vertical: isMobile ? 14 : 20,
                            ),
                            textStyle: TextStyle(
                              fontSize: isMobile ? 14 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: const Text('Explore Initiatives'),
                        ),

                        OutlinedButton(
                          onPressed: () => widget.onNavigate(3, 0),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 20 : 32,
                              vertical: isMobile ? 14 : 20,
                            ),
                            textStyle: TextStyle(
                              fontSize: isMobile ? 14 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: const Text('Become a Volunteer'),
                        ),

                        OutlinedButton(
                          onPressed: () => widget.onNavigate(5),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 20 : 32,
                              vertical: isMobile ? 14 : 20,
                            ),
                            textStyle: TextStyle(
                              fontSize: isMobile ? 14 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: const Text('Support ASCA'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MaxWidthContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const MaxWidthContainer({
    super.key,
    required this.child,
    this.maxWidth = 800,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class AboutUsPage extends StatefulWidget {
  final int? initialSubTab;

  const AboutUsPage({super.key, this.initialSubTab});

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage> {
  int? selectedSubTab; // null = nothing selected initially

  @override
  void initState() {
    super.initState();
    selectedSubTab = widget.initialSubTab;
  }

  @override
  void didUpdateWidget(covariant AboutUsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      selectedSubTab = widget.initialSubTab;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/Home_Page.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.35),
                ],
              ),
            ),
          ),
        ),
        Column(
          children: [
            // Content area
            Expanded(
              child: selectedSubTab == null
                  ? const Center(
                      child: Text(
                        'Select a section to view details',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.93),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: selectedSubTab == 0
                            ? const WhoWeAreTab()
                            : selectedSubTab == 1
                            ? const WhatWeDoTab()
                            : const InitiativesTab(),
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class WhoWeAreTab extends StatelessWidget {
  const WhoWeAreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo at the top
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: Colors.green.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/ASCA.jpg',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Organizational Structure',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 48),

          // Tree Structure
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                children: [
                  _buildTreeLevel(
                    'Chairperson',
                    'Dejen Kuma(PhD)',
                    Icons.person_rounded,
                    isRoot: false,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 1032,
                    height: 250,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 264,
                          top: 44,
                          child: _buildTreeLevel(
                            'Vice Chairperson',
                            'Yasin Tufa',
                            Icons.person_outline_rounded,
                            width: 230,
                          ),
                        ),
                        Positioned(
                          left: 516,
                          top: 0,
                          child: _buildVerticalLine(height: 230),
                        ),
                        Positioned(
                          left: 494,
                          top: 134,
                          child: Container(
                            width: 22,
                            height: 2,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                        Positioned(
                          left: 120,
                          top: 230,
                          child: Container(
                            width: 792,
                            height: 2,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                        Positioned(
                          left: 120,
                          top: 230,
                          child: _buildVerticalLine(height: 20),
                        ),
                        Positioned(
                          left: 384,
                          top: 230,
                          child: _buildVerticalLine(height: 20),
                        ),
                        Positioned(
                          left: 648,
                          top: 230,
                          child: _buildVerticalLine(height: 20),
                        ),
                        Positioned(
                          left: 912,
                          top: 230,
                          child: _buildVerticalLine(height: 20),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTreeBranchWithRightChild(
                        title: 'Operational and Admin Lead',
                        subtitle: 'Dr.Tefaye Megersa',
                        icon: Icons.admin_panel_settings_rounded,
                        childTitle: 'Operational Support',
                        childSubtitle: '',
                        childIcon: Icons.support_agent_rounded,
                        showChildDivider: false,
                        customChildContent: _buildIndividualBulletList([
                          'Bizuayehu Chala',
                          'Cheru Fano',
                        ]),
                      ),
                      const SizedBox(width: 24),
                      _buildTreeBranchWithRightChild(
                        title: 'Treasurer',
                        subtitle: 'Dereje Tilahun',
                        icon: Icons.account_balance_wallet_rounded,
                        childTitle: 'Treasurer Support',
                        childSubtitle: 'Faruk Teshale',
                        childIcon: Icons.payments_rounded,
                      ),
                      const SizedBox(width: 24),
                      _buildTreeBranchWithRightChild(
                        title: 'Secretary and PR lead',
                        subtitle: 'Abdulkadir Kaltiso',
                        icon: Icons.edit_note_rounded,
                        childTitle: 'Secretary and PR support',
                        childSubtitle: 'Beshir Edao',
                        childIcon: Icons.support_agent_rounded,
                      ),
                      const SizedBox(width: 24),
                      _buildTreeBranchWithRightChild(
                        title: 'Legal Lead',
                        subtitle: 'Habib Amano',
                        icon: Icons.gavel_rounded,
                        childTitle: 'Legal subcommittee',
                        childSubtitle: '',
                        childIcon: Icons.balance_rounded,
                        showChildDivider: false,
                        customChildContent: _buildIndividualBulletList([
                          'Asrat Abdo',
                          'Fitsum Husen',
                          'Mohammed Hayato',
                        ]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 64),
          Text(
            'Why the Association Was Established',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          const Text(
            'The association brings people connected to Ardaita and surrounding communities together around a shared commitment to unity, opportunity, and lasting community wellbeing.',
            style: TextStyle(fontSize: 18, height: 1.6, color: Colors.black87),
          ),
          const SizedBox(height: 28),
          _buildRationaleCard(
            context,
            number: '01',
            title: 'To Preserve Unity and Strengthen Lifelong Relationships',
            english:
                'The Association is established to preserve and strengthen the bonds of unity, brotherhood, and sisterhood among individuals connected to Ardaita.',
            amharic:
                'አንድነትን ለማስጠበቅ እና የረጅም ጊዜ ግንኙነቶችን ለማጠናከር (ማህበሩ ከአርዳይታ ጋር የተያያዙ ግለሰቦች መካከል ያለውን የአንድነት፣ የወንድማማችነት እና የእህትማማችነት ትስስር ለማስጠበቅ እና ለማጠናከር ይመሰረታል።)',
            oromo:
                'Sababoota Maaliif Waldaan Hundeeffamaa? a. Tokkummaa Eeguufi Hariiroo Yeroo Dheeraa Cimsuuf (Waldaan kun namoota Ardaita waliin walqabatan gidduutti tokkummaa, obbolummaa fi obboleettiummaa jabeessuufi eeguuf hundeeffameera.)',
          ),
          _buildRationaleCard(
            context,
            number: '02',
            title: 'To Provide Organized and Transparent Community Support',
            english:
                'The Association is established to create a transparent and organized system through which members can collectively support education, health, vulnerable groups, and other social priorities in a fair and accountable manner.',
            amharic:
                'የተደራጀ እና ግልፅ የማህበረሰብ ድጋፍ ለማቅረብ (ማህበሩ አባላት በተባበሩ መንገድ ትምህርት፣ ጤና፣ ለተጋለጡ ቡድኖች እና ሌሎች ማህበራዊ ቅድሚያዎች ድጋፍ እንዲያደርጉ ፍትሃዊ እና ተጠያቂ የሆነ ግልፅ እና የተደራጀ ስርዓት ለመፍጠር ይመሰረታል።)',
            oromo:
                'Deeggarsa Hawaasaa Qindaa’aa fi Iftoomina Qabu Kennuuf (Waldaan kun sirna iftoominaa fi qindoomina qabu ijaaruuf hundeeffameera; kanaan miseensonni haala haqaa fi itti gaafatamummaa qabuun barnoota, fayyaa, gareewwan miidhamoo fi dhimma hawaasummaa biroo irratti waloon deeggarsa kennu danda’u.)',
          ),
          _buildRationaleCard(
            context,
            number: '03',
            title: 'To Promote Sustainable Social and Economic Development',
            english:
                'The Association is established to mobilize resources, knowledge, and networks to promote education, health, environmental protection, livelihood improvement, and social care in a coordinated way.',
            amharic:
                'ዘላቂ ማህበራዊ እና ኢኮኖሚያዊ ልማት ለማበረታታት (ማህበሩ ትምህርት፣ ጤና፣ አካባቢ ጥበቃ፣ የኑሮ ማሻሻያ እና ማህበራዊ እንክብካቤ በተቀናጀ መንገድ እንዲጎለብቱ ሀብት፣ እውቀት እና አውታረ መረቦችን ለማቅረብ ይመሰረታል።)',
            oromo:
                'Misooma Hawaasummaa fi Dinagdee Itti Fufiinsa Qabu Jajjabeessuuf (Waldaan kun qabeenya, beekumsa fi walitti hidhamiinsa namootaa kakaasuudhaan barnoota, fayyaa, eegumsa naannoo, fooyya’iinsa jireenyaa fi tajaajila hawaasummaa haala qindaa’een guddisuuf hundeeffameera.)',
          ),
          _buildRationaleCard(
            context,
            number: '04',
            title:
                'To Ensure Inclusiveness Across Location, Income, and Background',
            english:
                'The Association is established to provide an inclusive platform where all eligible members, regardless of location or economic capacity, can participate meaningfully and contribute according to their ability.',
            amharic:
                'በአካባቢ፣ በገቢ እና በመሠረታዊ አይነቶች ሁሉ ላይ አካታችነትን ለማረጋገጥ (ማህበሩ ሁሉም ብቁ አባላት ከየትኛውም አካባቢ ወይም የኢኮኖሚ አቅም ምንም ሆነ ተሳትፎ እንዲያደርጉ እና በአቅማቸው መሰረት እንዲያበረክቱ የሚያስችል አካታች መድረክ ለመፍጠር ይመሰረታል።)',
            oromo:
                'Hirmaachisummaa Hunda Hammataa Mirkaneessuuf (Waldaan kun miseensonni ulaagaa guutan hundi, bakka jireenyaa ykn haala dinagdee isaanii osoo hin ilaalin, hiika qabuun akka hirmaatanii fi dandeettii isaanii irratti hundaa’uun akka gumaachan waltajjii hunda hammataa ta’e uumuuf hundeeffameera.)',
          ),
          _buildRationaleCard(
            context,
            number: '05',
            title: 'To Build a Foundation for Future Generations',
            english:
                'The Association is established not only for present needs but also to create a lasting institutional foundation that promotes intergenerational solidarity and long-term community resilience.',
            amharic:
                'ለወደፊት ትውልዶች መሠረት ለመገንባት (ማህበሩ የዛሬን ፍላጎቶች ብቻ ሳይሆን ትውልድ ተሻጋሪ አንድነትን እና የረጅም ጊዜ የማህበረሰብ ብርታትን የሚያበረታታ ዘላቂ የተቋማዊ መሠረት ለመፍጠር ይመሰረታል።)',
            oromo:
                'Bu’uura Dhaloota Itti Aanuu Ijaaruuuf (Waldaan kun fedhii yeroo ammaa qofaaf osoo hin taane, tokkummaa dhaloota gidduutti jiru cimsuufi jabina hawaasaa yeroo dheeraa tiksu bu’uura dhaabbataa fi waaraa uumuuf hundeeffameera.)',
          ),
          const SizedBox(height: 64),
          Text(
            'Authority & Governance',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 24),
          const Text(
            'The NGO Establishment Committee (NEsCo) serves as a temporary, mandate-driven body entrusted by the General Assembly to lead and coordinate the establishment of the Association. Its primary role is to facilitate all preparatory processes required for legal registration and initial operational readiness, including drafting foundational documents, guiding consultative discussions, mobilizing membership, and ensuring compliance with applicable legal requirements. NEsCo exercises delegated authority to make timely decisions necessary for these purposes, within the scope defined by the General Assembly, and operates in a transparent and accountable manner. Its mandate concludes upon the formal establishment of the Association and the transition to the duly constituted governing body.',
            style: TextStyle(fontSize: 18, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildIndividualBulletList(List<String> names) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: names
          .map(
            (name) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(
                      color: Color(0xFF2E7D32),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildTreeBranchWithRightChild({
    required String title,
    String subtitle = '',
    required IconData icon,
    required String childTitle,
    String childSubtitle = '',
    required IconData childIcon,
    bool showChildDivider = true,
    Widget? customChildContent,
  }) {
    return SizedBox(
      width: 240,
      child: Column(
        children: [
          _buildTreeLevel(title, subtitle, icon, width: 230),
          SizedBox(
            width: 240,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(child: _buildVerticalLine(height: 50)),
                Padding(
                  padding: const EdgeInsets.only(top: 50, left: 5, right: 5),
                  child: _buildTreeLevel(
                    childTitle,
                    childSubtitle,
                    childIcon,
                    width: 230,
                    height: null,
                    showCustomDivider: showChildDivider,
                    customContent: customChildContent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreeLevel(
    String title,
    String subtitle,
    IconData icon, {
    bool isRoot = false,
    double width = 230,
    double? height = 180,
    String? imagePath,
    bool showCustomDivider = true,
    Widget? customContent,
  }) {
    return Container(
      width: width,
      height: height,
      constraints: height == null ? const BoxConstraints(minHeight: 180) : null,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isRoot ? const Color(0xFF2E7D32) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E7D32), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          imagePath != null
              ? CircleAvatar(
                  radius: 32,
                  backgroundImage: AssetImage(imagePath),
                  onBackgroundImageError: (exception, stackTrace) =>
                      const Icon(Icons.person_rounded, size: 32),
                )
              : Icon(
                  icon,
                  color: isRoot ? Colors.white : const Color(0xFF2E7D32),
                  size: 32,
                ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isRoot ? Colors.white : Colors.black87,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isRoot ? Colors.white70 : Colors.green.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (customContent != null) ...[
            const SizedBox(height: 12),
            if (showCustomDivider)
              const Divider(height: 1, color: Colors.green),
            const SizedBox(height: 8),
            customContent,
          ],
        ],
      ),
    );
  }

  Widget _buildVerticalLine({double height = 40}) {
    return Container(height: height, width: 2, color: const Color(0xFF2E7D32));
  }

  Widget _buildRationaleCard(
    BuildContext context, {
    required String number,
    required String title,
    required String english,
    required String amharic,
    required String oromo,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.green.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  number,
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(english, style: const TextStyle(fontSize: 16, height: 1.55)),
            const SizedBox(height: 14),
            Text(amharic, style: const TextStyle(fontSize: 16, height: 1.7)),
            const SizedBox(height: 14),
            Text(
              oromo,
              style: const TextStyle(
                fontSize: 16,
                height: 1.65,
                fontStyle: FontStyle.italic,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WhatWeDoTab extends StatelessWidget {
  const WhatWeDoTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vision', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 16),
          const Text(
            'To build a healthy, educated, environmentally sustainable, and economically empowered community where every individual has the opportunity to thrive with dignity and unity.',
            style: TextStyle(fontSize: 18, height: 1.6),
          ),
          const SizedBox(height: 40),
          Text('Mission', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 16),
          const Text(
            'Ardaita and Surrounding Charity Association is a charitable organization committed to improving the quality of life in our community by:',
            style: TextStyle(fontSize: 18, height: 1.6),
          ),
          const SizedBox(height: 24),
          _buildListItem(
            'Promoting accessible and sustainable public health initiatives.',
            Icons.health_and_safety_outlined,
          ),
          _buildListItem(
            'Expanding equitable access to quality education and lifelong learning opportunities.',
            Icons.school_outlined,
          ),
          _buildListItem(
            'Protecting and restoring the environment through community-led conservation efforts.',
            Icons.eco_outlined,
          ),
          _buildListItem(
            'Supporting small-scale economic activities and entrepreneurship to enhance household income and self-reliance.',
            Icons.trending_up_outlined,
          ),
          const SizedBox(height: 40),
          Text('Core Values', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 16),
          _buildCoreValue(
            '1. Unity',
            'We believe collective effort and community collaboration are the foundation of sustainable development.',
          ),
          _buildCoreValue(
            '2. Integrity',
            'We operate with transparency, accountability, and ethical responsibility in all our actions.',
          ),
          _buildCoreValue(
            '3. Compassion',
            'We serve with empathy, prioritizing the needs of vulnerable and underserved populations.',
          ),
          _buildCoreValue(
            '4. Empowerment',
            'We strengthen individuals and families by building skills, knowledge, and economic opportunities.',
          ),
          _buildCoreValue(
            '5. Sustainability',
            'We promote environmentally responsible and long-term solutions that benefit future generations.',
          ),
          _buildCoreValue(
            '6. Equity and Inclusion',
            'We ensure equal opportunities regardless of gender, age, background, or economic status.',
          ),
          _buildCoreValue(
            '7. Innovation',
            'We embrace creative, practical, and locally driven approaches to solving community challenges.',
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoreValue(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 4),
          Text(description, style: const TextStyle(fontSize: 18, height: 1.6)),
        ],
      ),
    );
  }
}

class InitiativesTab extends StatelessWidget {
  const InitiativesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> initiatives = [
      {
        'title': 'Environment protection',
        'subtitle': 'Sustainability & Conservation',
        'icon': Icons.eco_rounded,
        'activities': [
          'Community reforestation projects',
          'Sustainable water resource management',
          'Environment awareness workshops',
          'Waste reduction initiatives',
        ],
      },
      {
        'title': 'Education',
        'subtitle': 'Learning & Development',
        'icon': Icons.school_rounded,
        'activities': [
          'Primary school support programs',
          'Vocational training for youth',
          'Digital literacy classes',
          'Educational resource distribution',
        ],
      },
      {
        'title': 'Health',
        'subtitle': 'Public Wellness & Safety',
        'icon': Icons.health_and_safety_rounded,
        'activities': [
          'Public health awareness campaigns',
          'Mental wellness support sessions',
          'Preventive care education',
          'Medical resource facilitation',
        ],
      },
      {
        'title': 'Economic activities',
        'subtitle': 'Growth & Empowerment',
        'icon': Icons.trending_up_rounded,
        'activities': [
          'Micro-finance group support',
          'Small business mentorship',
          'Entrepreneurship training',
          'Agricultural development support',
        ],
      },
      {
        'title': 'Social Care',
        'subtitle': 'Care for Vulnerable children & elderly',
        'icon': Icons.volunteer_activism_rounded,
        'activities': [
          'Protect Children & Elderly',
          'Support At-Risk Children',
          'Assist Vulnerable Elderly',
        ],
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo at the top
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: Colors.green.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/ASCA.jpg',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Our Initiatives',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 32),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 500,
              mainAxisExtent: 320,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
            ),
            itemCount: initiatives.length,
            itemBuilder: (context, index) {
              final item = initiatives[index];
              return Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.green.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item['icon'],
                              color: Colors.green,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  item['subtitle'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Core Activities:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: (item['activities'] as List).length,
                          itemBuilder: (ctx, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    item['activities'][i],
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> initiatives = [
      {
        'title': 'Environment protection',
        'subtitle': 'Sustainability & Conservation',
        'icon': Icons.eco_rounded,
        'activities': [
          'Community reforestation projects',
          'Sustainable water resource management',
          'Environment awareness workshops',
          'Waste reduction initiatives',
        ],
      },
      {
        'title': 'Education',
        'subtitle': 'Learning & Development',
        'icon': Icons.school_rounded,
        'activities': [
          'Primary school support programs',
          'Vocational training for youth',
          'Digital literacy classes',
          'Educational resource distribution',
        ],
      },
      {
        'title': 'Health',
        'subtitle': 'Public Wellness & Safety',
        'icon': Icons.health_and_safety_rounded,
        'activities': [
          'Public health awareness campaigns',
          'Mental wellness support sessions',
          'Preventive care education',
          'Medical resource facilitation',
        ],
      },
      {
        'title': 'Economic activities',
        'subtitle': 'Growth & Empowerment',
        'icon': Icons.trending_up_rounded,
        'activities': [
          'Micro-finance group support',
          'Small business mentorship',
          'Entrepreneurship training',
          'Agricultural development support',
        ],
      },
      {
        'title': 'Social Care',
        'subtitle': 'Care for Vulnerable children & elderly',
        'icon': Icons.volunteer_activism_rounded,
        'activities': [
          'Protect Children & Elderly',
          'Support At-Risk Children',
          'Assist Vulnerable Elderly',
        ],
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trending Initiatives',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 32),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 500,
              mainAxisExtent: 320,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
            ),
            itemCount: initiatives.length,
            itemBuilder: (context, index) {
              final item = initiatives[index];
              return Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.green.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item['icon'],
                              color: Colors.green,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  item['subtitle'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Core Activities:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: (item['activities'] as List).length,
                          itemBuilder: (ctx, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    item['activities'][i],
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ResourcesPage extends StatelessWidget {
  const ResourcesPage({super.key});

  Future<List<Map<String, dynamic>>> _loadPublicDocuments() async {
    final rows = await supabase
        .from('documents')
        .select(
          'id,title,description,file_name,storage_path,bucket_name,file_type,sort_order',
        )
        .eq('is_published', true)
        .eq('bucket_name', 'Documents')
        .order('sort_order', ascending: true)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> _openDocument(
    BuildContext context,
    Map<String, dynamic> document,
  ) async {
    try {
      final bucket = (document['bucket_name'] ?? 'Documents').toString();
      final path = document['storage_path'].toString();
      final fileName = (document['file_name'] ?? path).toString();
      final extension = fileName.split('.').last.toLowerCase();

      const officeExtensions = {'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'};

      final isOfficeDocument = officeExtensions.contains(extension);

      final url = bucket == 'Documents'
          ? supabase.storage.from(bucket).getPublicUrl(path)
          : await supabase.storage
                .from(bucket)
                .createSignedUrl(path, isOfficeDocument ? 3600 : 600);

      if (isOfficeDocument) {
        final viewerUrl = Uri.https(
          'view.officeapps.live.com',
          '/op/view.aspx',
          {'src': url},
        ).toString();

        html.window.open(viewerUrl, '_blank');
      } else {
        html.window.open(url, '_blank');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Unable to open document: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 40, 40, 10),
            child: Text(
              'Documents',
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _loadPublicDocuments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Documents are temporarily unavailable. '
                        'Please try again later.\\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final documents = snapshot.data ?? [];
                if (documents.isEmpty) {
                  return const Center(
                    child: Text('No public documents have been published yet.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  itemCount: documents.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final document = documents[index];
                    final title =
                        (document['title'] ??
                                document['file_name'] ??
                                'Untitled document')
                            .toString();
                    final description = (document['description'] ?? '')
                        .toString();

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFF2E7D32),
                        child: Icon(Icons.description, color: Colors.white),
                      ),
                      title: Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: description.isEmpty ? null : Text(description),
                      trailing: IconButton(
                        tooltip: 'Open document',
                        icon: const Icon(
                          Icons.open_in_new_rounded,
                          color: Colors.green,
                        ),
                        onPressed: () => _openDocument(context, document),
                      ),
                      onTap: () => _openDocument(context, document),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _galleryTitleController = TextEditingController();

  bool _loading = false;
  bool _uploading = false;
  String? _error;
  String? _role;
  String _selectedBucket = 'Documents';
  late Future<List<Map<String, dynamic>>> _documentsFuture;
  late Future<List<Map<String, dynamic>>> _galleryImagesFuture;
  late Future<List<Map<String, dynamic>>> _visualSectionsFuture;
  late Future<List<Map<String, dynamic>>> _adminAccountsFuture;

  bool get _signedIn => supabase.auth.currentUser != null;
  bool get _canManage => _role == 'admin' || _role == 'editor';
  bool get _canDelete => _role == 'admin';

  @override
  void initState() {
    super.initState();
    _documentsFuture = Future.value(<Map<String, dynamic>>[]);
    _galleryImagesFuture = Future.value(<Map<String, dynamic>>[]);
    _visualSectionsFuture = Future.value(<Map<String, dynamic>>[]);
    _adminAccountsFuture = Future.value(<Map<String, dynamic>>[]);
    _refreshAccess();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _galleryTitleController.dispose();
    super.dispose();
  }

  // Use the backend's SECURITY DEFINER role function rather than relying on
  // direct reads from admin_users, whose RLS may intentionally be restrictive.
  Future<void> _refreshAccess() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _role = null;
          _documentsFuture = Future.value(<Map<String, dynamic>>[]);
          _galleryImagesFuture = Future.value(<Map<String, dynamic>>[]);
          _adminAccountsFuture = Future.value(<Map<String, dynamic>>[]);
        });
      }
      return;
    }

    try {
      final result = await supabase.rpc('current_asca_role');
      final role = result?.toString().toLowerCase();

      if (!mounted) return;
      if (role != 'admin' && role != 'editor') {
        await supabase.auth.signOut();
        if (!mounted) return;
        setState(() {
          _role = null;
          _error =
              'This account is not authorized to access the ASCA dashboard.';
        });
        return;
      }

      setState(() {
        _role = role;
        _error = null;
        _documentsFuture = _loadAllDocuments();
        _galleryImagesFuture = _canManage
            ? _loadAllGalleryImages()
            : Future.value(<Map<String, dynamic>>[]);
        _visualSectionsFuture = _canManage
            ? _loadWebsiteVisualSections()
            : Future.value(<Map<String, dynamic>>[]);
        _adminAccountsFuture = _canDelete
            ? _loadAdminAccounts()
            : Future.value(<Map<String, dynamic>>[]);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _role = null;
        _error =
            'Unable to verify your ASCA role using current_asca_role(): $e';
      });
    }
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await _refreshAccess();
    } catch (e) {
      if (mounted) setState(() => _error = 'Sign-in failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<List<Map<String, dynamic>>> _loadAllDocuments() async {
    final rows = await supabase
        .from('documents')
        .select()
        .order('sort_order', ascending: true)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> _loadAllGalleryImages() async {
    final rows = await supabase
        .from('gallery_images')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  void _reloadGalleryImages() {
    if (!mounted || !_canManage) return;
    setState(() {
      _galleryImagesFuture = _loadAllGalleryImages();
    });
  }

  Future<List<Map<String, dynamic>>> _loadWebsiteVisualSections() async {
    final rows = await supabase
        .from('website_visual_sections')
        .select()
        .order('sort_order', ascending: true)
        .order('created_at', ascending: true);

    return List<Map<String, dynamic>>.from(rows);
  }

  void _reloadWebsiteVisualSections() {
    if (!mounted || !_canManage) return;

    setState(() {
      _visualSectionsFuture = _loadWebsiteVisualSections();
    });
  }

  Future<List<Map<String, dynamic>>> _loadWebsiteVisualAssignments(
    String sectionId,
  ) async {
    final rows = await supabase
        .from('website_visual_images')
        .select(
          'id, gallery_image_id, sort_order, is_active, caption, target_url',
        )
        .eq('section_id', sectionId)
        .order('sort_order', ascending: true);

    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> _manageWebsiteVisualImages(Map<String, dynamic> section) async {
    if (!_canManage) return;

    final sectionId = section['id']?.toString();
    if (sectionId == null || sectionId.isEmpty) return;

    try {
      final galleryImages = await _loadAllGalleryImages();
      final publishedImages = galleryImages
          .where((image) => image['is_published'] == true)
          .toList();

      final assignments = await _loadWebsiteVisualAssignments(sectionId);

      final initiallyAssigned = assignments
          .map((item) => item['gallery_image_id'].toString())
          .toSet();

      final selectedIds = await showDialog<Set<String>>(
        context: context,
        builder: (dialogContext) {
          final currentSelection = Set<String>.from(initiallyAssigned);

          return StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: Text('Manage Images: ${section['title']}'),
              content: SizedBox(
                width: 650,
                height: 450,
                child: publishedImages.isEmpty
                    ? const Center(
                        child: Text(
                          'No published Gallery images are available.',
                        ),
                      )
                    : ListView.builder(
                        itemCount: publishedImages.length,
                        itemBuilder: (context, index) {
                          final image = publishedImages[index];
                          final imageId = image['id'].toString();
                          final imageTitle =
                              image['title']?.toString().isNotEmpty == true
                              ? image['title'].toString()
                              : image['file_name'].toString();

                          final imageUrl = supabase.storage
                              .from('Gallery')
                              .getPublicUrl(image['storage_path'].toString());

                          return CheckboxListTile(
                            value: currentSelection.contains(imageId),
                            onChanged: (checked) {
                              setDialogState(() {
                                if (checked == true) {
                                  currentSelection.add(imageId);
                                } else {
                                  currentSelection.remove(imageId);
                                }
                              });
                            },
                            secondary: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                imageUrl,
                                width: 64,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox(
                                      width: 64,
                                      height: 48,
                                      child: Icon(Icons.broken_image_outlined),
                                    ),
                              ),
                            ),
                            title: Text(imageTitle),
                            subtitle: Text(
                              image['file_name']?.toString() ?? '',
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          );
                        },
                      ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, currentSelection),
                  child: const Text('Save assignments'),
                ),
              ],
            ),
          );
        },
      );

      if (selectedIds == null) return;

      final addedIds = selectedIds.difference(initiallyAssigned);
      final removedIds = initiallyAssigned.difference(selectedIds);

      for (final imageId in removedIds) {
        await supabase
            .from('website_visual_images')
            .delete()
            .eq('section_id', sectionId)
            .eq('gallery_image_id', imageId);
      }

      if (addedIds.isNotEmpty) {
        final existingOrders = assignments
            .map((item) => (item['sort_order'] as num).toInt())
            .toList();

        var nextOrder = existingOrders.isEmpty
            ? 0
            : existingOrders.reduce((a, b) => a > b ? a : b) + 1;

        final newAssignments = addedIds.map((imageId) {
          final assignment = {
            'section_id': sectionId,
            'gallery_image_id': imageId,
            'sort_order': nextOrder,
            'is_active': true,
          };
          nextOrder++;
          return assignment;
        }).toList();

        await supabase.from('website_visual_images').insert(newAssignments);
      }

      if (mounted) {
        _reloadWebsiteVisualSections();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Website visual image assignments saved.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not manage website visual images: $e')),
        );
      }
    }
  }

  Future<void> _createWebsiteVisualSection() async {
    if (!_canManage) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final sectionKeyController = TextEditingController();
    final titleController = TextEditingController();
    final pageController = TextEditingController(text: 'home');
    final headingController = TextEditingController();
    final descriptionController = TextEditingController();
    final intervalController = TextEditingController(text: '5');

    String selectedLayout = 'slideshow';

    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Create visual section'),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Section title',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a section title.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: sectionKeyController,
                        decoration: const InputDecoration(
                          labelText: 'Unique section key',
                          hintText: 'e.g. homepage-featured',
                          helperText:
                              'Use lowercase letters, numbers and hyphens.',
                        ),
                        validator: (value) {
                          final key = value?.trim() ?? '';
                          if (key.isEmpty) return 'Enter a section key.';
                          if (!RegExp(r'^[a-z0-9-]+$').hasMatch(key)) {
                            return 'Use only lowercase letters, numbers and hyphens.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: pageController,
                        decoration: const InputDecoration(
                          labelText: 'Page key',
                          helperText: 'Use home for the homepage.',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a page key.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedLayout,
                        decoration: const InputDecoration(
                          labelText: 'Layout type',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'slideshow',
                            child: Text('Slideshow'),
                          ),
                          DropdownMenuItem(
                            value: 'carousel',
                            child: Text('Carousel'),
                          ),
                          DropdownMenuItem(value: 'grid', child: Text('Grid')),
                          DropdownMenuItem(
                            value: 'masonry',
                            child: Text('Masonry'),
                          ),
                        ],
                        onChanged: (value) {
                          setDialogState(() {
                            selectedLayout = value ?? 'slideshow';
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: headingController,
                        decoration: const InputDecoration(
                          labelText: 'Display heading (optional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descriptionController,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Description (optional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: intervalController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Slideshow interval (seconds)',
                          helperText: 'Must be between 2 and 60.',
                        ),
                        validator: (value) {
                          final interval = int.tryParse(value ?? '');
                          if (interval == null ||
                              interval < 2 ||
                              interval > 60) {
                            return 'Enter a whole number from 2 to 60.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Create section'),
              ),
            ],
          ),
        ),
      );

      if (save != true) return;

      await supabase.from('website_visual_sections').insert({
        'section_key': sectionKeyController.text.trim(),
        'title': titleController.text.trim(),
        'page_key': pageController.text.trim(),
        'layout_type': selectedLayout,
        'heading': headingController.text.trim().isEmpty
            ? null
            : headingController.text.trim(),
        'description': descriptionController.text.trim().isEmpty
            ? null
            : descriptionController.text.trim(),
        'slideshow_interval': int.parse(intervalController.text.trim()),
        'created_by': user.id,
      });

      if (mounted) {
        _reloadWebsiteVisualSections();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Visual section created as an unpublished draft.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create visual section: $e')),
        );
      }
    } finally {
      sectionKeyController.dispose();
      titleController.dispose();
      pageController.dispose();
      headingController.dispose();
      descriptionController.dispose();
      intervalController.dispose();
    }
  }

  Future<List<Map<String, dynamic>>> _loadAdminAccounts() async {
    final rows = await supabase
        .from('admin_users')
        .select('user_id, role')
        .order('role')
        .order('user_id');
    return List<Map<String, dynamic>>.from(rows);
  }

  void _reloadAdminAccounts() {
    if (!mounted || !_canDelete) return;
    setState(() {
      _adminAccountsFuture = _loadAdminAccounts();
    });
  }

  void _reloadDocuments() {
    if (!mounted) return;
    setState(() {
      _documentsFuture = _loadAllDocuments();
    });
  }

  Future<({String name, Uint8List bytes, String mimeType})?>
  _chooseBrowserFile({String accept = '*/*'}) async {
    // Open the browser's native file picker.
    final input = html.FileUploadInputElement()
      ..accept = accept
      ..multiple = false;

    input.click();

    // Wait until the user selects a file (or closes the picker).
    await input.onChange.first;
    final files = input.files;
    if (files == null || files.isEmpty) return null;

    final file = files.first;
    final reader = html.FileReader();

    // Read as a Data URL. This avoids relying on the browser's JavaScript
    // ArrayBuffer being exposed as a Dart ByteBuffer in every runtime.
    final loadFuture = reader.onLoad.first;
    final errorFuture = reader.onError.first;
    reader.readAsDataUrl(file);

    try {
      await Future.any([loadFuture, errorFuture]);
    } catch (e) {
      throw Exception('The browser could not read the selected file: $e');
    }

    final result = reader.result;
    if (result is! String) {
      throw Exception('The browser returned an invalid file-reading result.');
    }

    final commaIndex = result.indexOf(',');
    if (commaIndex < 0 || commaIndex == result.length - 1) {
      throw Exception('The selected file could not be decoded.');
    }

    final base64Content = result.substring(commaIndex + 1);
    late final Uint8List bytes;
    try {
      bytes = Uint8List.fromList(base64Decode(base64Content));
    } on FormatException catch (e) {
      throw Exception('The selected file contains invalid data: $e');
    }

    if (bytes.isEmpty) {
      throw Exception('The selected file is empty.');
    }

    final mimeType = file.type.isNotEmpty
        ? file.type
        : 'application/octet-stream';

    return (name: file.name, bytes: bytes, mimeType: mimeType);
  }

  String _safeFileName(String name) {
    return name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  }

  String? _galleryImageMimeType(String name, String mimeType) {
    if (mimeType.toLowerCase().startsWith('image/')) return mimeType;

    final extension = name.split('.').last.toLowerCase();
    const imageMimeTypes = <String, String>{
      'avif': 'image/avif',
      'bmp': 'image/bmp',
      'gif': 'image/gif',
      'heic': 'image/heic',
      'heif': 'image/heif',
      'ico': 'image/x-icon',
      'jfif': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'jpg': 'image/jpeg',
      'png': 'image/png',
      'svg': 'image/svg+xml',
      'tif': 'image/tiff',
      'tiff': 'image/tiff',
      'webp': 'image/webp',
    };
    return imageMimeTypes[extension];
  }

  Future<void> _toggleGalleryPublished(
    Map<String, dynamic> image,
    bool isPublished,
  ) async {
    if (!_canManage) return;

    try {
      await supabase
          .from('gallery_images')
          .update({'is_published': isPublished})
          .eq('id', image['id']);

      _reloadGalleryImages();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isPublished
                  ? 'Gallery image published.'
                  : 'Gallery image unpublished.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Could not update publication status: $e';
        });
      }
    }
  }

  Future<void> _uploadDocument() async {
    if (!_canManage) return;
    if (_titleController.text.trim().isEmpty) {
      setState(() => _error = 'Enter a document title before uploading.');
      return;
    }

    setState(() {
      _uploading = true;
      _error = null;
    });

    String? uploadedPath;
    try {
      final selected = await _chooseBrowserFile();
      if (selected == null) return;

      // The destination is selected explicitly so confidential files can be
      // uploaded to the private bucket instead of being made publicly readable.
      final targetBucket = _selectedBucket;
      if (targetBucket != 'Documents' && targetBucket != 'Private-Documents') {
        throw Exception('Please select a valid storage destination.');
      }
      final targetFolder = targetBucket == 'Private-Documents'
          ? 'private-documents'
          : 'documents';
      uploadedPath =
          '$targetFolder/${DateTime.now().microsecondsSinceEpoch}_${_safeFileName(selected.name)}';

      await supabase.storage
          .from(targetBucket)
          .uploadBinary(
            uploadedPath,
            selected.bytes,
            fileOptions: FileOptions(
              contentType: selected.mimeType,
              upsert: false,
              headers: {
                'Content-Disposition':
                    'inline; filename="${_safeFileName(selected.name)}"',
              },
            ),
          );

      await supabase.from('documents').insert({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'file_name': selected.name,
        'storage_path': uploadedPath,
        'bucket_name': targetBucket,
        'file_type': selected.mimeType,
        'is_published': false,
        'sort_order': 0,
        'created_by': supabase.auth.currentUser!.id,
      });

      _titleController.clear();
      _descriptionController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document uploaded as an unpublished draft.'),
          ),
        );
        _reloadDocuments();
      }
    } catch (e) {
      // Avoid leaving an orphaned object if its metadata row could not be saved.
      if (uploadedPath != null) {
        try {
          // Cleanup is allowed by the Admin-only DELETE policy. If an Editor
          // upload's metadata insert fails, report the orphan for Admin cleanup.
          if (_canDelete) {
            await supabase.storage.from(_selectedBucket).remove([uploadedPath]);
          }
        } catch (_) {
          // The original upload/insert error is more useful to display.
        }
      }
      if (mounted) setState(() => _error = 'Upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _moveDocument(
    Map<String, dynamic> document,
    int direction,
    List<Map<String, dynamic>> documents,
  ) async {
    if (!_canManage) return;
    final currentIndex = documents.indexWhere(
      (item) => item['id'] == document['id'],
    );
    final targetIndex = currentIndex + direction;
    if (currentIndex < 0 || targetIndex < 0 || targetIndex >= documents.length)
      return;

    // Re-number the complete visible sequence. This also works when older
    // records all have the default sort_order of zero.
    final reordered = List<Map<String, dynamic>>.from(documents);
    final moved = reordered.removeAt(currentIndex);
    reordered.insert(targetIndex, moved);

    try {
      for (var index = 0; index < reordered.length; index++) {
        await supabase
            .from('documents')
            .update({'sort_order': index})
            .eq('id', reordered[index]['id']);
      }
      _reloadDocuments();
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not reorder documents: $e');
    }
  }

  Future<void> _togglePublished(
    Map<String, dynamic> document,
    bool value,
  ) async {
    if (!_canManage) return;
    try {
      await supabase
          .from('documents')
          .update({'is_published': value})
          .eq('id', document['id']);
      _reloadDocuments();
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not update publication status: $e');
      }
    }
  }

  Future<void> _editDocument(Map<String, dynamic> document) async {
    if (!_canManage) return;

    final title = TextEditingController(
      text: document['title']?.toString() ?? '',
    );
    final description = TextEditingController(
      text: document['description']?.toString() ?? '',
    );

    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit document details'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: description,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (save == true) {
      try {
        await supabase
            .from('documents')
            .update({
              'title': title.text.trim(),
              'description': description.text.trim(),
            })
            .eq('id', document['id']);
        _reloadDocuments();
      } catch (e) {
        if (mounted) {
          setState(() => _error = 'Could not save document details: $e');
        }
      }
    }
    title.dispose();
    description.dispose();
  }

  // Replacement uploads a new object in the SAME bucket and then updates the
  // documents row. Editors cannot delete old Storage objects under the
  // configured policies, so only Admins attempt old-object cleanup.
  Future<void> _replaceDocumentFile(Map<String, dynamic> document) async {
    if (!_canManage) return;

    final bucket = document['bucket_name']?.toString();
    final oldPath = document['storage_path']?.toString();
    if (bucket != 'Documents' && bucket != 'Private-Documents') {
      setState(
        () => _error = 'This document has an unsupported storage bucket.',
      );
      return;
    }

    setState(() {
      _uploading = true;
      _error = null;
    });

    String? newPath;
    try {
      final selected = await _chooseBrowserFile();
      if (selected == null) return;

      final targetFolder = bucket == 'Private-Documents'
          ? 'private-documents'
          : 'documents';
      newPath =
          '$targetFolder/${DateTime.now().microsecondsSinceEpoch}_${_safeFileName(selected.name)}';

      await supabase.storage
          .from(bucket!)
          .uploadBinary(
            newPath,
            selected.bytes,
            fileOptions: FileOptions(
              contentType: selected.mimeType,
              upsert: false,
              headers: {
                'Content-Disposition':
                    'inline; filename="${_safeFileName(selected.name)}"',
              },
            ),
          );

      try {
        await supabase
            .from('documents')
            .update({
              'file_name': selected.name,
              'storage_path': newPath,
              'file_type': selected.mimeType,
            })
            .eq('id', document['id']);
      } catch (updateError) {
        // Keep metadata pointing at the old file if the row update fails.
        // Storage DELETE is Admin-only, so Editors cannot clean up this object.
        if (_canDelete) {
          try {
            await supabase.storage.from(bucket).remove([newPath]);
          } catch (_) {}
        }
        rethrow;
      }

      // Storage DELETE is Admin-only. An Editor can replace the file metadata,
      // but cannot remove the previous object; an Admin can clean it up.
      if (_canDelete && oldPath != null && oldPath.isNotEmpty) {
        try {
          await supabase.storage.from(bucket).remove([oldPath]);
        } catch (cleanupError) {
          if (mounted) {
            setState(() {
              _error =
                  'File replaced, but the previous file could not be removed: $cleanupError';
            });
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document file replaced successfully.')),
        );
        _reloadDocuments();
      }
    } catch (e) {
      if (newPath != null && _canDelete) {
        try {
          await supabase.storage.from(bucket!).remove([newPath]);
        } catch (_) {}
      }
      if (mounted) setState(() => _error = 'File replacement failed: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _openManagedDocument(Map<String, dynamic> document) async {
    try {
      final bucket = document['bucket_name'].toString();
      final path = document['storage_path'].toString();

      // Public-bucket URLs are public irrespective of is_published.
      // Private files are only opened through short-lived signed URLs.
      final url = bucket == 'Documents'
          ? supabase.storage.from(bucket).getPublicUrl(path)
          : await supabase.storage.from(bucket).createSignedUrl(path, 600);

      html.window.open(url, '_blank');
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not open document: $e');
    }
  }

  Future<void> _deleteDocument(Map<String, dynamic> document) async {
    if (!_canDelete) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete document?'),
        content: Text(
          'This permanently deletes "${document['title']}" and its stored file.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final bucket = document['bucket_name'].toString();
      final path = document['storage_path'].toString();

      // Remove the object first. If Storage denies deletion, retain its DB row.
      await supabase.storage.from(bucket).remove([path]);
      await supabase.from('documents').delete().eq('id', document['id']);
      _reloadDocuments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${document['title']}" was deleted successfully.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Delete failed: $e');
    }
  }

  Future<void> _uploadGalleryImage() async {
    if (!_canManage) return;
    setState(() {
      _uploading = true;
      _error = null;
    });

    String? uploadedPath;
    try {
      final selected = await _chooseBrowserFile(
        accept:
            'image/*,.svg,.heic,.heif,.tif,.tiff,.avif,.bmp,.gif,.ico,.jpg,.jpeg,.png,.webp',
      );
      if (selected == null) return;
      final imageMimeType = _galleryImageMimeType(
        selected.name,
        selected.mimeType,
      );
      if (imageMimeType == null) {
        throw Exception('Please select a supported image file.');
      }

      final safeName = _safeFileName(selected.name);
      uploadedPath =
          'images/${DateTime.now().microsecondsSinceEpoch}_$safeName';

      await supabase.storage
          .from('Gallery')
          .uploadBinary(
            uploadedPath,
            selected.bytes,
            fileOptions: FileOptions(
              contentType: imageMimeType,
              upsert: false,
              headers: {'Content-Disposition': 'inline; filename="$safeName"'},
            ),
          );

      try {
        await supabase.from('gallery_images').insert({
          'title': _galleryTitleController.text.trim().isEmpty
              ? selected.name
              : _galleryTitleController.text.trim(),
          'file_name': selected.name,
          'storage_path': uploadedPath,
          'file_type': imageMimeType,
          'is_published': false,
          'created_by': supabase.auth.currentUser!.id,
        });
      } catch (metadataError) {
        if (_canDelete) {
          await supabase.storage.from('Gallery').remove([uploadedPath]);
        } else {
          throw Exception(
            'Gallery metadata could not be saved. '
            'The uploaded file remains in Storage for administrator cleanup. '
            'Details: $metadataError',
          );
        }
        rethrow;
      }

      _galleryTitleController.clear();
      _reloadGalleryImages();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gallery image uploaded successfully.')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Gallery upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _importBuiltInGalleryImages() async {
    if (!_canDelete) return;
    setState(() {
      _uploading = true;
      _error = null;
    });
    var imported = 0;
    try {
      for (final asset in _ascaBuiltInGalleryAssets) {
        final name = asset['name']!;
        final path = 'legacy/${_safeFileName(name)}.jpg';
        final existing = await supabase
            .from('gallery_images')
            .select('id')
            .eq('storage_path', path)
            .maybeSingle();
        if (existing != null) continue;

        final data = await rootBundle.load(asset['path']!);
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        await supabase.storage
            .from('Gallery')
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(
                contentType: 'image/jpeg',
                upsert: false,
              ),
            );
        try {
          await supabase.from('gallery_images').insert({
            'title': name,
            'file_name': '$name.jpg',
            'storage_path': path,
            'file_type': 'image/jpeg',
            'is_published': false,
            'created_by': supabase.auth.currentUser!.id,
          });
          imported++;
        } catch (_) {
          await supabase.storage.from('Gallery').remove([path]);
          rethrow;
        }
      }
      _reloadGalleryImages();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              imported == 0
                  ? 'All built-in gallery images have already been imported.'
                  : '$imported built-in gallery image(s) imported. They can now be deleted here.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not import built-in gallery images: $e');
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _editGalleryImage(Map<String, dynamic> image) async {
    if (!_canManage) return;

    final title = TextEditingController(text: image['title']?.toString() ?? '');
    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Edit gallery image'),
          content: SizedBox(
            width: 420,
            child: TextField(
              controller: title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Image title'),
              onSubmitted: (_) => Navigator.pop(dialogContext, true),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      );
      if (save != true) return;

      final updatedTitle = title.text.trim();
      if (updatedTitle.isEmpty) {
        if (mounted) setState(() => _error = 'Image title cannot be empty.');
        return;
      }

      await supabase
          .from('gallery_images')
          .update({'title': updatedTitle})
          .eq('id', image['id']);
      _reloadGalleryImages();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gallery image title updated.')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not edit gallery image: $e');
    } finally {
      title.dispose();
    }
  }

  Future<void> _replaceGalleryImage(Map<String, dynamic> image) async {
    if (!_canManage) return;

    setState(() {
      _uploading = true;
      _error = null;
    });

    String? newPath;

    try {
      final selected = await _chooseBrowserFile(
        accept:
            'image/*,.svg,.heic,.heif,.tif,.tiff,.avif,.bmp,.gif,.ico,.jpg,.jpeg,.png,.webp',
      );

      if (selected == null) return;

      final mimeType = _galleryImageMimeType(selected.name, selected.mimeType);

      if (mimeType == null) {
        throw Exception('Please select a supported image file.');
      }

      final safeName = _safeFileName(selected.name);
      newPath = 'images/${DateTime.now().microsecondsSinceEpoch}_$safeName';

      // Upload the replacement image.
      await supabase.storage
          .from('Gallery')
          .uploadBinary(
            newPath,
            selected.bytes,
            fileOptions: FileOptions(
              contentType: mimeType,
              upsert: false,
              headers: {'Content-Disposition': 'inline; filename="$safeName"'},
            ),
          );

      // Update the database record.
      try {
        await supabase
            .from('gallery_images')
            .update({
              'file_name': selected.name,
              'storage_path': newPath,
              'file_type': mimeType,
            })
            .eq('id', image['id']);
      } catch (updateError) {
        // Only Admins have permission to delete Storage objects.
        if (_canDelete) {
          try {
            await supabase.storage.from('Gallery').remove([newPath]);
          } catch (cleanupError) {
            throw Exception(
              'Gallery record update failed: $updateError. '
              'The newly uploaded image could not be removed: '
              '$cleanupError',
            );
          }
        } else {
          throw Exception(
            'Gallery record update failed: $updateError. '
            'The newly uploaded file remains in Storage. '
            'Please ask an administrator to clean it up.',
          );
        }

        rethrow;
      }

      _reloadGalleryImages();

      // Remove the previous image only when the current user is an Admin.
      final oldPath = image['storage_path']?.toString();
      String? cleanupNotice;

      if (oldPath != null && oldPath.isNotEmpty) {
        if (_canDelete) {
          try {
            await supabase.storage.from('Gallery').remove([oldPath]);
          } catch (cleanupError) {
            cleanupNotice =
                'The image was replaced, but the previous file '
                'could not be removed: $cleanupError';
          }
        } else {
          cleanupNotice =
              'The image was replaced successfully. The previous file '
              'remains in Storage for administrator cleanup.';
        }
      }

      if (mounted) {
        if (cleanupNotice != null) {
          setState(() => _error = cleanupNotice);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              cleanupNotice == null
                  ? 'Gallery image replaced successfully.'
                  : 'Gallery image replaced. Administrator cleanup is required.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Gallery image replacement failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  Future<void> _deleteGalleryImage(Map<String, dynamic> image) async {
    if (!_canDelete) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete gallery image?'),
        content: Text(
          'This permanently deletes "${image['title']}" and its image file.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final path = image['storage_path'].toString();
      await supabase.storage.from('Gallery').remove([path]);
      await supabase.from('gallery_images').delete().eq('id', image['id']);
      _reloadGalleryImages();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gallery image deleted.')));
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Gallery deletion failed: $e');
    }
  }

  Future<void> _removeAdminAccess(Map<String, dynamic> account) async {
    if (!_canDelete) return;

    final userId = account['user_id']?.toString();
    if (userId == null || userId.isEmpty) {
      setState(
        () => _error = 'Cannot remove access: the account has no user ID.',
      );
      return;
    }
    if (userId == supabase.auth.currentUser?.id) {
      setState(() => _error = 'You cannot remove your own dashboard access.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove dashboard access?'),
        content: Text(
          'This removes the ${account['role']} role for account $userId. '
          'It does not delete the person\'s Supabase login.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove access'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await supabase.rpc(
        'remove_asca_dashboard_access',
        params: {'target_user_id': userId},
      );
      _reloadAdminAccounts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dashboard access was removed.')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not remove dashboard access: $e');
      }
    }
  }

  Future<void> _signOut() async {
    await supabase.auth.signOut();
    if (mounted) {
      setState(() {
        _role = null;
        _error = null;
        _documentsFuture = Future.value(<Map<String, dynamic>>[]);
        _galleryImagesFuture = Future.value(<Map<String, dynamic>>[]);
        _visualSectionsFuture = Future.value(<Map<String, dynamic>>[]);
        _adminAccountsFuture = Future.value(<Map<String, dynamic>>[]);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_signedIn || !_canManage) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      color: Color(0xFF2E7D32),
                      size: 54,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ASCA Administration',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      onSubmitted: (_) => _signIn(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _loading ? null : _signIn,
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Sign in'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _documentsFuture,
        builder: (context, snapshot) {
          final documents = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Content Management',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ),
                  Chip(label: Text(_role!.toUpperCase())),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _reloadDocuments,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Upload a document',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Document title',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _descriptionController,
                        minLines: 2,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedBucket,
                        decoration: const InputDecoration(
                          labelText: 'Storage destination',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Documents',
                            child: Text('Documents — public files'),
                          ),
                          DropdownMenuItem(
                            value: 'Private-Documents',
                            child: Text('Private-Documents — restricted files'),
                          ),
                        ],
                        onChanged: _uploading
                            ? null
                            : (value) {
                                if (value != null) {
                                  setState(() => _selectedBucket = value);
                                }
                              },
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Choose Private-Documents for confidential files. This form uploads only to the Documents or Private-Documents buckets. Upload gallery pictures in the separate Gallery Management section below.',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: _uploading ? null : _uploadDocument,
                          icon: const Icon(Icons.upload_file),
                          label: Text(
                            _uploading
                                ? 'Uploading...'
                                : 'Choose file and upload',
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'New document uploads are saved as unpublished drafts. Use Private-Documents for files that must remain private.',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              Text(
                'Stored documents',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                Text('Could not load documents: ${snapshot.error}')
              else if (documents.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No documents have been uploaded yet.'),
                )
              else
                ...documents.asMap().entries.map((entry) {
                  final document = entry.value;
                  final documentIndex = entry.key;
                  final isPublished = document['is_published'] == true;
                  final bucket =
                      document['bucket_name']?.toString() ?? 'Documents';
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        bucket == 'Private-Documents'
                            ? Icons.lock_outline
                            : Icons.description_outlined,
                        color: const Color(0xFF2E7D32),
                      ),
                      title: Text(document['title']?.toString() ?? 'Untitled'),
                      subtitle: Text(
                        '${document['file_name'] ?? ''} • $bucket • ${isPublished ? 'Published' : 'Draft'}',
                      ),
                      trailing: Wrap(
                        spacing: 0,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          IconButton(
                            tooltip: 'Move up',
                            onPressed: _canManage && documentIndex > 0
                                ? () => _moveDocument(document, -1, documents)
                                : null,
                            icon: const Icon(Icons.arrow_upward, size: 18),
                          ),
                          IconButton(
                            tooltip: 'Move down',
                            onPressed:
                                _canManage &&
                                    documentIndex < documents.length - 1
                                ? () => _moveDocument(document, 1, documents)
                                : null,
                            icon: const Icon(Icons.arrow_downward, size: 18),
                          ),
                          Tooltip(
                            message: isPublished ? 'Published' : 'Unpublished',
                            child: Switch(
                              value: isPublished,
                              onChanged: _canManage
                                  ? (value) => _togglePublished(document, value)
                                  : null,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit details',
                            onPressed: _canManage
                                ? () => _editDocument(document)
                                : null,
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Replace file',
                            onPressed: _uploading
                                ? null
                                : () => _replaceDocumentFile(document),
                            icon: const Icon(Icons.drive_file_rename_outline),
                          ),
                          IconButton(
                            tooltip: 'Open file',
                            onPressed: () => _openManagedDocument(document),
                            icon: const Icon(Icons.open_in_new),
                          ),
                          if (_canDelete)
                            TextButton.icon(
                              onPressed: _uploading
                                  ? null
                                  : () => _deleteDocument(document),
                              icon: const Icon(Icons.delete_outline, size: 20),
                              label: const Text('Delete'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              if (_canManage) ...[
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gallery Management',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Upload image files directly to the Gallery bucket. '
                          'Supported formats depend on the browser and image '
                          'decoder; common formats include JPG, PNG, GIF, WebP, '
                          'BMP, and SVG files where browser support is available.',
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _galleryTitleController,
                          decoration: const InputDecoration(
                            labelText: 'Image title (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: _uploading
                                  ? null
                                  : _uploadGalleryImage,
                              icon: const Icon(
                                Icons.add_photo_alternate_outlined,
                              ),
                              label: Text(
                                _uploading
                                    ? 'Uploading...'
                                    : 'Upload gallery image',
                              ),
                            ),
                            if (_canDelete)
                              OutlinedButton.icon(
                                onPressed: _uploading
                                    ? null
                                    : _importBuiltInGalleryImages,
                                icon: const Icon(Icons.cloud_upload_outlined),
                                label: const Text(
                                  'Import existing website photos',
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Uploaded gallery images',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Refresh gallery images',
                              onPressed: _reloadGalleryImages,
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                        FutureBuilder<List<Map<String, dynamic>>>(
                          future: _galleryImagesFuture,
                          builder: (context, gallerySnapshot) {
                            if (gallerySnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (gallerySnapshot.hasError) {
                              return Text(
                                'Could not load gallery images: '
                                '${gallerySnapshot.error}',
                              );
                            }
                            final galleryImages = gallerySnapshot.data ?? [];
                            if (galleryImages.isEmpty) {
                              return const Text('No uploaded gallery images.');
                            }
                            return Column(
                              children: galleryImages.map((image) {
                                return ListTile(
                                  leading: const Icon(
                                    Icons.image_outlined,
                                    color: Color(0xFF2E7D32),
                                  ),
                                  title: Text(image['title']?.toString() ?? ''),
                                  subtitle: Text(
                                    '${image['file_name'] ?? ''} • '
                                    '${image['file_type'] ?? 'image'}',
                                  ),
                                  trailing: Wrap(
                                    spacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Tooltip(
                                        message: image['is_published'] == true
                                            ? 'Published'
                                            : 'Unpublished',
                                        child: Switch(
                                          value: image['is_published'] == true,
                                          onChanged: _canManage
                                              ? (value) =>
                                                    _toggleGalleryPublished(
                                                      image,
                                                      value,
                                                    )
                                              : null,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit image title',
                                        onPressed: _uploading
                                            ? null
                                            : () => _editGalleryImage(image),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: 'Replace image',
                                        onPressed: _uploading
                                            ? null
                                            : () => _replaceGalleryImage(image),
                                        icon: const Icon(
                                          Icons.drive_file_rename_outline,
                                        ),
                                      ),
                                      if (_canDelete)
                                        TextButton.icon(
                                          onPressed: _uploading
                                              ? null
                                              : () =>
                                                    _deleteGalleryImage(image),
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                          ),
                                          label: const Text('Delete'),
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.red,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_canManage) ...[
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Website Visuals',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _createWebsiteVisualSection,
                      icon: const Icon(Icons.add),
                      label: const Text('Add section'),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Refresh website visuals',
                      onPressed: _reloadWebsiteVisualSections,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _visualSectionsFuture,
                  builder: (context, visualSnapshot) {
                    if (visualSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (visualSnapshot.hasError) {
                      return Text(
                        'Could not load website visual sections: '
                        '${visualSnapshot.error}',
                      );
                    }

                    final sections = visualSnapshot.data ?? [];

                    if (sections.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'No website visual sections have been created yet.',
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: sections.map((section) {
                        final title =
                            section['title']?.toString() ?? 'Untitled section';
                        final page = section['page_key']?.toString() ?? 'home';
                        final layout =
                            section['layout_type']?.toString() ?? 'grid';
                        final published = section['is_published'] == true;
                        final active = section['is_active'] == true;

                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.photo_library_outlined),
                            title: Text(title),
                            subtitle: Text(
                              'Page: $page  |  Layout: $layout\n'
                              'Published: ${published ? 'Yes' : 'No'}  |  '
                              'Active: ${active ? 'Yes' : 'No'}',
                            ),
                            isThreeLine: true,
                            trailing: TextButton.icon(
                              onPressed: () =>
                                  _manageWebsiteVisualImages(section),
                              icon: const Icon(Icons.collections_outlined),
                              label: const Text('Manage Images'),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
              if (_canManage) ...[
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Admin accounts',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh accounts',
                      onPressed: _reloadAdminAccounts,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _adminAccountsFuture,
                  builder: (context, accountsSnapshot) {
                    if (accountsSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (accountsSnapshot.hasError) {
                      return Text(
                        'Could not load admin accounts: '
                        '${accountsSnapshot.error}',
                      );
                    }

                    final accounts = accountsSnapshot.data ?? [];
                    if (accounts.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No admin accounts were found.'),
                      );
                    }

                    return Column(
                      children: accounts.map((account) {
                        final userId = account['user_id']?.toString() ?? '';
                        final isCurrentUser =
                            userId == supabase.auth.currentUser?.id;
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(userId),
                            subtitle: Text(
                              account['role']?.toString().toUpperCase() ?? '',
                            ),
                            trailing: TextButton.icon(
                              onPressed: isCurrentUser
                                  ? null
                                  : () => _removeAdminAccess(account),
                              icon: const Icon(Icons.delete_outline, size: 20),
                              label: const Text('Remove access'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  late Future<List<Map<String, dynamic>>> _galleryFuture;

  @override
  void initState() {
    super.initState();
    _galleryFuture = _loadGalleryImages();
  }

  Future<List<Map<String, dynamic>>> _loadGalleryImages() async {
    final rows = await supabase
        .from('gallery_images')
        .select('title, file_name, storage_path, file_type')
        .eq('is_published', true)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  void _openImageViewer(
    BuildContext context,
    String imagePath,
    String imageName, {
    bool isNetworkImage = false,
  }) {
    showDialog(
      context: context,
      builder: (_) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;

        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          backgroundColor: Colors.black87,
          child: SizedBox(
            width: screenWidth * 0.9,
            height: screenHeight * 0.82,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Center(
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: isNetworkImage
                              ? Image.network(
                                  imagePath,
                                  fit: BoxFit.contain,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.broken_image_outlined,
                                        color: Colors.white70,
                                        size: 48,
                                      ),
                                )
                              : Image.asset(
                                  imagePath,
                                  fit: BoxFit.contain,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stackTrace) {
                                    return SizedBox(
                                      width: double.infinity,
                                      height: double.infinity,
                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          color: Colors.white70,
                                          size: 48,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Text(
                    imageName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const List<Map<String, String>> images = [];

    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Project Visuals',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 32),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _galleryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Gallery images could not be loaded: ${snapshot.error}',
                    ),
                  );
                }
                final uploadedImages = snapshot.data ?? [];
                if (uploadedImages.isEmpty) {
                  return const Center(
                    child: Text(
                      'No gallery pictures have been uploaded yet. '
                      'An administrator can add pictures from the Admin page.',
                    ),
                  );
                }
                final totalCount = images.length + uploadedImages.length;
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 400,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: totalCount,
                  itemBuilder: (context, index) {
                    final isUploaded = index >= images.length;
                    final uploaded = isUploaded
                        ? uploadedImages[index - images.length]
                        : null;
                    final imagePath = isUploaded
                        ? supabase.storage
                              .from('Gallery')
                              .getPublicUrl(
                                uploaded!['storage_path'].toString(),
                              )
                        : images[index]['path']!;
                    final imageName = isUploaded
                        ? (uploaded!['title']?.toString().isNotEmpty == true
                              ? uploaded['title'].toString()
                              : uploaded['file_name'].toString())
                        : images[index]['name']!;

                    return InkWell(
                      onTap: () => _openImageViewer(
                        context,
                        imagePath,
                        imageName,
                        isNetworkImage: isUploaded,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          color: Colors.green.shade50,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              isUploaded
                                  ? Image.network(
                                      imagePath,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Center(
                                              child: Icon(
                                                Icons.broken_image_outlined,
                                                size: 40,
                                                color: Colors.green.shade200,
                                              ),
                                            );
                                          },
                                    )
                                  : Image.asset(
                                      imagePath,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Center(
                                              child: Icon(
                                                Icons.broken_image_outlined,
                                                size: 40,
                                                color: Colors.green.shade200,
                                              ),
                                            );
                                          },
                                    ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black.withOpacity(0.6),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    imageName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isSubmitting = false;
  String? _feedbackMessage;
  bool _submissionSucceeded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;

    if (formState == null || !formState.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _feedbackMessage = null;
    });

    try {
      // 1. Save the contact message in Supabase.
      await supabase.from('contact_messages').insert({
        'full_name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'message': _messageController.text.trim(),
      });

      // 2. Send an email notification through the existing Edge Function.
      bool emailNotificationSent = false;

      try {
        await supabase.functions.invoke(
          'send-form-email',
          body: {
            'formType': 'contact',
            'fullName': _nameController.text.trim(),
            'email': _emailController.text.trim(),
            'message': _messageController.text.trim(),
          },
        );

        emailNotificationSent = true;
      } catch (emailError) {
        debugPrint(
          'Contact message saved, but email notification failed: $emailError',
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _isSubmitting = false;
        _submissionSucceeded = emailNotificationSent;

        _feedbackMessage = emailNotificationSent
            ? 'Your message has been received successfully. Thank you.'
            : 'Your message was saved, but email notification could not be sent. Please try again later.';
      });

      // 3. Clear the form after the message has been saved.
      _formKey.currentState?.reset();
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isSubmitting = false;
        _submissionSucceeded = false;
        _feedbackMessage = _formatError(error);
      });
    }
  }

  Widget _buildFeedbackBanner(String message, {required bool success}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: success ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: success ? Colors.green.shade200 : Colors.orange.shade200,
        ),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: success ? Colors.green.shade900 : Colors.orange.shade900,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatError(Object error) {
    final message = error.toString();
    return message.startsWith('Bad state: ')
        ? message.substring('Bad state: '.length)
        : message;
  }

  Widget _buildContactMethod(IconData icon, String title, String detail) {
    return Row(
      children: [
        Icon(icon, color: Colors.green, size: 28),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              detail,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contact Us', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildContactMethod(
                      Icons.location_on_rounded,
                      'Our Head Office',
                      'Addis Ababa, Ethiopia',
                    ),
                    const SizedBox(height: 24),
                    _buildContactMethod(
                      Icons.email_rounded,
                      'Email Us',
                      'info@ardaita-asca.org',
                    ),
                    const SizedBox(height: 24),
                    _buildContactMethod(
                      Icons.phone_rounded,
                      'Call Us',
                      '+251 911 000 000',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 48),
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_feedbackMessage != null) ...[
                        _buildFeedbackBanner(
                          _feedbackMessage!,
                          success: _submissionSucceeded,
                        ),
                        const SizedBox(height: 24),
                      ],
                      const Text(
                        'Send us a message',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) => FormValidators.minLength(
                                value,
                                'Full name',
                                2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                border: OutlineInputBorder(),
                              ),
                              validator: FormValidators.email,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _messageController,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                labelText: 'Message',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) => FormValidators.minLength(
                                value,
                                'Message',
                                10,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _isSubmitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 16,
                                ),
                              ),
                              child: Text(
                                _isSubmitting
                                    ? 'Submitting...'
                                    : 'Submit Message',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DonatePage extends StatelessWidget {
  const DonatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Support Our Cause',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 24),
          const Text(
            'Until the website integration is complete, please make your donation to the following account:',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: const Column(
              children: [
                Text(
                  'Account Name: Ardaita and Surrounding Charity Association',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'CBE: 1000758051367',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Your generous donation helps us continue our mission to empower the Ardaita and Surrounding community through education, health, and sustainable development.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationCard(
    BuildContext context,
    String amount,
    String description,
  ) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            amount,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class BecomeVolunteerPage extends StatefulWidget {
  const BecomeVolunteerPage({super.key});

  @override
  State<BecomeVolunteerPage> createState() => _BecomeVolunteerPageState();
}

class _BecomeVolunteerPageState extends State<BecomeVolunteerPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _motivationController = TextEditingController();
  String? selectedInitiative;
  bool _isSubmitting = false;
  String? _feedbackMessage;
  bool _submissionSucceeded = false;
  final List<String> initiatives = [
    'Environment protection',
    'Education',
    'Health',
    'Economic activities',
    'Social Care',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _motivationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;

    if (formState == null || !formState.validate()) {
      return;
    }

    if (selectedInitiative == null || selectedInitiative!.trim().isEmpty) {
      setState(() {
        _submissionSucceeded = false;
        _feedbackMessage = 'Please choose an initiative before submitting.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _feedbackMessage = null;
    });

    try {
      // 1. Save the volunteer application in Supabase.
      await supabase.from('volunteer_applications').insert({
        'full_name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'initiative': selectedInitiative!.trim(),
        'motivation': _motivationController.text.trim(),
      });

      // 2. Send an email notification through the Edge Function.
      bool emailNotificationSent = false;

      try {
        await supabase.functions.invoke(
          'send-form-email',
          body: {
            'formType': 'volunteer',
            'fullName': _nameController.text.trim(),
            'email': _emailController.text.trim(),
            'initiative': selectedInitiative!.trim(),
            'motivation': _motivationController.text.trim(),
          },
        );

        emailNotificationSent = true;
      } catch (emailError) {
        debugPrint(
          'Volunteer application saved, but email notification failed: $emailError',
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _isSubmitting = false;
        _submissionSucceeded = emailNotificationSent;

        _feedbackMessage = emailNotificationSent
            ? 'Your volunteer application has been received successfully. Thank you.'
            : 'Your application was saved, but email notification could not be sent. Please try again later.';
      });

      // 3. Clear the form after saving.
      _formKey.currentState?.reset();
      _nameController.clear();
      _emailController.clear();
      _motivationController.clear();

      setState(() {
        selectedInitiative = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isSubmitting = false;
        _submissionSucceeded = false;
        _feedbackMessage = _formatError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Become a Volunteer',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_feedbackMessage != null) ...[
                  _buildFeedbackBanner(
                    _feedbackMessage!,
                    success: _submissionSucceeded,
                  ),
                  const SizedBox(height: 24),
                ],
                const Text(
                  'Join our community of change-makers',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            FormValidators.minLength(value, 'Full name', 2),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          border: OutlineInputBorder(),
                        ),
                        validator: FormValidators.email,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Choose Initiative',
                          border: OutlineInputBorder(),
                        ),
                        initialValue: selectedInitiative,
                        items: initiatives.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        validator: (value) =>
                            FormValidators.requiredField(value, 'Initiative'),
                        onChanged: (newValue) {
                          setState(() {
                            selectedInitiative = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _motivationController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Tell us what inspired you to volunteer',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            FormValidators.minLength(value, 'Motivation', 10),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                        child: Text(
                          _isSubmitting
                              ? 'Submitting...'
                              : 'Submit Application',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackBanner(String message, {required bool success}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: success ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: success ? Colors.green.shade200 : Colors.orange.shade200,
        ),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: success ? Colors.green.shade900 : Colors.orange.shade900,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatError(Object error) {
    final message = error.toString();
    return message.startsWith('Bad state: ')
        ? message.substring('Bad state: '.length)
        : message;
  }
}
