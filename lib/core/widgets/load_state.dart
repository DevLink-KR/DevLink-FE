import 'package:flutter/material.dart';

class LoadSkeleton extends StatelessWidget {
  const LoadSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: '불러오는 중',
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(
          3,
          (_) => Container(
            height: 64,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    ),
  );
}

class LoadNotice extends StatelessWidget {
  const LoadNotice(
    this.message, {
    super.key,
    this.onAction,
    this.label = '다시 시도',
    this.isError = false,
  });
  final String message;
  final VoidCallback? onAction;
  final String label;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isError ? Icons.cloud_off_outlined : Icons.inbox_outlined,
            size: 28,
            color: isError ? colors.error : colors.onSurfaceVariant,
            semanticLabel: isError ? '오류' : '안내',
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (onAction != null)
            TextButton(onPressed: onAction, child: Text(label)),
        ],
      ),
    );
  }
}
