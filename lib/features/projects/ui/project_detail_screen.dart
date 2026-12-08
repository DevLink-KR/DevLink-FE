import 'package:flutter/material.dart';

import '../../home/data/project_model.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final post = ModalRoute.of(context)?.settings.arguments;
    if (post is! ProjectPost) {
      return Scaffold(
        appBar: AppBar(title: const Text('프로젝트 상세')),
        body: const Center(child: Text('프로젝트를 다시 선택해 주세요.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(post.type.label)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(post.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text('${post.authorName} · ${post.schoolName} · ${post.dDayText}'),
          const SizedBox(height: 24),
          Text(
            post.description,
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 24),
          Text(post.location.isEmpty ? '활동 장소 미지정' : '활동 장소  ${post.location}'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: post.techStack
                .map((tech) => Chip(label: Text(tech)))
                .toList(),
          ),
          const SizedBox(height: 16),
          ...post.roles.map(
            (role) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(role.roleName),
              trailing: Text(role.countLabel),
            ),
          ),
        ],
      ),
    );
  }
}
