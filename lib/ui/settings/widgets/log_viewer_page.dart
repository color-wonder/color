import 'dart:async';
import 'package:flutter/material.dart';
import 'package:color/data/services/file_logger_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';

class LogViewerPage extends StatefulWidget {
  const LogViewerPage({super.key});

  @override
  State<LogViewerPage> createState() => _LogViewerPageState();
}

class _LogViewerPageState extends State<LogViewerPage> {
  // Config
  bool _autoRefresh = true;
  int _lineCount = 500; // 100, 500, 1000, -1 (All)
  String _levelFilter = 'ALL'; // ALL, WARNING, SEVERE
  String _searchQuery = '';

  // State
  List<String> _logFiles = [];
  String? _selectedFile;
  final List<String> _logLines = [];
  Timer? _refreshTimer;
  int _currentFileOffset = 0;
  bool _isLoading = false;
  bool _isSearching = false;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  /// Filters
  final List<int> _lineOptions = [100, 500, 1000, -1];
  final List<String> _levelOptions = ['ALL', 'WARNING', 'SEVERE'];

  @override
  void initState() {
    super.initState();
    _loadLogFiles();
    _startAutoRefresh();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(AppDurations.sec1, (timer) {
      if (_autoRefresh && _selectedFile != null && !_isLoading) {
        _checkAndLoadNewLogs();
      }
    });
  }

  Future<void> _loadLogFiles() async {
    setState(() => _isLoading = true);
    try {
      final files = await FileLoggerService.instance.getLogFilePaths();
      if (mounted) {
        setState(() {
          _logFiles = files;
          if (files.isNotEmpty && _selectedFile == null) {
            _selectedFile = files.first;
            _loadLogs(isInitial: true);
          } else {
            _isLoading = false;
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint('Error loading log files: $e');
    }
  }

  /// Initial load or full reload of the file
  Future<void> _loadLogs({bool isInitial = false}) async {
    if (_selectedFile == null) return;

    setState(() => _isLoading = true);

    try {
      final snapshot =
          await FileLoggerService.instance.readLogFile(_selectedFile!);
      if (snapshot == null) {
        _logLines.clear();
        _currentFileOffset = 0;
        return;
      }
      _logLines.clear();
      _logLines.addAll(snapshot.lines);
      _currentFileOffset = snapshot.length; // Update offset to end of file

      setState(() {});

      // Scroll to bottom on initial load
      if (isInitial) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController
                .jumpTo(_scrollController.position.maxScrollExtent);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading logs: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Incremental load
  Future<void> _checkAndLoadNewLogs() async {
    if (_selectedFile == null) return;

    try {
      final update = await FileLoggerService.instance
          .readLogFileUpdate(_selectedFile!, _currentFileOffset);
      if (update == null) return;
      if (update.truncated) {
        // File truncated or rotated? Reload fully.
        _loadLogs();
        return;
      }
      final newLines = update.lines;
      if (newLines.isNotEmpty) {
        if (mounted) {
          setState(() {
            _logLines.addAll(newLines);
            _currentFileOffset = update.length;
          });
          // Auto-scroll to bottom if already at bottom
          if (_scrollController.hasClients) {
            final pos = _scrollController.position;
            if (pos.pixels >= pos.maxScrollExtent - 50) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: AppDurations.ms200,
                  curve: Curves.easeOut,
                );
              });
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error reading new logs: $e');
    }
  }

  List<String> _getFilteredLines() {
    List<String> lines = _logLines;

    // 1. Search Filter
    if (_searchQuery.isNotEmpty) {
      lines = lines
          .where(
              (line) => line.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // 2. Level Filter
    if (_levelFilter != 'ALL') {
      // If WARNING, include WARNING and SEVERE
      if (_levelFilter == 'WARNING') {
        lines = lines
            .where(
                (line) => line.contains('WARNING') || line.contains('SEVERE'))
            .toList();
      } else if (_levelFilter == 'SEVERE') {
        lines = lines.where((line) => line.contains('SEVERE')).toList();
      }
    }

    // 3. Line Count Limit
    // We modify the VIEW, not the source data (_logLines), so we can toggle back to ALL easily.
    if (_lineCount != -1 && lines.length > _lineCount) {
      lines = lines.sublist(lines.length - _lineCount);
    }

    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final filteredLines = _getFilteredLines();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: UserStorage.l10n.logViewerSearchHint,
                  border: InputBorder.none,
                ),
                style:
                    AppTextStyles.plain.copyWith(color: AppColors.textPrimary),
              )
            : Text(UserStorage.l10n.logViewer),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  _searchQuery = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          if (!_isSearching)
            Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.s12, horizontal: AppSpacing.s8),
              child: _buildLogFileSelector(),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildControlBar(filteredLines.length),
          Expanded(
            child: _isLoading && _logLines.isEmpty
                ? Center(child: AgentLogoLoading())
                : SelectionArea(
                    child: Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      radius: const Radius.circular(AppRadius.s4),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(AppSpacing.s8),
                        itemCount: filteredLines.length,
                        itemBuilder: (context, index) {
                          final line = filteredLines[index];
                          return Text(
                            line,
                            style: AppTextStyles.size12.copyWith(
                                fontFamily: 'Courier',
                                color: _getLineColor(line)),
                          );
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'scroll_up',
            mini: true,
            onPressed: () {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  0,
                  duration: AppDurations.ms300,
                  curve: Curves.easeOut,
                );
              }
            },
            child: const Icon(Icons.arrow_upward),
          ),
          const SizedBox(height: AppSpacing.s10),
          FloatingActionButton(
            heroTag: 'scroll_down',
            mini: true,
            onPressed: () {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: AppDurations.ms300,
                  curve: Curves.easeOut,
                );
              }
            },
            child: const Icon(Icons.arrow_downward),
          ),
        ],
      ),
    );
  }

