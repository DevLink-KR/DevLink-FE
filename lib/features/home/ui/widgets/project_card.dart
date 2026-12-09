import 'package:flutter/material.dart';

import '../../data/project_model.dart';
import '../../../projects/ui/save_project_button.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.post, required this.onTap});
  final ProjectPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE7E6E9)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      post.type.label,
                      style: const TextStyle(
                        fontFamily: 'NotoSansKR',
                        fontSize: 12,
                        height: 1.5,
                        color: Color(0xFF646367),
                      ),
                    ),
                  ),
                  SaveProjectButton(id: post.id),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: post.isOpen
                          ? Theme.of(context).colorScheme.secondary
                                .withAlpha(40)
                          : const Color(0xFFF6F5F7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      post.isOpen ? '모집 중' : '모집 마감',
                      style: const TextStyle(
                        fontFamily: 'NotoSansKR',
                        fontSize: 12,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2F2F2F),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                post.title,
                maxLines: MediaQuery.textScalerOf(context).scale(14) > 20
                    ? null
                    : 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'NotoSansKR',
                  fontSize: 17,
                  height: 23 / 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2F2F2F),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                post.description,
                maxLines: MediaQuery.textScalerOf(context).scale(14) > 20
                    ? null
                    : 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'NotoSansKR',
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFF646367),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: post.roles
                          .map(
                            (role) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6F5F7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                role.roleName,
                                style: const TextStyle(
                                  fontFamily: 'NotoSansKR',
                                  fontSize: 12,
                                  height: 1.5,
                                  color: Color(0xFF646367),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    post.dDayText,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF646367),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
