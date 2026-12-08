import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../core/network/api_client.dart';
import 'data/application_item.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({
    super.key,
    this.embedded = false,
    this.initialReceived = false,
    this.loadApplications,
    this.onDecision,
  });
  final bool embedded;
  final bool initialReceived;
  final Future<List<ApplicationItem>> Function(bool received)? loadApplications;
  final Future<void> Function(String applicationId, ApplicationStatus status)?
  onDecision;
  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  late bool _received;
  bool _loading = false;
  String? _error;
  List<ApplicationItem> _items = [];
  final Set<String> _processing = {};
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _received = widget.initialReceived;
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    final received = _received;
    setState(() {
      _loading = true;
      _error = null;
      _items = [];
    });
    try {
      final loader = widget.loadApplications;
      if (loader == null) throw const ApiException('지원 내역 API 연결을 준비하고 있어요.');
      final items = await loader(received);
      if (mounted && request == _request) setState(() => _items = items);
    } catch (error) {
      if (mounted && request == _request) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : '지원 내역을 불러오지 못했어요.',
        );
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  Future<void> _decide(ApplicationItem item, ApplicationStatus status) async {
    if (_processing.contains(item.id) || widget.onDecision == null) {
      return;
    }
    final received = _received;
    final request = _request;
    setState(() => _processing.add(item.id));
    try {
      await widget.onDecision!(item.id, status);
      if (mounted && received == _received && request == _request) {
        setState(
          () => _items = _items
              .map(
                (value) =>
                    value.id == item.id ? value.withStatus(status) : value,
              )
              .toList(),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ApiException ? error.message : '처리하지 못했어요. 다시 시도해 주세요.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _processing.remove(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 32),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const Text(
                '내 지원 현황',
                style: TextStyle(
                  fontFamily: 'NotoSansKR',
                  fontSize: 26,
                  height: 1.4,
                  fontWeight: FontWeight.w700,
                  color: devLinkInk,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F5F7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    for (final received in [false, true])
                      Expanded(
                        child: Semantics(
                          selected: received == _received,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              backgroundColor: received == _received
                                  ? Colors.white
                                  : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                              foregroundColor: received == _received
                                  ? devLinkInk
                                  : const Color(0xFF646367),
                            ),
                            onPressed: () {
                              if (_received != received) {
                                setState(() => _received = received);
                                _load();
                              }
                            },
                            child: Text(
                              received ? '받은 지원' : '보낸 지원',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: received == _received
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                _notice(_error!, retry: widget.loadApplications != null)
              else if (_items.isEmpty)
                _notice(_received ? '아직 받은 지원이 없어요.' : '아직 보낸 지원이 없어요.')
              else
                for (final item in _items) ...[
                  if (_received)
                    Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F5F7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '내 모집 글',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF646367),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.projectTitle,
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  _card(item),
                  const SizedBox(height: 15),
                ],
            ],
          ),
        ),
      ),
    );
    if (widget.embedded) return body;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('매칭'),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _notice(String message, {bool retry = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: Color(0xFF646367),
          ),
        ),
        if (retry) ...[
          const SizedBox(height: 16),
          OutlinedButton(onPressed: _load, child: const Text('다시 시도')),
        ],
      ],
    ),
  );

  Widget _card(ApplicationItem item) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE7E6E9)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _received ? item.applicantName : item.projectTitle,
              style: const TextStyle(
                fontFamily: 'NotoSansKR',
                fontSize: 17,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: devLinkInk,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: item.status == ApplicationStatus.accepted
                    ? devLinkAccent.withAlpha(40)
                    : const Color(0xFFF6F5F7),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                item.status.label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF646367)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          item.role,
          style: const TextStyle(fontSize: 13, height: 1.5, color: devLinkInk),
        ),
        const SizedBox(height: 7),
        Text(
          _received
              ? item.message
              : switch (item.status) {
                  ApplicationStatus.pending => '지원서를 보냈어요. 모집자의 답변을 기다리고 있어요.',
                  ApplicationStatus.accepted => '팀이 꾸려졌어요. 모집자와 활동 일정을 확인하세요.',
                  ApplicationStatus.rejected => '이번 지원은 수락되지 않았어요.',
                },
          style: const TextStyle(
            fontSize: 13,
            height: 1.6,
            color: Color(0xFF646367),
          ),
        ),
        if (_received && item.status == ApplicationStatus.pending) ...[
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      _processing.contains(item.id) || widget.onDecision == null
                      ? null
                      : () => _decide(item, ApplicationStatus.rejected),
                  child: const Text('거절'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed:
                      _processing.contains(item.id) || widget.onDecision == null
                      ? null
                      : () => _decide(item, ApplicationStatus.accepted),
                  child: Text(_processing.contains(item.id) ? '처리 중' : '수락'),
                ),
              ),
            ],
          ),
          if (widget.onDecision == null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '지원 처리 API 연결 준비 중',
                style: TextStyle(fontSize: 12, color: Color(0xFF646367)),
              ),
            ),
        ],
      ],
    ),
  );
}