  Color _getLineColor(String line) {
    if (line.contains('SEVERE')) return AppColors.danger;
    if (line.contains('WARNING')) return AppColors.warning;
    return AppColors.textPrimary;
  }

  Widget _buildLogFileSelector() {
    if (_logFiles.isEmpty) {
      return const SizedBox.shrink();
    }

    return DropdownButton<String>(
      value: _selectedFile,
      underline: const SizedBox(),
      style: AppTextStyles.size14.copyWith(color: AppColors.textPrimary),
      dropdownColor: AppColors.cardBackground,
      items: _logFiles.map((file) {
        final name = file.split('/').last;
        return DropdownMenuItem(
          value: file,
          child: Text(name),
        );
      }).toList(),
      onChanged: (String? newValue) {
        if (newValue != null && newValue != _selectedFile) {
          setState(() {
            _selectedFile = newValue;
            _logLines.clear();
            _currentFileOffset = 0;
          });
          _loadLogs(isInitial: true);
        }
      },
    );
  }

  Widget _buildControlBar(int currentCount) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
      color: AppColors.surfaceMuted,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Auto Refresh
            Row(
              children: [
                Text(UserStorage.l10n.autoRefresh, style: AppTextStyles.size12),
                Switch(
                  value: _autoRefresh,
                  onChanged: (val) => setState(() => _autoRefresh = val),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.s16),

            // Line Count
            Row(
              children: [
                Text(UserStorage.l10n.lineCount, style: AppTextStyles.size12),
                DropdownButton<int>(
                  value: _lineCount,
                  isDense: true,
                  underline: const SizedBox(),
                  items: _lineOptions.map((n) {
                    return DropdownMenuItem(
                      value: n,
                      child: Text(n == -1 ? UserStorage.l10n.all : '$n'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _lineCount = val);
                  },
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.s16),

            // Level
            Row(
              children: [
                Text(UserStorage.l10n.logLevel, style: AppTextStyles.size12),
                DropdownButton<String>(
                  value: _levelFilter,
                  isDense: true,
                  underline: const SizedBox(),
                  items: _levelOptions
                      .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _levelFilter = val);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
