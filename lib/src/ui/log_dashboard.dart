import 'package:flutter/material.dart';
import '../models/log_entry.dart';
import '../models/event_entry.dart';
import '../services/log_service.dart';
import '../services/event_tracker.dart';
import '../services/log_processor.dart';
import '../utils/log_exporter.dart';
import 'log_viewer.dart';
import 'event_viewer.dart';

/// Main dashboard widget for logs and events
class LogDashboard extends StatefulWidget {
  final String title;
  final bool showLogs;
  final bool showEvents;
  final bool showStatistics;
  final Color? primaryColor;

  const LogDashboard({
    Key? key,
    this.title = 'Log Dashboard',
    this.showLogs = true,
    this.showEvents = true,
    this.showStatistics = true,
    this.primaryColor,
  }) : super(key: key);

  @override
  State<LogDashboard> createState() => _LogDashboardState();
}

class _LogDashboardState extends State<LogDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<LogEntry> _logs = [];
  List<EventEntry> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    int tabCount = 0;
    if (widget.showStatistics) tabCount++;
    if (widget.showLogs) tabCount++;
    if (widget.showEvents) tabCount++;
    
    _tabController = TabController(length: tabCount, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    _logs = await LogService().getAllLogs();
    _events = await EventTracker().getAllEvents();
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        elevation: 0,
        backgroundColor: widget.primaryColor ?? theme.colorScheme.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            if (widget.showStatistics)
              const Tab(icon: Icon(Icons.dashboard), text: 'Overview'),
            if (widget.showLogs)
              const Tab(icon: Icon(Icons.list_alt), text: 'Logs'),
            if (widget.showEvents)
              const Tab(icon: Icon(Icons.event), text: 'Events'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export_logs_json',
                child: Text('Export Logs as JSON'),
              ),
              const PopupMenuItem(
                value: 'export_logs_csv',
                child: Text('Export Logs as CSV'),
              ),
              const PopupMenuItem(
                value: 'export_events_json',
                child: Text('Export Events as JSON'),
              ),
              const PopupMenuItem(
                value: 'clear_logs',
                child: Text('Clear Logs'),
              ),
              const PopupMenuItem(
                value: 'clear_events',
                child: Text('Clear Events'),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                if (widget.showStatistics)
                  _buildStatisticsTab(),
                if (widget.showLogs)
                  LogViewer(logs: _logs, onRefresh: _loadData),
                if (widget.showEvents)
                  EventViewer(events: _events, onRefresh: _loadData),
              ],
            ),
    );
  }

  Widget _buildStatisticsTab() {
    final logStats = LogProcessor.processLogs(_logs);
    final eventStats = LogProcessor.processEvents(_events);
    final patterns = LogProcessor.findPatterns(_logs);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverviewCards(logStats, eventStats),
          const SizedBox(height: 24),
          _buildLogLevelDistribution(logStats),
          const SizedBox(height: 24),
          if (logStats.logsByTag.isNotEmpty) ...[
            _buildTopTags(logStats),
            const SizedBox(height: 24),
          ],
          if (eventStats.eventsByName.isNotEmpty) ...[
            _buildTopEvents(eventStats),
            const SizedBox(height: 24),
          ],
          if (patterns.isNotEmpty) ...[
            _buildPatterns(patterns),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewCards(
    LogStatistics logStats,
    EventStatistics eventStats,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Logs',
            logStats.totalLogs.toString(),
            Icons.list_alt,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Errors',
            logStats.errorsCount.toString(),
            Icons.error,
            Colors.red,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Events',
            eventStats.totalEvents.toString(),
            Icons.event,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.8),
            color,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogLevelDistribution(LogStatistics stats) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Log Level Distribution',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...stats.logsByLevel.entries.map((entry) {
              final percentage = stats.totalLogs > 0
                  ? (entry.value / stats.totalLogs * 100).toStringAsFixed(1)
                  : '0.0';
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(entry.key.icon, size: 16, color: entry.key.color),
                            const SizedBox(width: 8),
                            Text(entry.key.displayName),
                          ],
                        ),
                        Text(
                          '${entry.value} ($percentage%)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: entry.value / stats.totalLogs,
                        backgroundColor: entry.key.color.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation(entry.key.color),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTopTags(LogStatistics stats) {
    final theme = Theme.of(context);
    final topTags = stats.logsByTag.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.label, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Top Tags',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: topTags.take(10).map((entry) {
                return Chip(
                  avatar: CircleAvatar(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    child: Text(entry.value.toString()),
                  ),
                  label: Text(entry.key),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopEvents(EventStatistics stats) {
    final theme = Theme.of(context);
    final topEvents = stats.eventsByName.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Top Events',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...topEvents.take(5).map((entry) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    entry.value.toString(),
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(entry.key),
                trailing: const Icon(Icons.chevron_right),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPatterns(List<String> patterns) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                Text(
                  'Detected Patterns',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...patterns.map((pattern) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.priority_high, color: Colors.orange.shade700, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pattern,
                        style: TextStyle(color: Colors.orange.shade900),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _handleMenuAction(String action) async {
    switch (action) {
      case 'export_logs_json':
        final json = LogExporter.exportLogsAsJson(_logs);
        _showExportDialog('Logs (JSON)', json);
        break;
      case 'export_logs_csv':
        final csv = LogExporter.exportLogsAsCsv(_logs);
        _showExportDialog('Logs (CSV)', csv);
        break;
      case 'export_events_json':
        final json = LogExporter.exportEventsAsJson(_events);
        _showExportDialog('Events (JSON)', json);
        break;
      case 'clear_logs':
        final confirm = await _showConfirmDialog('Clear all logs?');
        if (confirm == true) {
          await LogService().clearLogs();
          _loadData();
        }
        break;
      case 'clear_events':
        final confirm = await _showConfirmDialog('Clear all events?');
        if (confirm == true) {
          await EventTracker().clearEvents();
          _loadData();
        }
        break;
    }
  }

  void _showExportDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export $title'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              content,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showConfirmDialog(String message) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
