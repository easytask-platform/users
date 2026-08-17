import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/comment.dart';
import 'package:users/models/task.dart';
import 'package:users/services/comment_service.dart';
import 'package:users/widgets/states.dart';

class CommentsSection extends StatefulWidget {
  final Task task;

  const CommentsSection({super.key, required this.task});

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection>
    with AutomaticKeepAliveClientMixin {
  final _service = Get.find<CommentService>();
  final _auth = Get.find<AuthController>();
  final _inputController = TextEditingController();

  List<Comment> _comments = [];
  bool _loading = true;
  bool _sending = false;
  Object? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final comments = await _service.list(widget.task.id);
      setState(() {
        _comments = comments;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final text = _inputController.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _service.add(widget.task.id, text);
      _inputController.clear();
      await _load();
    } catch (e) {
      showApiError(e, title: l10n.commentsSendFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _edit(Comment comment) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: comment.text);
    final newText = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.commentsEditTitle,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            TextField(controller: controller, maxLines: 4, autofocus: true),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.l10n.commonCancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      Navigator.of(context).pop(text);
                    },
                    child: Text(context.l10n.commonSave),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (newText == null || newText == comment.text) return;
    try {
      await _service.update(comment.id, newText);
      _load();
    } catch (e) {
      showApiError(e, title: l10n.commentsEditFailed);
    }
  }

  Future<void> _delete(Comment comment) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.commentsDeleteTitle),
        content: Text(context.l10n.commentsDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.remove(comment.id);
      _load();
    } catch (e) {
      showApiErrorDialog(e, title: l10n.commonDeleteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? ErrorState(error: _error!, onRetry: _load)
                  : _comments.isEmpty
                      ? EmptyState(
                          icon: Icons.chat_bubble_outline,
                          message: context.l10n.commentsEmpty,
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _comments.length,
                            itemBuilder: (context, i) =>
                                _commentTile(_comments[i]),
                          ),
                        ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    decoration:
                        InputDecoration(hintText: context.l10n.commentsAddHint),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send),
                  style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _commentTile(Comment comment) {
    final isMine = comment.author.id == _auth.user?.id;
    final edited = comment.updatedAt.isAfter(comment.createdAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  comment.author.fullName.isEmpty
                      ? '?'
                      : comment.author.fullName[0].toUpperCase(),
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.author.fullName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    Text(
                      '${Labels.dateTime(comment.createdAt)}'
                      '${edited ? ' · ${context.l10n.commentsEdited}' : ''}',
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
              if (isMine)
                PopupMenuButton<String>(
                  iconSize: 18,
                  onSelected: (action) => action == 'edit'
                      ? _edit(comment)
                      : _delete(comment),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                        value: 'edit', child: Text(context.l10n.commonEdit)),
                    PopupMenuItem(
                        value: 'delete',
                        child: Text(context.l10n.commonDelete)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(comment.text),
        ],
      ),
    );
  }
}
