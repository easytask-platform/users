/// Contract pagination shape: `{items, page, size, totalItems, totalPages}`.
class PageResponse<T> {
  final List<T> items;
  final int page;
  final int size;
  final int totalItems;
  final int totalPages;

  const PageResponse({
    required this.items,
    required this.page,
    required this.size,
    required this.totalItems,
    required this.totalPages,
  });

  factory PageResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    return PageResponse(
      items: ((json['items'] as List?) ?? const [])
          .map((e) => itemFromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 0,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }

  bool get hasMore => page + 1 < totalPages;
}
