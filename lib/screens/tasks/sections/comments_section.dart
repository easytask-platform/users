import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/comment.dart';
import 'package:users/models/task.dart';
import 'package:users/models/user.dart';
import 'package:users/services/comment_service.dart';
import 'package:users/services/project_service.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/user_avatar.dart';

class CommentsSection extends StatefulWidget {
  final Task task;

  const CommentsSection({super.key, required this.task});

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection>
    with AutomaticKeepAliveClientMixin {
  final _service = Get.find<CommentService>();
  final _projects = Get.find<ProjectService>();
  final _auth = Get.find<AuthController>();
  final _inputController = TextEditingController();

  List<Comment> _comments = [];
  bool _loading = true;
  bool _sending = false;
  Object? _error;

  /// P4-4 (D34): the top-level comment being replied to, or null.
  Comment? _replyTo;

  /// P4-4 (D35): mention candidates = the task's project members (readable
  /// by every project member, unlike GET /users which needs user:read).
  List<User>? _members;
  bool _membersLoading = false;

  /// Users picked from the suggestion list, keyed by id. On send, only ids
  /// whose `@Full Name` still appears in the text are submitted.
  final Map<String, User> _pickedMentions = {};

  /// Members matching the mention token currently being typed (empty = the
  /// suggestion panel is hidden).
  List<User> _suggestions = [];

  /// Start offset of the `@` of the active mention token.
  int _mentionStart = -1;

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

  // ---- Mentions -----------------------------------------------------------

  Future<void> _ensureMembersLoaded() async {
    if (_members != null || _membersLoading) return;
    _membersLoading = true;
    try {
      final members = await _projects.members(widget.task.projectId);
      if (mounted) {
        setState(() {
          _members =
              members.where((m) => m.id != _auth.user?.id).toList();
        });
        _updateSuggestions();
      }
    } catch (_) {
      // No members list (e.g. transient failure): typing @ simply shows no
      // suggestions; the comment itself still works.
      if (mounted) setState(() => _members = const []);
    } finally {
      _membersLoading = false;
    }
  }

  /// Finds the mention token being typed at the cursor: an `@` at the start
  /// of the text or after whitespace, with no newline before the cursor.
  void _updateSuggestions() {
    final text = _inputController.text;
    final cursor = _inputController.selection.baseOffset;
    final end = cursor < 0 ? text.length : cursor;
    final upToCursor = text.substring(0, end);
    final at = upToCursor.lastIndexOf('@');

    List<User> suggestions = const [];
    int mentionStart = -1;
    if (at >= 0 && (at == 0 || _isWhitespace(upToCursor[at - 1]))) {
      final query = upToCursor.substring(at + 1);
      if (!query.contains('\n') && query.length <= 40) {
        if (_members == null) {
          _ensureMembersLoaded();
        } else {
          final q = query.trim().toLowerCase();
          final completed = _pickedMentions.values.any((u) =>
              query == '${u.fullName} ' || query.startsWith('${u.fullName} '));
          if (!completed) {
            suggestions = _members!
                .where((m) => m.fullName.toLowerCase().contains(q))
                .take(6)
                .toList();
            mentionStart = at;
          }
        }
      }
    }
    setState(() {
      _suggestions = suggestions;
      _mentionStart = mentionStart;
    });
  }

  static bool _isWhitespace(String ch) => ch.trim().isEmpty;

  void _pickMention(User user) {
    final text = _inputController.text;
    final cursor = _inputController.selection.baseOffset;
    final end = cursor < 0 ? text.length : cursor;
    if (_mentionStart < 0 || _mentionStart >= end) return;
    final inserted = '@${user.fullName} ';
    final newText = text.replaceRange(_mentionStart, end, inserted);
    _pickedMentions[user.id] = user;
    _inputController.value = TextEditingValue(
      text: newText,
      selection:
          TextSelection.collapsed(offset: _mentionStart + inserted.length),
    );
    setState(() {
      _suggestions = const [];
      _mentionStart = -1;
    });
  }

  List<String> _mentionedIdsStillInText(String text) => [
        for (final u in _pickedMentions.values)
          if (text.contains('@${u.fullName}')) u.id,
      ];

  // ---- Actions ------------------------------------------------------------

  Future<void> _send() async {
    final l10n = context.l10n;
    final text = _inputController.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _service.add(
        widget.task.id,
        text,
        parentCommentId: _replyTo?.id,
        mentionedUserIds: _mentionedIdsStillInText(text),
      );
      _inputController.clear();
      _pickedMentions.clear();
      setState(() {
        _replyTo = null;
        _suggestions = const [];
        _mentionStart = -1;
      });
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
    // D34: deleting a parent cascades to its replies — say so.
    final hasReplies =
        _comments.any((c) => c.parentCommentId == comment.id);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.commentsDeleteTitle),
        content: Text(hasReplies
            ? context.l10n.commentsDeleteBodyWithReplies
            : context.l10n.commentsDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: context.appColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.remove(comment.id);
      if (_replyTo?.id == comment.id) setState(() => _replyTo = null);
      _load();
    } catch (e) {
      showApiErrorDialog(e, title: l10n.commonDeleteFailed);
    }
  }

