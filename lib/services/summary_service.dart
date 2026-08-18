import 'package:users/core/api/api_client.dart';
import 'package:users/models/weekly_summary.dart';

/// P4-9 (D38): personal weekly summary, computed on the fly by the backend.
class SummaryService {
  final ApiClient _api;

  SummaryService(this._api);

  /// [weekStart] is a Monday as yyyy-MM-dd; omitted = current ISO week.
  Future<WeeklySummary> weekly({String? weekStart}) async {
    final json = await _api.get('/me/weekly-summary', query: {
      'weekStart': ?weekStart,
    });
    return WeeklySummary.fromJson(json as Map<String, dynamic>);
  }
}
