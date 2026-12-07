import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/app_theme.dart';
import '../application/applications_screen.dart';
import '../auth/data/auth_service.dart';
import '../auth/ui/auth_widgets.dart';
import '../auth/ui/login_screen.dart';
import 'data/project_api_service.dart';
import 'data/project_model.dart';
import 'ui/widgets/home_filter_bar.dart';
import 'ui/widgets/project_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.user,
    this.auth,
    this.onSignOut,
    this.loadProjects,
  });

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
  bool _isLoading = true;
  bool _loadFailed = false;

  // 필터 및 검색 상태
  final TextEditingController _searchController = TextEditingController();
  ProjectType? _selectedType;
  String? _selectedRole;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadBackendProjects();
  }

  Future<void> _loadBackendProjects() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    try {
      final posts = await (widget.loadProjects ?? _projectApi.fetchProjects)();
      if (mounted) {
        setState(() {
          _allPosts = posts;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProjectPost> get _filteredPosts {
    final posts = _allPosts.where((post) {
      // 1. 카테고리 필터
      if (_selectedType != null && post.type != _selectedType) {
        return false;
      }
      // 2. 역할 필터
      if (_selectedRole != null && _selectedRole!.isNotEmpty) {
        final matchesRole = post.roles.any((r) {
          final name = r.roleName.toLowerCase();
          final keywords = switch (_selectedRole) {
            '개발' => [
              '개발',
              'flutter',
              'dart',
              'spring',
              'react',
              'kotlin',
              'frontend',
              'backend',
              '프론트',
              '백엔드',
            ],
            '디자인' => ['디자인', '디자이너', 'design', 'ui', 'ux'],
            '기획' => ['기획', 'pm', 'planning'],
            _ => ['기타'],
          };
          return keywords.any(name.contains);
        });
        if (!matchesRole) return false;
      }
      // 3. 검색어 필터 (제목, 소개, 필요 기술, 역할)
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
    }).toList();
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final compact =
        MediaQuery.sizeOf(context).width < 400 || scaler.scale(22) > 28;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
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
                    ? const ApplicationsScreen()
                    : const SizedBox.shrink(),
                _currentIndex == 3
                    ? _buildProfileTab(context)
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
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: SvgPicture.asset(
                    'assets/home/${tab.$1}.svg',
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF646367),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                activeIcon: Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: SvgPicture.asset(
                    'assets/home/${tab.$1}.svg',
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(
                      devLinkInk,
                      BlendMode.srcIn,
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
    final posts = _filteredPosts;
    return RefreshIndicator(
      onRefresh: _loadBackendProjects,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 17, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    explore ? '교내 프로젝트 탐색' : '우리 학교에서\n팀원을 찾아보세요',
                    style: const TextStyle(
                      fontFamily: 'NotoSansKR',
                      fontSize: 30,
                      height: 1.3,
                      letterSpacing: -0.8,
                      fontWeight: FontWeight.w700,
                      color: devLinkInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '동아리·교내 대회·전공 프로젝트 팀원 모집',
                    style: TextStyle(
                      fontFamily: 'NotoSansKR',
                      fontSize: 14,
                      height: 22 / 14,
                      color: Color(0xFF646367),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: HomeFilterBar(
              searchController: _searchController,
              selectedType: _selectedType,
              selectedRole: _selectedRole,
              onTypeSelected: (type) => setState(() => _selectedType = type),
              onRoleSelected: (role) => setState(() => _selectedRole = role),
              onSearchChanged: (query) => setState(() => _searchQuery = query),
              onSearchClear: () => setState(() => _searchQuery = ''),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      '교내 모집 프로젝트',
                      style: TextStyle(
                        fontFamily: 'NotoSansKR',
                        fontSize: 20,
                        height: 1.4,
                        letterSpacing: -0.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _currentIndex = 1;
                      _selectedRole = null;
                      _selectedType = null;
                      _searchQuery = '';
                      _searchController.clear();
                    }),
                    child: const Text(
                      '전체 보기',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF646367),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadFailed)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_outlined,
                        size: 32,
                        color: Color(0xFF646367),
                      ),
                      const SizedBox(height: 16),
                      const Text('프로젝트를 불러오지 못했어요.'),
                      const SizedBox(height: 8),
                      const Text(
                        '연결 상태를 확인하고 다시 시도해 주세요.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: _loadBackendProjects,
                        child: const Text('다시 시도'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (posts.isEmpty)
            SliverFillRemaining(hasScrollBody: false, child: _buildEmptyState())
          else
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

  Widget _buildEmptyState() {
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
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                  _selectedType = null;
                  _selectedRole = null;
                });
              },
              child: const Text('필터 초기화'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context) {
    final user = widget.user;
    final backendSession = AuthService.backendUserSession;
    final email = user?.email ?? backendSession?['email'] ?? '인증된 학생 계정';
    final name = user?.displayName ?? backendSession?['username'] ?? '학생';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 프로필 카드
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE9ECEF)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    name.isNotEmpty ? name[0] : 'S',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6FCF5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'DevLink 멤버',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0CA678),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF868E96),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 내 관심 분야 및 역할
          const Text(
            '내 관심 정보',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE9ECEF)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '아직 등록된 관심 역할이 없어요.',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                Text(
                  '아직 등록된 보유 기술이 없어요.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6C757D)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 계정 관리 목록
          const Text(
            '계정 및 보안',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('비밀번호 변경'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('비밀번호 변경 화면으로 이동합니다.')),
                    );
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF1F3F5)),
                if (widget.onSignOut != null)
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.redAccent),
                    title: const Text(
                      '로그아웃',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    onTap: widget.onSignOut,
                  ),
              ],
            ),
          ),
        ],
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

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      user: widget.user,
      auth: widget.auth,
      onSignOut: _signingOut ? null : _signOut,
    );
  }
}