  // ---- Build --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Flat list → one nesting level (D34). A reply whose parent is missing
    // (defensive; cascade delete should prevent it) renders as top-level.
    final knownIds = _comments.map((c) => c.id).toSet();
    final topLevel = _comments
        .where((c) =>
            c.parentCommentId == null || !knownIds.contains(c.parentCommentId))
        .toList();
    final repliesByParent = <String, List<Comment>>{};
    for (final c in _comments) {
      if (c.parentCommentId != null && knownIds.contains(c.parentCommentId)) {
        repliesByParent.putIfAbsent(c.parentCommentId!, () => []).add(c);
      }
    }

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
                            itemCount: topLevel.length,
                            itemBuilder: (context, i) => _commentTile(
                              topLevel[i],
                              replies:
                                  repliesByParent[topLevel[i].id] ?? const [],
                            ),
                          ),
                        ),
        ),
        if (_suggestions.isNotEmpty) _suggestionPanel(),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            color: context.appColors.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_replyTo != null) _replyingToChip(),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.newline,
                        onChanged: (_) => _updateSuggestions(),
                        decoration: InputDecoration(
                            hintText: context.l10n.commentsAddHint),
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
                          backgroundColor: context.appColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _suggestionPanel() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        border: Border(
          top: BorderSide(color: context.appColors.border),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              context.l10n.commentsMentionSuggestions,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: context.appColors.faint,
                letterSpacing: 0.4,
              ),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: _suggestions.length,
              itemBuilder: (context, i) {
                final user = _suggestions[i];
                return ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: UserAvatar(
                    name: user.fullName,
                    avatarUrl: user.avatarUrl,
                    size: 26,
                  ),
                  title: Text(user.fullName,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w600)),
                  onTap: () => _pickMention(user),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _replyingToChip() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: context.appColors.indigoSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.reply,
                      size: 15, color: context.appColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      context.l10n
                          .commentsReplyingTo(_replyTo!.author.fullName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.primary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _replyTo = null),
                    child: Tooltip(
                      message: context.l10n.commentsCancelReply,
                      child: Icon(Icons.close,
                          size: 16, color: context.appColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _commentTile(Comment comment,
      {List<Comment> replies = const [], bool isReply = false}) {
    final isMine = comment.author.id == _auth.user?.id;
    final edited = comment.updatedAt.isAfter(comment.createdAt);
    return Container(
      margin: EdgeInsets.only(bottom: isReply ? 8 : 10),
      padding: EdgeInsets.all(isReply ? 10 : 12),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: isReply
            ? Border.all(color: context.appColors.border)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                name: comment.author.fullName,
                avatarUrl: comment.author.avatarUrl,
                size: isReply ? 22 : 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.author.fullName,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: isReply ? 12.5 : 13),
                    ),
                    Text(
                      '${Labels.dateTime(comment.createdAt)}'
                      '${edited ? ' · ${context.l10n.commentsEdited}' : ''}',
                      style: TextStyle(
                          fontSize: 11, color: context.appColors.faint),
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
          Text(comment.text,
              style: TextStyle(fontSize: isReply ? 13.5 : 14)),
          // Reply is offered on top-level comments only (one level, D34).
          if (!isReply) ...[
            const SizedBox(height: 2),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _replyTo = comment),
                icon: Icon(Icons.reply,
                    size: 15, color: context.appColors.muted),
                label: Text(
                  context.l10n.commentsReply,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.appColors.muted,
                  ),
                ),
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
          if (replies.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 24),
              child: Column(
                children: [
                  for (final reply in replies)
                    _commentTile(reply, isReply: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
