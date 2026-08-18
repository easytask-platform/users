import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_client.dart';

/// Profile picture with initials fallback (P4-1/D30).
///
/// Avatar bytes need the bearer token, so they load through [ApiClient]
/// (refresh-aware) instead of Image.network. Bytes are cached per URL for
/// the session — the URL's cache-busting `v=` param changes on re-upload,
/// so stale entries are simply never requested again.
class UserAvatar extends StatefulWidget {
  final String name;
  final String? avatarUrl;
  final double size;
  final Color? borderColor;

  const UserAvatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.size = 28,
    this.borderColor,
  });

  static final Map<String, Uint8List> _cache = {};
  static final Map<String, Future<Uint8List?>> _inflight = {};

  @visibleForTesting
  static void clearCache() {
    _cache.clear();
    _inflight.clear();
  }

  static Future<Uint8List?> _load(String avatarUrl) {
    final cached = _cache[avatarUrl];
    if (cached != null) return Future.value(cached);
    return _inflight.putIfAbsent(avatarUrl, () async {
      try {
        // avatarUrl is API-relative ("/api/v1/…"); the client base already ends in /api/v1.
        final path = avatarUrl.replaceFirst(RegExp(r'^/api/v1'), '');
        final bytes = Uint8List.fromList(
            await Get.find<ApiClient>().downloadBytes(path));
        _cache[avatarUrl] = bytes;
        return bytes;
      } catch (_) {
        return null; // fall back to initials; retried on next widget mount
      } finally {
        _inflight.remove(avatarUrl);
      }
    });
  }

  static const _palette = [
    Color(0xFF4C5BD4),
    Color(0xFF12B886),
    Color(0xFFF6A733),
    Color(0xFFF97362),
    Color(0xFF7A84E8),
    Color(0xFF3AA6B9),
  ];

  @override
  State<UserAvatar> createState() => _UserAvatarState();
}

class _UserAvatarState extends State<UserAvatar> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(UserAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.avatarUrl != widget.avatarUrl) {
      _bytes = null;
      _fetch();
    }
  }

  void _fetch() {
    final url = widget.avatarUrl;
    if (url == null || url.isEmpty) return;
    UserAvatar._load(url).then((bytes) {
      if (mounted && bytes != null) setState(() => _bytes = bytes);
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.name.trim();
    final initials = name.isEmpty
        ? '?'
        : name
            .split(RegExp(r'\s+'))
            .map((w) => w[0])
            .take(2)
            .join()
            .toUpperCase();
    final color =
        UserAvatar._palette[name.hashCode.abs() % UserAvatar._palette.length];
    final bytes = _bytes;

    return Container(
      width: widget.size,
      height: widget.size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bytes == null ? color : null,
        shape: BoxShape.circle,
        border: widget.borderColor != null
            ? Border.all(color: widget.borderColor!, width: 1.5)
            : null,
      ),
      child: bytes != null
          ? Image.memory(bytes,
              width: widget.size, height: widget.size, fit: BoxFit.cover)
          : Text(
              widget.size >= 40 ? initials : initials.substring(0, 1),
              style: TextStyle(
                fontSize: widget.size * (widget.size >= 40 ? 0.32 : 0.44),
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
