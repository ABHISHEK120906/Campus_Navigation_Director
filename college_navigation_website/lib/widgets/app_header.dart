import 'package:material_ui/material_ui.dart';

enum CampusTab { home, locations, map, scanner }

/// Responsive top navigation bar for the College Navigation Website.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.activeTab,
    required this.onSelectTab,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final CampusTab activeTab;
  final ValueChanged<CampusTab> onSelectTab;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  static const Color _brandNavy = Color(0xFF0B1F4D);
  static const Color _brandGold = Color(0xFFF5A623);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 820;

    return Material(
      color: _brandNavy,
      elevation: 2,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Flexible(
                    fit: isCompact ? FlexFit.tight : FlexFit.loose,
                    child: InkWell(
                      onTap: () => onSelectTab(CampusTab.home),
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [_brandGold, Color(0xFFFFD27A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'M',
                              style: TextStyle(
                                color: _brandNavy,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'MITAOE Campus Navigator',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                if (width > 520)
                                  const Text(
                                    'MIT Academy of Engineering, Alandi',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isCompact) const Spacer(),
                  if (!isCompact) ...[
                    _NavButton(
                      label: 'Home',
                      icon: Icons.home_outlined,
                      selected: activeTab == CampusTab.home,
                      onTap: () => onSelectTab(CampusTab.home),
                    ),
                    const SizedBox(width: 6),
                    _NavButton(
                      label: 'Locations',
                      icon: Icons.apartment_outlined,
                      selected: activeTab == CampusTab.locations,
                      onTap: () => onSelectTab(CampusTab.locations),
                    ),
                    const SizedBox(width: 6),
                    _NavButton(
                      label: 'Campus Map',
                      icon: Icons.map_outlined,
                      selected: activeTab == CampusTab.map,
                      onTap: () => onSelectTab(CampusTab.map),
                    ),
                    const SizedBox(width: 6),
                    _NavButton(
                      label: 'QR Scanner',
                      icon: Icons.qr_code_scanner_outlined,
                      selected: activeTab == CampusTab.scanner,
                      onTap: () => onSelectTab(CampusTab.scanner),
                    ),
                    const SizedBox(width: 10),
                  ],
                  IconButton(
                    tooltip: isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
                    onPressed: onToggleTheme,
                    icon: Icon(
                      isDarkMode
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: Colors.white,
                    ),
                  ),
                  if (isCompact) ...[
                    const SizedBox(width: 4),
                    PopupMenuButton<CampusTab>(
                      tooltip: 'Navigation menu',
                      icon: const Icon(Icons.menu, color: Colors.white),
                      onSelected: onSelectTab,
                      itemBuilder: (context) => [
                        _buildMenuItem(
                          CampusTab.home,
                          'Home',
                          Icons.home_outlined,
                        ),
                        _buildMenuItem(
                          CampusTab.locations,
                          'Explore Locations',
                          Icons.apartment_outlined,
                        ),
                        _buildMenuItem(
                          CampusTab.map,
                          'Campus Map',
                          Icons.map_outlined,
                        ),
                        _buildMenuItem(
                          CampusTab.scanner,
                          'QR Scanner',
                          Icons.qr_code_scanner_outlined,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<CampusTab> _buildMenuItem(
    CampusTab tab,
    String label,
    IconData icon,
  ) {
    final isSelected = activeTab == tab;
    return PopupMenuItem<CampusTab>(
      value: tab,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: isSelected ? const Color(0xFF1F4FD8) : null,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? const Color(0xFF1F4FD8) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: selected ? const Color(0xFF0B1F4D) : Colors.white,
        backgroundColor: selected ? const Color(0xFFF5A623) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
