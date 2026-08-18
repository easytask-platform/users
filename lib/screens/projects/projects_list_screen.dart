import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/util/permissions.dart';
import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/project.dart';
import 'package:users/services/project_service.dart';
import 'package:users/widgets/states.dart';

/// Project list with search, status filter, sort and pagination.
/// Managers get a FAB to create projects (decision D3).
class ProjectsListScreen extends StatefulWidget {
  /// True when pushed as a standalone route (shows a back button).
  final bool standalone;

  const ProjectsListScreen({super.key, this.standalone = false});

  @override
  State<ProjectsListScreen> createState() => _ProjectsListScreenState();
}

class _ProjectsListScreenState extends State<ProjectsListScreen> {
  final _service = Get.find<ProjectService>();
  final _auth = Get.find<AuthController>();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  final List<Project> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 0;
  Object? _error;

  String? _statusFilter;
  String _sort = 'dueDate,asc';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >
          _scrollController.position.maxScrollExtent - 300) {
        _loadMore();
      }
    });
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _service.list(
        search: _searchController.text.trim(),
        status: _statusFilter,
        sort: _sort,
        page: 0,
      );
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _page = 0;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _loading) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _service.list(
        search: _searchController.text.trim(),
        status: _statusFilter,
        sort: _sort,
        page: _page + 1,
      );
      setState(() {
        _page += 1;
        _items.addAll(page.items);
        _hasMore = page.hasMore;
      });
    } catch (_) {
      // Silently stop; pull-to-refresh recovers.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text(context.l10n.navProjects),
        automaticallyImplyLeading: widget.standalone,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: context.l10n.commonSort,
            onSelected: (value) {
              setState(() => _sort = value);
              _load();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                  value: 'dueDate,asc',
                  child: Text(context.l10n.sortDueDateAsc)),
              PopupMenuItem(
                  value: 'dueDate,desc',
                  child: Text(context.l10n.sortDueDateDesc)),
              PopupMenuItem(
                  value: 'name,asc', child: Text(context.l10n.sortNameAZ)),
              PopupMenuItem(
                  value: 'createdAt,desc',
                  child: Text(context.l10n.sortNewest)),
            ],
          ),
        ],
      ),
      floatingActionButton: _auth.can(Permissions.projectManage)
          ? FloatingActionButton(
              heroTag: 'fab_projects',
              backgroundColor: context.appColors.primary,
              onPressed: () async {
                await Get.toNamed('/add-project');
                _load();
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: context.l10n.projectsSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _load();
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _statusChip(null, context.l10n.commonAll),
                for (final s in Labels.projectStatuses)
                  _statusChip(s, Labels.projectStatus(s)),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? ErrorState(error: _error!, onRetry: _load)
                    : _items.isEmpty
                        ? EmptyState(
                            icon: Icons.folder_off_outlined,
                            message: context.l10n.projectsEmpty,
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount:
                                  _items.length + (_loadingMore ? 1 : 0),
                              itemBuilder: (context, i) {
                                if (i >= _items.length) {
                                  return const PaginationLoader();
                                }
                                return _ProjectCard(
                                  project: _items[i],
                                  onChanged: _load,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String? value, String label) {
    final selected = _statusFilter == value;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          setState(() => _statusFilter = value);
          _load();
        },
        selectedColor: context.appColors.primary.withValues(alpha: 0.15),
        labelStyle: TextStyle(
          color: selected ? context.appColors.primary : context.appColors.inkSoft,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback onChanged;

  const _ProjectCard({required this.project, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: context.appColors.surface,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          await Get.toNamed('/project-details',
              arguments: {'projectId': project.id});
          onChanged();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      project.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.appColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      Labels.projectStatus(project.status),
                      style: TextStyle(
                        color: context.appColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.event, size: 14, color: context.appColors.faint),
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.projectsDue(Labels.date(project.dueDate)),
                    style:
                        TextStyle(fontSize: 12, color: context.appColors.muted),
                  ),
                  const SizedBox(width: 14),
                  Icon(Icons.group_outlined,
                      size: 14, color: context.appColors.faint),
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.projectsMembersCount(project.memberCount),
                    style:
                        TextStyle(fontSize: 12, color: context.appColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: project.progressPercent / 100.0,
                        minHeight: 6,
                        backgroundColor: context.appColors.border,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${project.progressPercent}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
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
