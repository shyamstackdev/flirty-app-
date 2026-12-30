import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models/content_models.dart';

class EditorialSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EditorialSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: FlirtlyTypography.section(color: cs.onSurface, size: 19),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(48, 44),
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class EmptyEditorialState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyEditorialState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: cs.primary, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: FlirtlyTypography.section(color: cs.onSurface, size: 19),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 14),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Reusable editorial card for quotes, flirty lines, and messages.
class ContentItemTile extends ConsumerWidget {
  final ContentItem item;
  final VoidCallback? onTap;
  final VoidCallback? onOpenStudio;
  final bool showTypeBadge;

  const ContentItemTile({
    super.key,
    required this.item,
    this.onTap,
    this.onOpenStudio,
    this.showTypeBadge = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final db = ref.read(dbProvider);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (showTypeBadge) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.type.label.toUpperCase(),
                      style: FlirtlyTypography.overline(color: cs.primary),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    item.category,
                    style: FlirtlyTypography.label(color: cs.onSurfaceVariant, size: 11.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  item.mood,
                  style: FlirtlyTypography.label(
                    color: cs.primary.withValues(alpha: 0.78),
                    size: 11,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (item.title != null && item.title!.isNotEmpty) ...[
              Text(
                item.title!,
                style: FlirtlyTypography.section(color: cs.onSurface, size: 17),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              item.type == ContentType.poem
                  ? item.body.split('\n').take(4).join('\n')
                  : item.body,
              maxLines: item.type == ContentType.poem ? 4 : 6,
              overflow: TextOverflow.ellipsis,
              style: item.type == ContentType.quote || item.type == ContentType.poem
                  ? FlirtlyTypography.literary(color: cs.onSurface, size: 16.5, height: 1.55)
                  : FlirtlyTypography.body(color: cs.onSurface, size: 14.5),
            ),
            if (item.authorName != null && item.authorName!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '— ${item.authorName}',
                style: FlirtlyTypography.literary(
                  color: cs.onSurfaceVariant,
                  size: 13.5,
                  style: FontStyle.italic,
                  height: 1.3,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                _TinyIconAction(
                  icon: item.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: item.isFavorite ? cs.primary : cs.onSurfaceVariant,
                  tooltip: 'Favorite',
                  onTap: () async {
                    await db.toggleFavorite(item.id);
                    ref.read(dataRefreshProvider.notifier).bump();
                  },
                ),
                const SizedBox(width: 4),
                _TinyIconAction(
                  icon: item.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: item.isBookmarked ? cs.primary : cs.onSurfaceVariant,
                  tooltip: 'Bookmark',
                  onTap: () async {
                    await db.toggleBookmark(item.id);
                    ref.read(dataRefreshProvider.notifier).bump();
                  },
                ),
                const SizedBox(width: 4),
                _TinyIconAction(
                  icon: Icons.copy_rounded,
                  color: cs.onSurfaceVariant,
                  tooltip: 'Copy',
                  onTap: () {
                    final credit = item.authorName != null ? '\n— ${item.authorName}' : '';
                    Clipboard.setData(ClipboardData(text: '${item.body}$credit'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard'), duration: Duration(seconds: 1)),
                    );
                  },
                ),
                const SizedBox(width: 4),
                _TinyIconAction(
                  icon: Icons.share_outlined,
                  color: cs.onSurfaceVariant,
                  tooltip: 'Share',
                  onTap: () {
                    final credit = item.authorName != null ? '\n— ${item.authorName}' : '';
                    SharePlus.instance.share(
                      ShareParams(text: '${item.body}$credit\n\nShared via Flirtly'),
                    );
                  },
                ),
                const Spacer(),
                if (onOpenStudio != null && item.canExport)
                  IconButton(
                    onPressed: onOpenStudio,
                    tooltip: 'Open in Design Studio',
                    icon: const Icon(Icons.palette_outlined, size: 20),
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    padding: const EdgeInsets.all(8),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TinyIconAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _TinyIconAction({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 20, color: color),
      visualDensity: VisualDensity.standard,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      padding: const EdgeInsets.all(8),
    );
  }
}
