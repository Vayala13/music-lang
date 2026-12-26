import 'package:material_ui/material_ui.dart';

const pickerGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisSpacing: 16,
  crossAxisSpacing: 16,
  mainAxisExtent: 156,
);

class PickerCard extends StatelessWidget {
  const PickerCard({
    super.key,
    required this.title,
    required this.color,
    required this.songCount,
    required this.onTap,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color color;
  final int songCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSongs = songCount > 0;
    return Opacity(
      opacity: hasSongs ? 1 : 0.55,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: Color.alphaBlend(
          color.withValues(alpha: 0.22),
          theme.colorScheme.surfaceContainer,
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) Icon(icon, size: 32, color: color),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (subtitle != null) Text(subtitle!),
                        ],
                      ),
                    ),
                  ),
                ),
                Text(switch (songCount) {
                  0 => 'No songs yet',
                  1 => '1 song',
                  _ => '$songCount songs',
                }, style: theme.textTheme.labelLarge?.copyWith(color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
