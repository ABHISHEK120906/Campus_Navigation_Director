import 'package:material_ui/material_ui.dart';

import 'app_header.dart';

/// Clean academic footer displayed at the bottom of scrollable pages.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key, required this.onSelectTab});

  final ValueChanged<CampusTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFEFF2F9),
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFDCE3F0),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 16,
            spacing: 24,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'MIT Academy of Engineering, Alandi (D.), Pune – 412 105',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'College Campus Navigation Website • Data verified from NAAC 4.1.1 Infrastructure Document (5 Buildings, 138 Rooms).',
                    style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton(
                    onPressed: () => onSelectTab(CampusTab.home),
                    child: const Text('Home'),
                  ),
                  TextButton(
                    onPressed: () => onSelectTab(CampusTab.locations),
                    child: const Text('Locations'),
                  ),
                  TextButton(
                    onPressed: () => onSelectTab(CampusTab.map),
                    child: const Text('Campus Map'),
                  ),
                  TextButton(
                    onPressed: () => onSelectTab(CampusTab.scanner),
                    child: const Text('QR Scanner'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
