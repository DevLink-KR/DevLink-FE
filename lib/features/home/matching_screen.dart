import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../core/network/api_client.dart';
import 'data/project_api_service.dart';
import 'data/project_recommendation.dart';
import 'ui/widgets/project_card.dart';

class MatchingScreen extends StatefulWidget {
  const MatchingScreen({super.key, this.loadRecommendations});

  final Future<List<ProjectRecommendation>> Function()? loadRecommendations;

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  final _api = ProjectApiService();
  late Future<List<ProjectRecommendation>> _recommendations;

  @override
  void initState() {
    super.initState();
    _recommendations = _load();
  }

  Future<List<ProjectRecommendation>> _load() =>
      (widget.loadRecommendations ?? _api.fetchRecommendations)();

  Future<void> _refresh() async {
    final request = _load();
    setState(() => _recommendations = request);
    await request;
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<ProjectRecommendation>>(
        future: _recommendations,
        builder: (context, snapshot) {
          final recommendations =
              snapshot.data ?? const <ProjectRecommendation>[];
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
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.only(top: 64),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (snapshot.hasError)
                  _Message(
                    message: snapshot.error is ApiException
                        ? (snapshot.error! as ApiException).message
                        : '추천 프로젝트를 불러오지 못했어요.',
                    onRetry: () => setState(() => _recommendations = _load()),
                  )
                else if (recommendations.isEmpty)
                  const _Message(message: '아직 추천할 프로젝트가 없어요.')
                else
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
        },
      );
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

class _Message extends StatelessWidget {
  const _Message({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 56),
    child: Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('다시 시도')),
        ],
      ],
    ),
  );
}
