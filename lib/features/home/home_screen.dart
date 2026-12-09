import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/app_theme.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/load_state.dart';
import '../profile/ui/profile_screen.dart';
import '../auth/data/auth_service.dart';
import '../auth/ui/auth_widgets.dart';
import '../auth/ui/login_screen.dart';
import 'data/project_api_service.dart';
import 'data/project_model.dart';
import 'matching_screen.dart';
import 'ui/widgets/home_filter_bar.dart';
import 'ui/widgets/project_card.dart';
import '../profile/data/profile_api_service.dart';
import '../profile/data/profile_draft.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.user,
    this.auth,
    this.onSignOut,
    this.loadProjects,
    this.profile,
    this.profileLoading = false,
    this.profileError,
    this.onProfileRetry,
    this.initialIndex = 0,
    this.pendingProfileName,
    this.profileNameSaving = false,
    this.onRetryProfileName,
  });

  final UserProfile? profile;
  final bool profileLoading;
  final String? profileError;
  final VoidCallback? onProfileRetry;
  final int initialIndex;
  final String? pendingProfileName;
  final bool profileNameSaving;
  final Future<void> Function()? onRetryProfileName;
  final Future<List<ProjectPost>> Function()? loadProjects;
  final User? user;
  final AuthService? auth;
  final VoidCallback? onSignOut;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final ProjectApiService _projectApi = ProjectApiService();
  List<ProjectPost> _allPosts = [];
  bool _isLoading = false;
  bool _availableOnly = false;
  Timer? _searchTimer;
  bool _loadFailed = false;
  String? _loadError;

  // 필터 및 검색 상태
  final TextEditingController _searchController = TextEditingController();
  ProjectType? _selectedType;
  String? _selectedRole;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadBackendProjects();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex &&
        _currentIndex == oldWidget.initialIndex) {
      _currentIndex = widget.initialIndex;
    }
  }

  Future<void> _loadBackendProjects() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _loadFailed = false;
      _loadError = null;
    });
    try {
      final posts = await (widget.loadProjects ?? _projectApi.fetchProjects)();
      if (mounted) {
        setState(() {
          _allPosts = posts;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
          _loadError = error is ApiException
              ? error.message
              : '프로젝트를 불러오지 못했어요.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _searchChanged(String query) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _searchQuery = query);
    });
  }

  void _clearSearch() {
    _searchTimer?.cancel();
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _resetFilters({bool explore = false}) {
    _searchTimer?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedRole = null;
      _selectedType = null;
      _availableOnly = false;
      if (explore) _currentIndex = 1;
    });
  }

  List<ProjectPost> _newestFirst(Iterable<ProjectPost> source) {
    final posts = source.toList();
    posts.sort((a, b) {
      if (a.createdAt == null) return b.createdAt == null ? 0 : 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return posts;
  }

  List<ProjectPost> get _latestPosts => _newestFirst(_allPosts);

  List<ProjectPost> get _filteredPosts {
    final posts = _allPosts.where((post) {
      if (_selectedType != null && post.type != _selectedType) return false;
      if (_selectedRole != null &&
          !post.roles.any((role) => role.roleName == _selectedRole)) {
        return false;
      }
      if (_availableOnly &&
          (!post.isOpen ||
              !post.roles.any(
                (role) =>
                    role.hasAvailableSeat &&
                    (_selectedRole == null || role.roleName == _selectedRole),
              ))) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchesTitle = post.title.toLowerCase().contains(q);
        final matchesDesc = post.description.toLowerCase().contains(q);
        final matchesTech = post.techStack.any(
          (t) => t.toLowerCase().contains(q),
        );
        final matchesRole = post.roles.any(
          (r) => r.roleName.toLowerCase().contains(q),
        );
        if (!matchesTitle && !matchesDesc && !matchesTech && !matchesRole) {
          return false;
        }
      }
      return true;
    });
    return _newestFirst(posts);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final compact =
        MediaQuery.sizeOf(context).width < 400 || scaler.scale(22) > 28;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _currentIndex == 3 || _currentIndex == 2
          ? AppBar(
              title: Text(_currentIndex == 3 ? '프로필' : '매칭'),
              centerTitle: true,
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
            )
          : PreferredSize(
              preferredSize: Size.fromHeight(
                compact
                    ? scaler.scale(26) + scaler.scale(19) + 80
                    : scaler.scale(26) + 54,
              ),
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: compact
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _brand(context),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: _createButton(),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [_brand(context), _createButton()],
                            ),
                    ),
                  ),
                ),
              ),
            ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: IndexedStack(
              index: _currentIndex,
              children: [
                _currentIndex == 0
                    ? _buildHomeTab(context)
                    : const SizedBox.shrink(),
                _currentIndex == 1
                    ? _buildHomeTab(context, explore: true)
                    : const SizedBox.shrink(),
                _currentIndex == 2
                    ? MatchingScreen(
                        loadProfile: widget.user == null
                            ? null
                            : ProfileApiService().fetch,
                        onExplore: () => _resetFilters(explore: true),
                        loadRecommendations: widget.user == null
                            ? null
                            : _projectApi.fetchRecommendations,
                      )
                    : const SizedBox.shrink(),
                _currentIndex == 3
                    ? ProfileScreen(
                        profile: widget.profile,
                        profileLoading: widget.profileLoading,
                        profileError: widget.profileError,
                        onRetry: widget.onProfileRetry,
                        pendingProfileName: widget.pendingProfileName,
                        profileNameSaving: widget.profileNameSaving,
                        onRetryProfileName: widget.onRetryProfileName,
                        user: widget.user,
                        auth: widget.auth,
                        onSignOut: widget.onSignOut,
                      )
                    : const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE7E6E9))),
        ),
        child: BottomNavigationBar(
          elevation: 0,
          iconSize: 20,
          currentIndex: _currentIndex,
          onTap: (value) => setState(() => _currentIndex = value),
          items: [
            for (final tab in [
              ('home', '홈'),
              ('explore', '탐색'),
              ('matching', '매칭'),
              ('profile', '프로필'),
            ])
              BottomNavigationBarItem(
                label: tab.$2,
                icon: Builder(
                  builder: (context) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: SvgPicture.asset(
                      'assets/home/${tab.$1}.svg',
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        IconTheme.of(context).color ??
                            Theme.of(context).colorScheme.onSurfaceVariant,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _brand(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SvgPicture.asset('assets/home/logo.svg', width: 22, height: 22),
      const SizedBox(width: 8),
      const Text(
        'DevLink',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: devLinkInk,
        ),
      ),
      if (MediaQuery.sizeOf(context).width >= 400 &&
          MediaQuery.textScalerOf(context).scale(22) <= 28) ...[
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F4),
            borderRadius: BorderRadius.circular(7),
          ),
          child: const Text(
            '우리 학교',
            style: TextStyle(
              fontFamily: 'NotoSansKR',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF55555A),
            ),
          ),
        ),
      ],
    ],
  );

  Widget _createButton() => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      side: const BorderSide(color: Color(0xFFE7E6E9)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    onPressed: () async {
      await Navigator.of(context).pushNamed('/projects/create');
      if (mounted) _loadBackendProjects();
    },
    icon: SvgPicture.asset('assets/home/plus.svg', width: 16, height: 16),
    label: const Text(
      '모집 글쓰기',
      style: TextStyle(
        fontFamily: 'NotoSansKR',
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _buildHomeTab(BuildContext context, {bool explore = false}) {
    final allMatchingPosts = _filteredPosts;
    final posts = explore ? allMatchingPosts : _latestPosts.take(3).toList();
    final hasActiveFilters =
        _searchQuery.isNotEmpty ||
        _selectedRole != null ||
        _selectedType != null ||
        _availableOnly;

    return RefreshIndicator(
      onRefresh: _loadBackendProjects,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    explore ? '교내 프로젝트 탐색' : '우리 학교에서\n팀원을 찾아보세요',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    explore
                        ? '관심 기술과 역할에 맞는 팀을 찾아보세요.'
                        : '동아리·교내 대회·전공 프로젝트 팀원 모집',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (explore)
            SliverToBoxAdapter(
              child: HomeFilterBar(
                searchController: _searchController,
                selectedType: _selectedType,
                selectedRole: _selectedRole,
                onTypeSelected: (type) => setState(() => _selectedType = type),
                onRoleSelected: (role) => setState(() => _selectedRole = role),
                onSearchChanged: _searchChanged,
                onSearchClear: _clearSearch,
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _currentIndex = 1),
                  icon: const Icon(Icons.search),
                  label: const Text('모집 글 둘러보기'),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      explore ? '검색 결과' : '최근 모집 글',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (explore && hasActiveFilters)
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('필터 초기화'),
                    )
                  else if (!explore)
                    TextButton(
                      onPressed: () => setState(() => _currentIndex = 1),
                      child: const Text('모두 보기'),
                    ),
                ],
              ),
            ),
          ),
          if (explore)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (widget.user != null)
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed('/projects/recent'),
                        child: const Text('최근 본 모집 글'),
                      ),
                    FilterChip(
                      label: const Text('지원 가능한 글만 보기'),
                      selected: _availableOnly,
                      onSelected: (value) =>
                          setState(() => _availableOnly = value),
                    ),
                    if (!_isLoading && !_loadFailed)
                      Text('검색 결과 ${allMatchingPosts.length}개'),
                  ],
                ),
              ),
            ),
          if (_isLoading && _allPosts.isEmpty)
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverToBoxAdapter(child: LoadSkeleton()),
            ),
          if (_loadFailed)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: LoadNotice(
                  _loadError ?? '프로젝트를 불러오지 못했어요.',
                  onAction: _loadBackendProjects,
                  isError: true,
                ),
              ),
            ),
          if (posts.isEmpty && !_isLoading && !_loadFailed)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(explore: explore),
            )
          else if (posts.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              sliver: SliverList.builder(
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return ProjectCard(
                    post: post,
                    onTap: () =>
                        Navigator.of(context)
                            .pushNamed('/projects/detail', arguments: post),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({required bool explore}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 64, color: Color(0xFFADB5BD)),
            const SizedBox(height: 16),
            Text(
              _allPosts.isEmpty ? '아직 등록된 프로젝트가 없어요.' : '조건에 맞는 프로젝트가 없어요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF495057),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _allPosts.isEmpty
                  ? '새 프로젝트에서 함께할 팀원을 모집해 보세요.'
                  : '다른 검색어나 필터를 선택해 보세요.',
              style: TextStyle(fontSize: 13, color: Color(0xFF868E96)),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _allPosts.isEmpty
                  ? () => Navigator.of(context).pushNamed('/projects/create')
                  : explore
                  ? _resetFilters
                  : () => setState(() => _currentIndex = 1),
              child: Text(
                _allPosts.isEmpty
                    ? '모집 글 등록하기'
                    : explore
                    ? '필터 초기화'
                    : '모집 글 둘러보기',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountHome extends StatefulWidget {
  const AccountHome({super.key, required this.user, required this.auth});

  final User? user;
  final AuthService auth;

  @override
  State<AccountHome> createState() => _AccountHomeState();
}

class _AccountHomeState extends State<AccountHome> {
  bool _signingOut = false;
  bool _savingProfileName = false;
  bool _openProfileForPendingName = false;
  String? _pendingProfileName;
  late Future<UserProfile> _profile;

  @override
  void initState() {
    super.initState();
    _profile = ProfileApiService().sync();
    _pendingProfileName = widget.auth.pendingProfileName;
    _openProfileForPendingName = _pendingProfileName != null;
    unawaited(_restorePendingProfileName());
  }

  Future<void> _restorePendingProfileName() async {
    final name = await widget.auth.restorePendingProfileName();
    if (!mounted || name == null) return;
    setState(() {
      _pendingProfileName = name;
      _openProfileForPendingName = true;
    });
  }

  Future<void> _retryPendingProfileName() async {
    if (_savingProfileName || _pendingProfileName == null) return;
    setState(() => _savingProfileName = true);
    try {
      await widget.auth.retryPendingProfileName();
      if (mounted) {
        setState(() => _pendingProfileName = null);
        _retryProfile();
        showAuthMessage(context, '프로필 이름을 저장했어요.');
      }
    } catch (error) {
      if (mounted) {
        showAuthMessage(
          context,
          error is FirebaseAuthException
              ? authErrorMessage(error)
              : '프로필 이름 저장에 실패했어요. 연결을 확인하고 다시 시도해 주세요.',
        );
      }
    } finally {
      if (mounted) setState(() => _savingProfileName = false);
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await widget.auth.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => LoginScreen(auth: widget.auth)),
          (route) => false,
        );
      }
    } on Exception catch (error) {
      if (mounted) showAuthMessage(context, authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  void _retryProfile() {
    setState(() => _profile = ProfileApiService().sync());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile>(
      future: _profile,
      builder: (context, snapshot) => HomeScreen(
        user: widget.user,
        auth: widget.auth,
        profile: snapshot.data,
        profileLoading: snapshot.connectionState == ConnectionState.waiting,
        profileError: snapshot.hasError
            ? snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : '회원 정보를 불러오지 못했어요.'
            : null,
        onProfileRetry: _retryProfile,
        initialIndex: _openProfileForPendingName ? 3 : 0,
        pendingProfileName: _pendingProfileName,
        profileNameSaving: _savingProfileName,
        onRetryProfileName: _retryPendingProfileName,
        onSignOut: _signingOut ? null : _signOut,
      ),
    );
  }
}
