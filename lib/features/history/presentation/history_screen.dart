import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../result/presentation/result_screen.dart';
import '../data/history_repository.dart';

/// History screen with Scanned, Created, and Favorites tabs.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  HistoryFilter get _currentFilter {
    return switch (_tabController.index) {
      0 => HistoryFilter.scanned,
      1 => HistoryFilter.created,
      _ => HistoryFilter.favorites,
    };
  }

  Future<void> _confirmClearAll() async {
    final filter = _currentFilter;
    final label = switch (filter) {
      HistoryFilter.scanned => 'Scanned history',
      HistoryFilter.created => 'Created history',
      HistoryFilter.favorites => 'Favorites',
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear $label?'),
        content: Text(
          filter == HistoryFilter.favorites
              ? 'This will unmark all favorites. Your scanned and created items stay intact.'
              : 'This will permanently remove all items in $label.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(historyRepositoryProvider).clearFilter(filter);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Clear tab',
            onPressed: _confirmClearAll,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Scanned'),
            Tab(text: 'Created'),
            Tab(text: 'Favorites'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search codes, URLs, formats...',
              leading: const Icon(Icons.search_rounded),
              trailing: _searchQuery.isNotEmpty
                  ? [
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ]
                  : null,
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _HistoryTabList(
                  filter: HistoryFilter.scanned,
                  query: _searchQuery,
                ),
                _HistoryTabList(
                  filter: HistoryFilter.created,
                  query: _searchQuery,
                ),
                _HistoryTabList(
                  filter: HistoryFilter.favorites,
                  query: _searchQuery,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTabList extends ConsumerWidget {
  const _HistoryTabList({
    required this.filter,
    required this.query,
  });

  final HistoryFilter filter;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(historyRepositoryProvider);
    return StreamBuilder<List<HistoryItem>>(
      stream: repo.watchItems(filter, query: query),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <HistoryItem>[];
        if (snapshot.connectionState == ConnectionState.waiting &&
            items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (items.isEmpty) {
          return EmptyStateView(
            icon: filter == HistoryFilter.favorites
                ? Icons.star_outline_rounded
                : Icons.history_rounded,
            title: query.isNotEmpty ? 'No matching codes' : 'Nothing here yet',
            message: query.isNotEmpty
                ? 'Try a different search keyword.'
                : switch (filter) {
                    HistoryFilter.scanned =>
                      'Codes you scan will appear here.',
                    HistoryFilter.created =>
                      'QR codes and barcodes you create will appear here.',
                    HistoryFilter.favorites =>
                      'Star any code to keep it handy here.',
                  },
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          separatorBuilder: (_, _) =>
              const Divider(height: 1, indent: 16, endIndent: 16),
          itemBuilder: (context, index) {
            final item = items[index];
            return Dismissible(
              key: ValueKey('history-${filter.name}-${item.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: Theme.of(context).colorScheme.errorContainer,
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
              onDismissed: (_) async {
                await repo.deleteItem(item.id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: const Text('Entry deleted'),
                      action: SnackBarAction(
                        label: 'Undo',
                        onPressed: () => repo.restoreItem(item),
                      ),
                    ),
                  );
              },
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${item.contentType} • ${item.formatName}'
                  '${item.subtitle != null && item.subtitle!.isNotEmpty ? ' • ${item.subtitle}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: item.isFavorite
                      ? 'Remove favorite'
                      : 'Add to favorites',
                  onPressed: () => repo.setFavorite(item.id, !item.isFavorite),
                  icon: Icon(
                    item.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: item.isFavorite ? Colors.amber : null,
                  ),
                ),
                onTap: () {
                  context.push(
                    '/result',
                    extra: ResultRouteArgs(
                      rawValue: item.rawValue,
                      formatName: item.formatName,
                      historyId: item.id,
                      isFavorite: item.isFavorite,
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
