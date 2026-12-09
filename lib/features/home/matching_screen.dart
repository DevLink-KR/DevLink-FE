import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/load_state.dart';
import '../profile/data/profile_draft.dart';
import 'data/project_api_service.dart';
import 'data/project_recommendation.dart';
import 'ui/widgets/project_card.dart';

class MatchingScreen extends StatefulWidget {
  const MatchingScreen({
    super.key,
    this.loadRecommendations,
    this.loadProfile,
    this.onExplore,
  });

  final Future<List<ProjectRecommendation>> Function()? loadRecommendations;
  final Future<UserProfile> Function()? loadProfile;
  final VoidCallback? onExplore;

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  final _api = ProjectApiService();
  List<ProjectRecommendation>? _recommendations;
  UserProfile? _profile;
  String? _profileError;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _profileError = null;
    });
    try {
      final items =
          await (widget.loadRecommendations ?? _api.fetchRecommendations)();
      if (!mounted) return;
      UserProfile? profile;
      String? profileError;
      final loadProfile = widget.loadProfile;
      if (items.isEmpty && loadProfile != null) {
        try {
          profile = await loadProfile();
        } catch (_) {
          profileError = '추천에 사용할 프로필을 확인하지 못했어요.';
        }
      }
      if (!mounted) return;
      setState(() {
        _recommendations = items;
        _profile = profile;
        _profileError = profileError;
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : '추천 프로젝트를 불러오지 못했어요.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editProfile() async {
    final saved = await Navigator.of(context).pushNamed('/profile/edit');
    if (mounted && saved == true) await _refresh();
  }

  Widget _empty() {
    final profile = _profile?.profile;
    if (_profileError != null) {
      return LoadNotice(_profileError!, onAction: _refresh, isError: true);
    }
    if (profile != null &&
        (profile.desiredRole == null || profile.skills.isEmpty)) {
      return LoadNotice(
        '희망 역할과 보유 기술을 입력하면 맞는 모집 글을 찾을 수 있어요.',
        onAction: _editProfile,
        label: '희망 역할과 기술 설정',
      );
    }
    return LoadNotice(
      '아직 추천할 프로젝트가 없어요.',
      onAction: widget.onExplore,
      label: '모집 글 둘러보기',
    );
  }

  @override
  Widget build(BuildContext context) {
    final recommendations = _recommendations ?? const <ProjectRecommendation>[];
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
        children: [
          const Text(
            '나와 잘 맞는 프로젝트',
            style: TextStyle(
              fontSize: 22,
              height: 1.4,
              fontWeight: FontWeight.w700,
              color: devLinkInk,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '관심 기술과 희망 역할을 기준으로 추천해요.',
            style: TextStyle(fontSize: 14, color: Color(0xFF646367)),
          ),
          const SizedBox(height: 18),
          if (_loading && recommendations.isEmpty) const LoadSkeleton(),
          if (_error != null)
            LoadNotice(_error!, onAction: _refresh, isError: true),
          if (!_loading && _error == null && recommendations.isEmpty) _empty(),
          if (recommendations.isNotEmpty)
            for (final recommendation in recommendations) ...[
              _RecommendationHeader(recommendation: recommendation),
              ProjectCard(
                post: recommendation.project,
                onTap: () => Navigator.of(context).pushNamed(
                  '/projects/detail',
                  arguments: recommendation.project,
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _RecommendationHeader extends StatelessWidget {
  const _RecommendationHeader({required this.recommendation});

  final ProjectRecommendation recommendation;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: recommendation.reasons
                .map(
                  (reason) => Chip(
                    label: Text(reason),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${recommendation.score}점',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: devLinkInk,
          ),
        ),
      ],
    ),
  );
}
