import 'package:flutter/foundation.dart';

import '../../Models/dashboard_summary.dart';
import '../../Models/reel.dart';
import '../../Repository/dashboard_summary_repository.dart';

final class DashboardSummaryProvider extends ChangeNotifier {
  DashboardSummaryProvider({required this.repository})
    : _period = _defaultDashboardPeriod(repository),
      _contentPeriod = _defaultDashboardPeriod(repository);

  final DashboardSummaryRepository repository;
  DashboardSummaryPeriod _period;
  DashboardSummaryPeriod _contentPeriod;
  DashboardPerformanceMetric _selectedPerformanceMetric =
      DashboardPerformanceMetric.views;
  DashboardInteractionFilter _selectedInteractionFilter =
      DashboardInteractionFilter.all;
  ReelAudienceCategory _selectedAudienceCategory = ReelAudienceCategory.country;
  DashboardContentFilter _selectedContentFilter =
      DashboardContentFilter.allContent;
  DashboardContentSortOption _selectedContentSort =
      DashboardContentSortOption.latest;

  DashboardSummaryPeriod get period => _period;
  DashboardSummaryPeriod get contentPeriod => _contentPeriod;
  DashboardContentFilter get selectedContentFilter => _selectedContentFilter;
  DashboardContentSortOption get selectedContentSort => _selectedContentSort;
  DashboardPerformanceMetric get selectedPerformanceMetric =>
      _selectedPerformanceMetric;
  DashboardInteractionFilter get selectedInteractionFilter =>
      _selectedInteractionFilter;
  ReelAudienceCategory get selectedAudienceCategory =>
      _selectedAudienceCategory;
  List<DashboardSummaryPeriod> get supportedPeriods =>
      repository.supportedPeriods;
  DashboardSummary? get summary => repository.summaryFor(_period);

  void selectPeriod(DashboardSummaryPeriod period) {
    if (period == _period || !supportedPeriods.contains(period)) return;
    _period = period;
    notifyListeners();
  }

  void selectPerformanceMetric(DashboardPerformanceMetric metric) {
    if (metric == _selectedPerformanceMetric) return;
    _selectedPerformanceMetric = metric;
    notifyListeners();
  }

  void selectInteractionFilter(DashboardInteractionFilter filter) {
    if (filter == _selectedInteractionFilter) return;
    _selectedInteractionFilter = filter;
    notifyListeners();
  }

  void selectAudienceCategory(ReelAudienceCategory category) {
    if (category == _selectedAudienceCategory) return;
    _selectedAudienceCategory = category;
    notifyListeners();
  }

  void selectContentFilter(DashboardContentFilter filter) {
    if (filter == _selectedContentFilter) return;
    _selectedContentFilter = filter;
    notifyListeners();
  }

  void selectContentPeriod(DashboardSummaryPeriod period) {
    if (period == _contentPeriod || !supportedPeriods.contains(period)) return;
    _contentPeriod = period;
    notifyListeners();
  }

  void selectContentSort(DashboardContentSortOption option) {
    if (option == _selectedContentSort) return;
    _selectedContentSort = option;
    notifyListeners();
  }
}

DashboardSummaryPeriod _defaultDashboardPeriod(
  DashboardSummaryRepository repository,
) => repository.supportedPeriods.contains(DashboardSummaryPeriod.thirtyDays)
    ? DashboardSummaryPeriod.thirtyDays
    : repository.supportedPeriods.firstOrNull ??
          DashboardSummaryPeriod.thirtyDays;
