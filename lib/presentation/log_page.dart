import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/log_store.dart';
import '../data/workbook.dart';
import '../domain/log_entry.dart';
import 'entry_form.dart';

class LogPage extends StatefulWidget {
  const LogPage({super.key, required this.store});

  final LogStore store;

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  List<LogEntry> _entries = [];
  EntryKind? _filter;
  bool _loading = true;
  bool _loadFailed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final entries = await widget.store.load();
      if (mounted) setState(() => _entries = _sorted(entries));
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<LogEntry> _sorted(List<LogEntry> entries) => entries
    ..sort((a, b) {
      final date = b.date.compareTo(a.date);
      return date == 0 ? b.id.compareTo(a.id) : date;
    });

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(List<LogEntry> entries) async {
    setState(() => _busy = true);
    try {
      await widget.store.save(entries);
      if (mounted) setState(() => _entries = _sorted(entries));
    } catch (_) {
      if (mounted) _message('Could not save the log. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(EntryKind kind, [LogEntry? existing]) async {
    final entry = await Navigator.of(context).push<LogEntry>(
      MaterialPageRoute(
        builder: (context) => EntryForm(
          kind: kind,
          existing: existing,
          latestKm: _entries.firstOrNull?.odometer,
        ),
      ),
    );
    if (entry == null || !mounted) return;
    await _save([
      for (final item in _entries)
        if (item.id != entry.id) item,
      entry,
    ]);
  }

  Future<void> _delete(LogEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: Text(
          '${entry.kind.label} · ${entry.day} · ${entry.odometer} km',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _save(_entries.where((item) => item.id != entry.id).toList());
    }
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final file = await exportWorkbook(_entries);
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              file.path,
              mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) _message('Could not export the workbook. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static IconData _icon(EntryKind kind) => switch (kind) {
    EntryKind.fuel => Icons.local_gas_station_outlined,
    EntryKind.service => Icons.build_outlined,
    EntryKind.odometer => Icons.speed_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final ready = !_loading && !_loadFailed && !_busy;
    final shown = _entries.where(
      (entry) => _filter == null || entry.kind == _filter,
    );
    final spent = _entries.fold<double>(
      0,
      (total, entry) => total + (entry.cost ?? 0),
    );
    final km = _entries.firstOrNull?.odometer;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Car Service Log'),
        actions: [
          IconButton(
            tooltip: 'Export XLSX',
            onPressed: ready && _entries.isNotEmpty ? _export : null,
            icon: const Icon(Icons.ios_share),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not open your saved log.'),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (_busy) const LinearProgressIndicator(),
                  Card.filled(
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            child: _Metric(
                              label: 'Latest odometer',
                              value: km == null ? '—' : '$km km',
                            ),
                          ),
                          Expanded(
                            child: _Metric(
                              label: 'Total spent',
                              value: '${spent.toStringAsFixed(2)} MDL',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final kind in EntryKind.values)
                        FilledButton.tonalIcon(
                          onPressed: ready ? () => _edit(kind) : null,
                          icon: Icon(_icon(kind)),
                          label: Text(kind.label),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('History', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final kind in [null, ...EntryKind.values])
                        ChoiceChip(
                          label: Text(kind?.label ?? 'All'),
                          selected: _filter == kind,
                          onSelected: (_) => setState(() => _filter = kind),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        _entries.isEmpty
                            ? 'Add your first fuel, service, or odometer entry.'
                            : 'No entries in this category.',
                      ),
                    ),
                  for (final entry in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: Icon(_icon(entry.kind)),
                          title: Text(
                            entry.category.isEmpty
                                ? 'Odometer'
                                : entry.category,
                          ),
                          subtitle: Text(
                            [
                              '${entry.day} · ${entry.odometer} km',
                              if (entry.cost case final cost?)
                                '${cost.toStringAsFixed(2)} MDL',
                              if (entry.liters case final liters?)
                                '$liters L · ${entry.pricePerLiter!.toStringAsFixed(2)} MDL/L',
                              if (entry.details.isNotEmpty) entry.details,
                            ].join('\n'),
                          ),
                          onTap: ready ? () => _edit(entry.kind, entry) : null,
                          trailing: PopupMenuButton<String>(
                            enabled: ready,
                            onSelected: (action) => action == 'edit'
                                ? _edit(entry.kind, entry)
                                : _delete(entry),
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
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
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      Text(value, style: Theme.of(context).textTheme.titleMedium),
    ],
  );
}
