import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../models.dart';
import '../../utils/formatters.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const TabBar(
          tabs: [
            Tab(text: 'Medical'),
            Tab(text: 'Grooming'),
          ],
        ),
        body: const TabBarView(
          children: [
            HistoryList(type: HistoryType.medical),
            HistoryList(type: HistoryType.grooming),
          ],
        ),
      ),
    );
  }
}

class HistoryList extends StatefulWidget {
  const HistoryList({super.key, required this.type});

  final HistoryType type;

  @override
  State<HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<HistoryList> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final query = _searchController.text.trim().toLowerCase();
        final items = appState.historyForCurrentUser(widget.type).where((record) {
          if (query.isEmpty) {
            return true;
          }
          return record.title.toLowerCase().contains(query) ||
              (record.notes ?? '').toLowerCase().contains(query);
        }).toList();

        return RefreshIndicator(
          onRefresh: appState.refreshHistory,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Search history',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              if (items.isEmpty)
                _EmptyHistoryState(type: widget.type)
              else
                ...items.map(
                  (record) => Card(
                    child: ListTile(
                      title: Text(record.title),
                      subtitle: Text(formatDateTime(record.dateTime)),
                      trailing: Text(historyTypeLabel(record.type)),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({required this.type});

  final HistoryType type;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.history, size: 48),
          const SizedBox(height: 12),
          Text(
            'No ${historyTypeLabel(type).toLowerCase()} history yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text('Pull down to refresh once records are available.'),
        ],
      ),
    );
  }
}
