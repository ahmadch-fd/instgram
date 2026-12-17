import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../Models/reel.dart';
import '../../Models/reel_view_history.dart';
import '../../Res/app_typography.dart';

class ReelAnalyticsEditorScreen extends StatefulWidget {
  const ReelAnalyticsEditorScreen({super.key, required this.reel});

  final Reel reel;

  @override
  State<ReelAnalyticsEditorScreen> createState() =>
      _ReelAnalyticsEditorScreenState();
}

class _ReelAnalyticsEditorScreenState extends State<ReelAnalyticsEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _captionController;
  late final TextEditingController _audioController;
  late final TextEditingController _durationController;
  late final TextEditingController _thumbnailController;

  // Engagement
  late final TextEditingController _likesController;
  late final TextEditingController _commentsController;
  late final TextEditingController _repostsController;
  late final TextEditingController _sharesController;
  late final TextEditingController _savesController;
  late final TextEditingController _followsController;

  // Viewing
  late final TextEditingController _viewsController;
  late final TextEditingController _viewersController;
  late final TextEditingController _avgWatchController;

  // Audience split
  late final TextEditingController _audienceFollowersController;
  late final TextEditingController _audienceNonFollowersController;
  late ReelAudienceDetailsState _audienceDetailsState;
  ReelLikeTimingSeriesType? _likeTimingSeriesType;

  // Dynamic lists
  late final Map<ReelAudienceCategory, List<_LabelPercentRow>> _demographics;
  late final List<_DatedViewsRow> _datedViews;
  late final List<_SecondPercentRow> _retentionPoints;
  late final List<_SecondPercentRow> _likeTimingPoints;
  late final List<_LabelPercentRow> _viewSources;
  late final Map<String, _ImpactRowControllers> _impacts;

  @override
  void initState() {
    super.initState();
    final reel = widget.reel;
    final metrics = reel.metrics;
    final insights = reel.insights;

    _titleController = TextEditingController(text: reel.title ?? '');
    _captionController = TextEditingController(text: reel.caption ?? '');
    _audioController = TextEditingController(text: reel.audioTitle ?? '');
    _durationController = TextEditingController(
      text: reel.durationSeconds == null ? '' : '${reel.durationSeconds}',
    );
    _thumbnailController = TextEditingController(text: reel.thumbnailUrl);

    _likesController = TextEditingController(
      text: metrics.likes == null ? '' : '${metrics.likes}',
    );
    _commentsController = TextEditingController(
      text: metrics.comments == null ? '' : '${metrics.comments}',
    );
    _repostsController = TextEditingController(
      text: metrics.reposts == null ? '' : '${metrics.reposts}',
    );
    _sharesController = TextEditingController(
      text: metrics.shares == null ? '' : '${metrics.shares}',
    );
    _savesController = TextEditingController(
      text: metrics.saves == null ? '' : '${metrics.saves}',
    );
    _followsController = TextEditingController(
      text: insights.follows == null ? '' : '${insights.follows}',
    );

    _viewsController = TextEditingController(text: '${reel.viewCount}');
    _viewersController = TextEditingController(
      text: insights.viewers == null ? '' : '${insights.viewers}',
    );
    _avgWatchController = TextEditingController(
      text: insights.averageWatchTimeSeconds == null
          ? ''
          : '${insights.averageWatchTimeSeconds}',
    );

    final breakdown = insights.audienceBreakdown;
    _audienceFollowersController = TextEditingController(
      text: breakdown == null ? '' : '${breakdown.followers}',
    );
    _audienceNonFollowersController = TextEditingController(
      text: breakdown == null ? '' : '${breakdown.nonFollowers}',
    );
    _audienceDetailsState =
        insights.audienceDetailsState ?? ReelAudienceDetailsState.unavailable;

    _demographics = {
      for (final category in ReelAudienceCategory.values)
        category: [
          for (final d
              in insights.audienceDemographics[category] ??
                  const <ReelAudienceDemographic>[])
            _LabelPercentRow(label: d.label, percentage: d.percentage),
        ],
    };

    _datedViews = _buildDatedViewRows(insights.viewHistory);
    _retentionPoints = [
      for (final p in insights.retentionSeries ?? const <ReelRetentionPoint>[])
        _SecondPercentRow(second: p.second, percentage: p.percentage),
    ];
    _likeTimingSeriesType = insights.likeTimingSeries?.seriesType;
    _likeTimingPoints = [
      for (final p
          in insights.likeTimingSeries?.points ?? const <ReelLikeTimingPoint>[])
        _SecondPercentRow(second: p.elapsedSeconds, percentage: p.percentage),
    ];
    _viewSources = [
      for (final s in insights.viewSources ?? const <ReelViewSource>[])
        _LabelPercentRow(label: s.label, percentage: s.percentage),
    ];

    _impacts = {
      'Skip rate': _ImpactRowControllers(insights.skipRate),
      'Share rate': _ImpactRowControllers(insights.shareRate),
      'Like rate': _ImpactRowControllers(insights.likeRate),
      'Save rate': _ImpactRowControllers(insights.saveRate),
      'Repost rate': _ImpactRowControllers(insights.repostRate),
      'Comment rate': _ImpactRowControllers(insights.commentRate),
    };
  }

  List<_DatedViewsRow> _buildDatedViewRows(ReelViewHistory? history) {
    if (history == null) return [];
    final allMap = {for (final p in history.all) p.date: p.views};
    final followerMap = {for (final p in history.followers) p.date: p.views};
    final nonFollowerMap = {
      for (final p in history.nonFollowers) p.date: p.views,
    };
    final dates = {
      ...allMap.keys,
      ...followerMap.keys,
      ...nonFollowerMap.keys,
    }.toList()..sort();
    return [
      for (final date in dates)
        _DatedViewsRow(
          date: _formatDate(date),
          allViews: allMap[date],
          followerViews: followerMap[date],
          nonFollowerViews: nonFollowerMap[date],
        ),
    ];
  }

  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _captionController,
      _audioController,
      _durationController,
      _thumbnailController,
      _likesController,
      _commentsController,
      _repostsController,
      _sharesController,
      _savesController,
      _followsController,
      _viewsController,
      _viewersController,
      _avgWatchController,
      _audienceFollowersController,
      _audienceNonFollowersController,
    ]) {
      c.dispose();
    }
    for (final list in _demographics.values) {
      for (final row in list) {
        row.dispose();
      }
    }
    for (final row in _datedViews) {
      row.dispose();
    }
    for (final row in _retentionPoints) {
      row.dispose();
    }
    for (final row in _likeTimingPoints) {
      row.dispose();
    }
    for (final row in _viewSources) {
      row.dispose();
    }
    for (final row in _impacts.values) {
      row.dispose();
    }
    super.dispose();
  }

  int? _parseOptionalInt(TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return null;
    return int.parse(text);
  }

  String? _validateInt(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return required ? 'Required' : null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) return 'Enter >= 0';
    return null;
  }

  String? _validatePercent(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return required ? 'Required' : null;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < 0 || parsed > 100) return '0–100';
    return null;
  }

  String? _validateSecond(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Required';
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < 0) return 'Enter >= 0';
    return null;
  }

  String? _validateDate(String? value) {
    final trimmed = value?.trim() ?? '';
    final match = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed);
    if (!match || DateTime.tryParse(trimmed) == null) {
      return 'Use YYYY-MM-DD';
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final viewCount = int.parse(_viewsController.text.trim());
    final viewers = _parseOptionalInt(_viewersController);
    final follows = _parseOptionalInt(_followsController);
    final likes = _parseOptionalInt(_likesController);
    final comments = _parseOptionalInt(_commentsController);
    final reposts = _parseOptionalInt(_repostsController);
    final shares = _parseOptionalInt(_sharesController);
    final saves = _parseOptionalInt(_savesController);

    final fSplit = _parseOptionalInt(_audienceFollowersController);
    final nfSplit = _parseOptionalInt(_audienceNonFollowersController);
    final audienceBreakdown = (fSplit != null && nfSplit != null)
        ? ReelAudienceBreakdown(
            followers: fSplit,
            nonFollowers: nfSplit,
            total: fSplit + nfSplit,
          )
        : null;

    final demographics = <ReelAudienceCategory, List<ReelAudienceDemographic>>{
      for (final entry in _demographics.entries)
        if (entry.value.isNotEmpty)
          entry.key: [
            for (final row in entry.value)
              ReelAudienceDemographic(
                label: row.labelController.text.trim(),
                percentage: double.parse(row.percentController.text.trim()),
              ),
          ],
    };

    final allPoints = <ReelViewPoint>[];
    final followerPoints = <ReelViewPoint>[];
    final nonFollowerPoints = <ReelViewPoint>[];
    for (final row in _datedViews) {
      final date = DateTime.parse(row.dateController.text.trim()).toUtc();
      final all = _parseOptionalInt(row.allController);
      final fol = _parseOptionalInt(row.followerController);
      final nonFol = _parseOptionalInt(row.nonFollowerController);
      if (all != null) allPoints.add(ReelViewPoint(date, all));
      if (fol != null) followerPoints.add(ReelViewPoint(date, fol));
      if (nonFol != null) nonFollowerPoints.add(ReelViewPoint(date, nonFol));
    }
    final viewHistory =
        (allPoints.isEmpty &&
            followerPoints.isEmpty &&
            nonFollowerPoints.isEmpty)
        ? null
        : ReelViewHistory(
            all: allPoints.isEmpty
                ? null
                : ReelViewSeries(allPoints, isComplete: true),
            followers: followerPoints.isEmpty
                ? null
                : ReelViewSeries(followerPoints, isComplete: true),
            nonFollowers: nonFollowerPoints.isEmpty
                ? null
                : ReelViewSeries(nonFollowerPoints, isComplete: true),
          );

    final retentionSeries = _retentionPoints.isEmpty
        ? null
        : [
            for (final row in _retentionPoints)
              ReelRetentionPoint(
                second: double.parse(row.secondController.text.trim()),
                percentage: double.parse(row.percentController.text.trim()),
              ),
          ];

    final likeTimingSeries = _likeTimingPoints.isEmpty
        ? null
        : ReelLikeTimingSeries(
            seriesType: _likeTimingSeriesType,
            points: [
              for (final row in _likeTimingPoints)
                ReelLikeTimingPoint(
                  elapsedSeconds: double.parse(
                    row.secondController.text.trim(),
                  ),
                  percentage: double.parse(row.percentController.text.trim()),
                ),
            ],
          );

    final viewSources = _viewSources.isEmpty
        ? null
        : [
            for (final row in _viewSources)
              ReelViewSource(
                label: row.labelController.text.trim(),
                percentage: double.parse(row.percentController.text.trim()),
              ),
          ];

    final updatedPeriodMetrics = Map<int, ReelPeriodMetrics>.of(
      widget.reel.periodMetrics,
    );
    for (final periodDays in [30, 90]) {
      updatedPeriodMetrics[periodDays] = ReelPeriodMetrics(
        views: viewCount,
        viewers: viewers,
        follows: follows,
        likes: likes,
        comments: comments,
        shares: shares,
      );
    }

    final updated = widget.reel.copyWith(
      title: _titleController.text.trim().isEmpty
          ? null
          : _titleController.text.trim(),
      caption: _captionController.text.trim().isEmpty
          ? null
          : _captionController.text.trim(),
      audioTitle: _audioController.text.trim().isEmpty
          ? null
          : _audioController.text.trim(),
      durationSeconds: _parseOptionalInt(_durationController),
      thumbnailUrl: _thumbnailController.text.trim().isEmpty
          ? widget.reel.thumbnailUrl
          : _thumbnailController.text.trim(),
      viewCount: viewCount,
      publishedAt: widget.reel.publishedAt ?? DateTime.utc(2026, 12, 5),
      metrics: ReelMetrics(
        likes: likes,
        comments: comments,
        reposts: reposts,
        shares: shares,
        saves: saves,
      ),
      insights: widget.reel.insights.copyWith(
        viewers: viewers,
        averageWatchTimeSeconds: _parseOptionalInt(_avgWatchController),
        follows: follows,
        viewHistory: viewHistory,
        retentionSeries: retentionSeries,
        likeTimingSeries: likeTimingSeries,
        viewSources: viewSources,
        audienceBreakdown: audienceBreakdown,
        audienceDetailsState: _audienceDetailsState,
        audienceDemographics: demographics,
        skipRate: _impacts['Skip rate']!.toImpact(),
        shareRate: _impacts['Share rate']!.toImpact(),
        likeRate: _impacts['Like rate']!.toImpact(),
        saveRate: _impacts['Save rate']!.toImpact(),
        repostRate: _impacts['Repost rate']!.toImpact(),
        commentRate: _impacts['Comment rate']!.toImpact(),
      ),
      periodMetrics: updatedPeriodMetrics,
    );

    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF181818),
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            'Reel analytics',
            style: AppTypography.dashboardTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: TextButton(
                key: const ValueKey('save-reel-analytics-button'),
                onPressed: _save,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text('Save', style: AppTypography.profileAction),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 8, 16.w, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Reel ID: ${widget.reel.id}',
                    style: AppTypography.profileDashboardSubtitle,
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Details',
                    children: [
                      _textField(_titleController, 'Title'),
                      _textField(_captionController, 'Caption'),
                      _textField(_audioController, 'Audio title'),
                      _textField(
                        _durationController,
                        'Duration (seconds)',
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(_thumbnailController, 'Thumbnail URL'),
                    ],
                  ),
                  _SectionCard(
                    title: 'Engagement',
                    children: [
                      _textField(
                        _likesController,
                        'Likes',
                        fieldKey: const ValueKey('reel-field-likes'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(
                        _commentsController,
                        'Comments',
                        fieldKey: const ValueKey('reel-field-comments'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(
                        _repostsController,
                        'Reposts',
                        fieldKey: const ValueKey('reel-field-reposts'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(
                        _sharesController,
                        'Shares',
                        fieldKey: const ValueKey('reel-field-shares'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(
                        _savesController,
                        'Saves',
                        fieldKey: const ValueKey('reel-field-saves'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(
                        _followsController,
                        'Follows',
                        fieldKey: const ValueKey('reel-field-follows'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                    ],
                  ),
                  _SectionCard(
                    title: 'Viewing',
                    children: [
                      _textField(
                        _viewsController,
                        'Views',
                        fieldKey: const ValueKey('reel-field-views'),
                        numeric: true,
                        validator: (v) => _validateInt(v, required: true),
                      ),
                      _textField(
                        _viewersController,
                        'Unique viewers',
                        fieldKey: const ValueKey('reel-field-viewers'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(
                        _avgWatchController,
                        'Average watch time (seconds)',
                        fieldKey: const ValueKey('reel-field-avg-watch'),
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                    ],
                  ),
                  _SectionCard(
                    title: 'Audience',
                    children: [
                      _textField(
                        _audienceFollowersController,
                        'Followers (views count)',
                        fieldKey: const ValueKey(
                          'reel-field-audience-followers',
                        ),
                        helperText: 'Enter view count, not percentage',
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      _textField(
                        _audienceNonFollowersController,
                        'Non-followers (views count)',
                        fieldKey: const ValueKey(
                          'reel-field-audience-nonfollowers',
                        ),
                        helperText: 'Enter view count, not percentage',
                        numeric: true,
                        validator: (v) => _validateInt(v),
                      ),
                      DropdownButtonFormField<ReelAudienceDetailsState>(
                        initialValue: _audienceDetailsState,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Audience details status',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: ReelAudienceDetailsState.available,
                            child: Text(
                              'Available',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: ReelAudienceDetailsState
                                .withheldForLowInteractions,
                            child: Text(
                              'Withheld (<100 interactions)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: ReelAudienceDetailsState.unavailable,
                            child: Text(
                              'Unavailable',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _audienceDetailsState = value);
                          }
                        },
                      ),
                      for (final category in ReelAudienceCategory.values) ...[
                        const SizedBox(height: 12),
                        _ListHeader(
                          title: category.label,
                          onAdd: () => setState(
                            () => _demographics[category]!.add(
                              _LabelPercentRow(),
                            ),
                          ),
                        ),
                        for (
                          var i = 0;
                          i < _demographics[category]!.length;
                          i++
                        )
                          _buildLabelPercentRow(
                            _demographics[category]![i],
                            labelHint: category.label,
                            onRemove: () => setState(() {
                              _demographics[category]!.removeAt(i).dispose();
                            }),
                          ),
                      ],
                    ],
                  ),
                  _SectionCard(
                    title: 'Charts and breakdowns',
                    children: [
                      _ListHeader(
                        title: 'Dated views',
                        addKey: const ValueKey('add-dated-view-button'),
                        onAdd: () => setState(
                          () => _datedViews.add(
                            _DatedViewsRow(date: '2026-12-01'),
                          ),
                        ),
                      ),
                      _buildDatedViewsSummaryBanner(),
                      for (var i = 0; i < _datedViews.length; i++)
                        _buildDatedViewsRow(
                          i,
                          _datedViews[i],
                          onRemove: () =>
                              setState(() => _datedViews.removeAt(i).dispose()),
                        ),
                      const SizedBox(height: 12),
                      _ListHeader(
                        title: 'Retention points',
                        addKey: const ValueKey('add-retention-point-button'),
                        onAdd: () => setState(
                          () => _retentionPoints.add(_SecondPercentRow()),
                        ),
                      ),
                      for (var i = 0; i < _retentionPoints.length; i++)
                        _buildSecondPercentRow(
                          _retentionPoints[i],
                          onRemove: () => setState(
                            () => _retentionPoints.removeAt(i).dispose(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      _ListHeader(
                        title: 'Like timing points',
                        addKey: const ValueKey('add-like-timing-point-button'),
                        onAdd: () => setState(
                          () => _likeTimingPoints.add(_SecondPercentRow()),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child:
                            DropdownButtonFormField<ReelLikeTimingSeriesType?>(
                              key: const ValueKey('like-timing-type-dropdown'),
                              initialValue: _likeTimingSeriesType,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Like timing type',
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem<ReelLikeTimingSeriesType?>(
                                  value: null,
                                  child: Text(
                                    'Unspecified',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                DropdownMenuItem<ReelLikeTimingSeriesType?>(
                                  value: ReelLikeTimingSeriesType.share,
                                  child: Text(
                                    'Share of likes',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                DropdownMenuItem<ReelLikeTimingSeriesType?>(
                                  value: ReelLikeTimingSeriesType.cumulative,
                                  child: Text(
                                    'Cumulative % of likes',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _likeTimingSeriesType = value),
                            ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: DropdownButtonFormField<ReelLikeTimingSeriesType?>(
                          key: const ValueKey('like-timing-type-dropdown'),
                          initialValue: _likeTimingSeriesType,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Like timing type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem<ReelLikeTimingSeriesType?>(
                              value: null,
                              child: Text(
                                'Unspecified',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            DropdownMenuItem<ReelLikeTimingSeriesType?>(
                              value: ReelLikeTimingSeriesType.share,
                              child: Text(
                                'Share of likes',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            DropdownMenuItem<ReelLikeTimingSeriesType?>(
                              value: ReelLikeTimingSeriesType.cumulative,
                              child: Text(
                                'Cumulative % of likes',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _likeTimingSeriesType = value),
                        ),
                      ),
                      for (var i = 0; i < _likeTimingPoints.length; i++)
                        _buildSecondPercentRow(
                          _likeTimingPoints[i],
                          onRemove: () => setState(
                            () => _likeTimingPoints.removeAt(i).dispose(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      _ListHeader(
                        title: 'Sources of views',
                        addKey: const ValueKey('add-view-source-button'),
                        onAdd: () => setState(
                          () => _viewSources.add(_LabelPercentRow()),
                        ),
                      ),
                      for (var i = 0; i < _viewSources.length; i++)
                        _buildLabelPercentRow(
                          _viewSources[i],
                          labelHint: 'Source',
                          onRemove: () => setState(
                            () => _viewSources.removeAt(i).dispose(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        'Rate comparisons',
                        style: AppTypography.profileDashboardTitle,
                      ),
                      const SizedBox(height: 8),
                      for (final entry in _impacts.entries) ...[
                        _buildImpactRow(entry.key, entry.value),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    Key? fieldKey,
    String? helperText,
    bool numeric = false,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: false)
          : TextInputType.text,
      onChanged: controller == _viewsController ? (_) => setState(() {}) : null,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    ),
  );

  Widget _buildLabelPercentRow(
    _LabelPercentRow row, {
    required String labelHint,
    required VoidCallback onRemove,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.w,
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: row.labelController,
            decoration: InputDecoration(
              labelText: labelHint,
              border: const OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
        ),
        Expanded(
          child: TextFormField(
            controller: row.percentController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: '%',
              border: OutlineInputBorder(),
            ),
            validator: (v) => _validatePercent(v, required: true),
          ),
        ),
        SizedBox.square(
          dimension: 48,
          child: IconButton(
            tooltip: 'Remove',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
    ),
  );

  Widget _buildSecondPercentRow(
    _SecondPercentRow row, {
    required VoidCallback onRemove,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.w,
      children: [
        Expanded(
          child: TextFormField(
            controller: row.secondController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Second',
              border: OutlineInputBorder(),
            ),
            validator: _validateSecond,
          ),
        ),
        Expanded(
          child: TextFormField(
            controller: row.percentController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: '%',
              border: OutlineInputBorder(),
            ),
            validator: (v) => _validatePercent(v, required: true),
          ),
        ),
        SizedBox.square(
          dimension: 48,
          child: IconButton(
            tooltip: 'Remove',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
    ),
  );

  Widget _buildDatedViewsSummaryBanner() {
    final allDates = <DateTime>{};
    final followerDates = <DateTime>{};
    final nonFollowerDates = <DateTime>{};
    var beforePublishCount = 0;
    var aboveSummaryCount = 0;

    final publishedAt = widget.reel.publishedAt;
    final publishedDay = publishedAt == null
        ? null
        : DateTime.utc(publishedAt.year, publishedAt.month, publishedAt.day);
    final summaryViews = _parseOptionalInt(_viewsController);

    for (final row in _datedViews) {
      final rawDate = row.dateController.text.trim();
      final parsedDate = DateTime.tryParse(rawDate);
      if (parsedDate == null ||
          !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(rawDate)) {
        continue;
      }
      final day = DateTime.utc(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
      );
      final all = _parseOptionalInt(row.allController);
      final fol = _parseOptionalInt(row.followerController);
      final nonFol = _parseOptionalInt(row.nonFollowerController);
      final hasAnyValidCount =
          (all != null && all >= 0) ||
          (fol != null && fol >= 0) ||
          (nonFol != null && nonFol >= 0);

      if (all != null && all >= 0) {
        allDates.add(day);
        if (summaryViews != null && all > summaryViews) {
          aboveSummaryCount++;
        }
      }
      if (fol != null && fol >= 0) followerDates.add(day);
      if (nonFol != null && nonFol >= 0) nonFollowerDates.add(day);
      if (hasAnyValidCount &&
          publishedDay != null &&
          day.isBefore(publishedDay)) {
        beforePublishCount++;
      }
    }

    final warnings = <String>[
      if (beforePublishCount > 0)
        '$beforePublishCount observation(s) are dated before the publish date.',
      if (aboveSummaryCount > 0)
        '$aboveSummaryCount cumulative All observation(s) exceed Summary views ($summaryViews).',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dated observations — All: ${allDates.length}, '
            'Followers: ${followerDates.length}, '
            'Non-followers: ${nonFollowerDates.length}. '
            'A trend needs at least two distinct dates.',
            key: const ValueKey('dated-views-observation-summary'),
            style: AppTypography.reelSummaryLabel,
          ),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              key: const ValueKey('dated-views-integrity-warning'),
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFB74D)),
              ),
              child: Text(
                warnings.join(' '),
                style: AppTypography.reelSummaryLabel.copyWith(
                  color: const Color(0xFF7A4100),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDatedViewsRow(
    int index,
    _DatedViewsRow row, {
    required VoidCallback onRemove,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFE3E3E3)),
      ),
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final allField = TextFormField(
              key: ValueKey('dated-view-all-$index'),
              controller: row.allController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'All (views)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validateInt(v),
            );
            final followerField = TextFormField(
              key: ValueKey('dated-view-followers-$index'),
              controller: row.followerController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Followers (views)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validateInt(v),
            );
            final nonFollowerField = TextFormField(
              key: ValueKey('dated-view-non-followers-$index'),
              controller: row.nonFollowerController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Non-fol. (views)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validateInt(v),
            );
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: ValueKey('dated-view-date-$index'),
                        controller: row.dateController,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Date (YYYY-MM-DD)',
                          border: OutlineInputBorder(),
                        ),
                        validator: _validateDate,
                      ),
                    ),
                    SizedBox.square(
                      dimension: 48,
                      child: IconButton(
                        tooltip: 'Remove',
                        onPressed: onRemove,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (constraints.maxWidth < 280)
                  Column(
                    spacing: 8,
                    children: [allField, followerField, nonFollowerField],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8.w,
                    children: [
                      Expanded(child: allField),
                      Expanded(child: followerField),
                      Expanded(child: nonFollowerField),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _buildImpactRow(String label, _ImpactRowControllers row) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final rateField = TextFormField(
            controller: row.rateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: '$label %',
              border: const OutlineInputBorder(),
            ),
            validator: (v) => _validatePercent(v),
          );
          final comparisonField =
              DropdownButtonFormField<ReelImpactComparison?>(
                initialValue: row.comparison,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Comparison',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: null,
                    child: Text('None', overflow: TextOverflow.ellipsis),
                  ),
                  DropdownMenuItem(
                    value: ReelImpactComparison.higher,
                    child: Text('Higher', overflow: TextOverflow.ellipsis),
                  ),
                  DropdownMenuItem(
                    value: ReelImpactComparison.lower,
                    child: Text('Lower', overflow: TextOverflow.ellipsis),
                  ),
                ],
                onChanged: (value) => setState(() => row.comparison = value),
              );
          if (constraints.maxWidth < 260) {
            return Column(spacing: 8, children: [rateField, comparisonField]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.w,
            children: [
              Expanded(child: rateField),
              Expanded(child: comparisonField),
            ],
          );
        },
      );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8FC),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppTypography.dashboardSummaryHeading),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.title, required this.onAdd, this.addKey});

  final String title;
  final VoidCallback onAdd;
  final Key? addKey;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: AppTypography.profileDashboardTitle)),
      TextButton(
        key: addKey,
        onPressed: onAdd,
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        child: const Text('+ Add'),
      ),
    ],
  );
}

class _LabelPercentRow {
  _LabelPercentRow({String label = '', double? percentage})
    : labelController = TextEditingController(text: label),
      percentController = TextEditingController(
        text: percentage == null ? '' : '$percentage',
      );

  final TextEditingController labelController;
  final TextEditingController percentController;

  void dispose() {
    labelController.dispose();
    percentController.dispose();
  }
}

class _SecondPercentRow {
  _SecondPercentRow({double? second, double? percentage})
    : secondController = TextEditingController(
        text: second == null ? '' : '$second',
      ),
      percentController = TextEditingController(
        text: percentage == null ? '' : '$percentage',
      );

  final TextEditingController secondController;
  final TextEditingController percentController;

  void dispose() {
    secondController.dispose();
    percentController.dispose();
  }
}

class _DatedViewsRow {
  _DatedViewsRow({
    required String date,
    int? allViews,
    int? followerViews,
    int? nonFollowerViews,
  }) : dateController = TextEditingController(text: date),
       allController = TextEditingController(
         text: allViews == null ? '' : '$allViews',
       ),
       followerController = TextEditingController(
         text: followerViews == null ? '' : '$followerViews',
       ),
       nonFollowerController = TextEditingController(
         text: nonFollowerViews == null ? '' : '$nonFollowerViews',
       );

  final TextEditingController dateController;
  final TextEditingController allController;
  final TextEditingController followerController;
  final TextEditingController nonFollowerController;

  void dispose() {
    dateController.dispose();
    allController.dispose();
    followerController.dispose();
    nonFollowerController.dispose();
  }
}

class _ImpactRowControllers {
  _ImpactRowControllers(ReelViewImpact? impact)
    : rateController = TextEditingController(
        text: impact?.rate == null ? '' : '${impact!.rate}',
      ),
      comparison = impact?.comparison;

  final TextEditingController rateController;
  ReelImpactComparison? comparison;

  ReelViewImpact? toImpact() {
    final text = rateController.text.trim();
    final rate = text.isEmpty ? null : double.parse(text);
    if (rate == null && comparison == null) return null;
    return ReelViewImpact(rate: rate, comparison: comparison);
  }

  void dispose() {
    rateController.dispose();
  }
}
