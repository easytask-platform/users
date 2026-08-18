import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/user.dart';
import 'package:users/services/user_service.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/widgets/states.dart';

/// Bottom-sheet user selector backed by GET /users (manager-only endpoint).
/// Used for assignee selection, assignee filters and project members (D5).
class UserPicker extends StatefulWidget {
  final Set<String> excludeIds;
  final Set<String> initiallySelectedIds;
  final bool multi;
  final String title;

  const UserPicker({
    super.key,
    this.excludeIds = const {},
    this.initiallySelectedIds = const {},
    this.multi = false,
    this.title = 'Select user',
  });

  /// Single-select. Returns the chosen user or null.
  static Future<User?> pickOne(
    BuildContext context, {
    Set<String> excludeIds = const {},
    String title = 'Select user',
  }) async {
    final result = await showModalBottomSheet<List<User>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => UserPicker(excludeIds: excludeIds, title: title),
    );
    return (result == null || result.isEmpty) ? null : result.first;
  }

  /// Multi-select. Returns the full selection or null when dismissed.
  static Future<List<User>?> pickMany(
    BuildContext context, {
    Set<String> initiallySelectedIds = const {},
    String title = 'Select users',
  }) {
    return showModalBottomSheet<List<User>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => UserPicker(
        multi: true,
        initiallySelectedIds: initiallySelectedIds,
        title: title,
      ),
    );
  }

  @override
  State<UserPicker> createState() => _UserPickerState();
}

class _UserPickerState extends State<UserPicker> {
  final _service = Get.find<UserService>();
  final _searchController = TextEditingController();
  Timer? _debounce;

  final List<User> _items = [];
  final Map<String, User> _selected = {};
  bool _loading = true;
  bool _hasMore = true;
  int _page = 0;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({bool append = false}) async {
    final l10n = context.l10n;
    if (!append) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final page = await _service.list(
        search: _searchController.text.trim(),
        active: true,
        page: append ? _page + 1 : 0,
        sort: 'fullName,asc',
      );
      setState(() {
        if (append) {
          _page += 1;
          _items.addAll(page.items);
        } else {
          _page = 0;
          _items
            ..clear()
            ..addAll(page.items);
        }
        // Track initially-selected users once their objects are known.
        for (final u in page.items) {
          if (widget.initiallySelectedIds.contains(u.id) &&
              !_selected.containsKey(u.id) &&
              !_removedInitial.contains(u.id)) {
            _selected[u.id] = u;
          }
        }
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        // A failed "load more" keeps the already-shown users; only an initial
        // load surfaces the full-screen error.
        if (!append) _error = e;
      });
      if (append) showApiError(e, title: l10n.pickerLoadMoreFailed);
    }
  }

  final Set<String> _removedInitial = {};

  void _toggle(User user) {
    if (!widget.multi) {
      Navigator.of(context).pop([user]);
      return;
    }
    setState(() {
      if (_selected.containsKey(user.id)) {
        _selected.remove(user.id);
        if (widget.initiallySelectedIds.contains(user.id)) {
          _removedInitial.add(user.id);
        }
      } else {
        _selected[user.id] = user;
        _removedInitial.remove(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible =
        _items.where((u) => !widget.excludeIds.contains(u.id)).toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                if (widget.multi)
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_selected.values.toList()),
                    child: Text(
                        context.l10n.pickerDoneCount(_selected.length)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                _debounce?.cancel();
                _debounce =
                    Timer(const Duration(milliseconds: 400), () => _load());
              },
              decoration: InputDecoration(
                hintText: context.l10n.pickerSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? ErrorState(error: _error!, onRetry: _load)
                    : visible.isEmpty
                        ? EmptyState(
                            icon: Icons.person_search,
                            message: context.l10n.pickerNoUsers,
                          )
                        : NotificationListener<ScrollNotification>(
                            onNotification: (n) {
                              if (_hasMore &&
                                  n.metrics.pixels >
                                      n.metrics.maxScrollExtent - 200) {
                                _load(append: true);
                              }
                              return false;
                            },
                            child: ListView.builder(
                              controller: scrollController,
                              itemCount: visible.length,
                              itemBuilder: (context, i) {
                                final user = visible[i];
                                final selected =
                                    _selected.containsKey(user.id);
                                return ListTile(
                                  onTap: () => _toggle(user),
                                  leading: CircleAvatar(
                                    backgroundColor: context.appColors.primaryLight,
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
                                    '${user.email} · ${Labels.role(user.role)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: widget.multi
                                      ? Checkbox(
                                          value: selected,
                                          onChanged: (_) => _toggle(user),
                                        )
                                      : const Icon(Icons.chevron_right),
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
