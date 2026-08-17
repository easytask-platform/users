import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/activity.dart';
import 'package:users/services/activity_service.dart';
import 'package:users/widgets/states.dart';

class ActivitySection extends StatefulWidget {
  final String taskId;

  const ActivitySection({super.key, required this.taskId});

  @override
  State<ActivitySection> createState() => _ActivitySectionState();
}

class _ActivitySectionState extends State<ActivitySection>
    with AutomaticKeepAliveClientMixin {
  final _service = Get.find<ActivityService>();

  List<Activity> _items = [];
  bool _loading = true;
  Object? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.list(widget.taskId);
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorState(error: _error!, onRetry: _load);
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.history,
        message: context.l10n.activityEmpty,
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        itemBuilder: (context, i) {
          final a = _items[i];
          final isStatusChange = a.oldValue != null && a.newValue != null;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Labels.eventIcon(a.eventType),
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: a.actor.fullName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                            TextSpan(
                              text:
                                  '  ${Labels.eventType(a.eventType)}',
                              style:
                                  TextStyle(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                        style: const TextStyle(fontSize: 13.5),
                      ),
                      if (isStatusChange) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${_pretty(a.oldValue!)} → ${_pretty(a.newValue!)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ] else if (a.newValue != null &&
                          a.newValue!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          _pretty(a.newValue!),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        Labels.dateTime(a.createdAt),
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Status enum values become friendly labels; anything else passes through.
  String _pretty(String value) =>
      Labels.statuses.contains(value) ? Labels.status(value) : value;
}
