/// P4-8 (D42): a named, server-side task-filter combination. The [filters]
/// payload is a flat string map shared with the dashboard — it is stored
/// verbatim (unknown keys preserved) and each app applies only the keys it
/// understands.
class SavedFilter {
  final String id;
  final String name;
  final Map<String, String> filters;
  final DateTime? createdAt;

  SavedFilter({
    required this.id,
    required this.name,
    this.filters = const {},
    this.createdAt,
  });

  factory SavedFilter.fromJson(Map<String, dynamic> json) {
    final filters = <String, String>{};
    final raw = json['filters'];
    if (raw is Map) {
      raw.forEach((key, value) {
        if (value != null) filters['$key'] = '$value';
      });
    }
    return SavedFilter(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      filters: filters,
      createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
    );
  }
}
