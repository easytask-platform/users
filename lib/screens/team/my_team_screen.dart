import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/user.dart';
import 'package:users/services/user_service.dart';
import 'package:users/widgets/states.dart';

/// Manager-only, read-only team member list (decision D5). GET /users scopes
/// managers to their managed teams/projects. Tapping a member opens the task
/// list filtered to their tasks. No user administration here — that is
/// dashboard/admin territory.
class MyTeamScreen extends StatefulWidget {
  const MyTeamScreen({super.key});

  @override
  State<MyTeamScreen> createState() => _MyTeamScreenState();
}

class _MyTeamScreenState extends State<MyTeamScreen> {
  final _service = Get.find<UserService>();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  final List<User> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 0;
  Object? _error;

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
    _searchController.dispose();
    _scrollController.dispose();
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
        sort: 'fullName,asc',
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
        sort: 'fullName,asc',
        page: _page + 1,
      );
      setState(() {
        _page += 1;
        _items.addAll(page.items);
        _hasMore = page.hasMore;
      });
    } catch (_) {
      // Pagination failure is non-fatal.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(title: Text(context.l10n.homeStatMyTeam)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 400), _load);
              },
              decoration: InputDecoration(
                hintText: context.l10n.teamSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? ErrorState(error: _error!, onRetry: _load)
                    : _items.isEmpty
                        ? EmptyState(
                            icon: Icons.groups_outlined,
                            message: context.l10n.teamEmpty,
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
                                final user = _items[i];
                                return Card(
                                  color: context.appColors.surface,
                                  elevation: 0.5,
                                  margin: const EdgeInsets.only(bottom: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    onTap: () =>
                                        Get.toNamed('/tasks', arguments: {
                                      'assigneeId': user.id,
                                      'assigneeName': user.fullName,
                                    }),
                                    leading: CircleAvatar(
                                      backgroundColor: user.active
                                          ? context.appColors.primaryLight
                                          : context.appColors.faint,
                                      child: Text(
                                        user.fullName.isEmpty
                                            ? '?'
                                            : user.fullName[0].toUpperCase(),
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                    ),
                                    title: Text(user.fullName),
                                    subtitle: Text(
                                      '${user.email}\n${Labels.role(user.role)}'
                                      '${user.active ? '' : ' · ${context.l10n.teamInactive}'}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    isThreeLine: true,
                                    trailing:
                                        const Icon(Icons.chevron_right),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
