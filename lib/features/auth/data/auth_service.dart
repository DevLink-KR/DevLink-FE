import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  AuthService(
    this._auth,
    this._firestore, {
    SharedPreferencesAsync? preferences,
  }) : _providedPreferences = preferences;

  final fb.FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;
  final SharedPreferencesAsync? _providedPreferences;
  late final SharedPreferencesAsync _preferences =
      _providedPreferences ?? SharedPreferencesAsync();
  final _google = GoogleSignIn.instance;
  Future<void>? _googleInitialization;
  String? _pendingProfileName;
  String? _pendingProfileUid;

  late final Stream<fb.User?> users =
      _auth?.userChanges() ?? const Stream.empty();
  fb.User? get currentUser => _auth?.currentUser;
  String? get pendingProfileName =>
      _pendingProfileUid == currentUser?.uid ? _pendingProfileName : null;

  fb.FirebaseAuth get firebase =>
      _auth ?? (throw StateError('Firebase 초기화 실패'));

  Future<void> signInWithEmail(String email, String password) async {
    await firebase.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<bool> createAccount(String name, String email, String password) async {
    final credential = await firebase.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final displayName = name.trim();
    _rememberPendingProfileName(credential.user!.uid, displayName);
    try {
      try {
        await _preferences.setString(
          _pendingProfileNameKey(credential.user!.uid),
          displayName,
        );
      } catch (_) {
        // Keep the in-memory recovery path available if local storage is unavailable.
      }
      await _saveProfileName(credential.user!, displayName);
      await _clearPendingProfileName(credential.user!.uid);
      return true;
    } on Exception {
      return false;
    }
  }

  Future<String?> restorePendingProfileName() async {
    final user = currentUser;
    if (user == null) return null;
    if (_pendingProfileUid == user.uid && _pendingProfileName != null) {
      return _pendingProfileName;
    }
    try {
      final name = await _preferences.getString(
        _pendingProfileNameKey(user.uid),
      );
      if (name == null || name.trim().isEmpty) return null;
      _rememberPendingProfileName(user.uid, name);
      return name;
    } catch (_) {
      return null;
    }
  }

  Future<void> retryPendingProfileName() async {
    final user = currentUser;
    if (user == null) throw StateError('로그인이 필요해요.');
    final name = pendingProfileName ?? await restorePendingProfileName();
    if (name == null || name.trim().isEmpty) {
      throw StateError('다시 저장할 프로필 이름이 없어요.');
    }

    try {
      await _saveProfileName(user, name.trim());
      await _clearPendingProfileName(user.uid);
    } on Exception {
      _rememberPendingProfileName(user.uid, name.trim());
      rethrow;
    }
  }

  String _pendingProfileNameKey(String uid) =>
      'devlink.pending_profile_name.$uid';

  void _rememberPendingProfileName(String uid, String name) {
    _pendingProfileUid = uid;
    _pendingProfileName = name;
  }

  Future<void> _clearPendingProfileName(String uid) async {
    try {
      await _preferences.remove(_pendingProfileNameKey(uid));
    } catch (_) {
      // A later retry is safe because the profile write is idempotent.
    }
    if (_pendingProfileUid == uid) {
      _pendingProfileUid = null;
      _pendingProfileName = null;
    }
  }

  Future<void> _saveProfileName(fb.User user, String name) async {
    await user.updateDisplayName(name);
    final firestore = _firestore;
    if (firestore == null) return;

    final reference = firestore.collection('users').doc(user.uid);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      transaction.set(reference, <String, Object>{
        'displayName': name,
        if (!snapshot.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> _initializeGoogle() async {
    try {
      await (_googleInitialization ??= _google.initialize());
    } on Exception {
      _googleInitialization = null;
      rethrow;
    }
  }

  Future<void> signInWithGoogle() async {
    final auth = firebase;
    await _initializeGoogle();
    final account = await _google.authenticate();
    final token = account.authentication.idToken;
    if (token == null) throw StateError('Google 인증 정보 누락');
    await auth.signInWithCredential(
      fb.GoogleAuthProvider.credential(idToken: token),
    );
  }

  Future<void> signInWithGitHub() async {
    final provider = fb.GithubAuthProvider()..addScope('user:email');
    await firebase.signInWithProvider(provider);
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = firebase.currentUser;
    if (user == null ||
        user.email == null ||
        !user.providerData.any(
          (provider) => provider.providerId == 'password',
        )) {
      throw fb.FirebaseAuthException(code: 'password-provider-required');
    }
    await user.reauthenticateWithCredential(
      fb.EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      ),
    );
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() async {
    final usedGoogle =
        currentUser?.providerData.any(
          (provider) =>
              provider.providerId == fb.GoogleAuthProvider.PROVIDER_ID,
        ) ??
        false;

    if (_auth != null) {
      await _auth.signOut();
    }
    if (usedGoogle) {
      try {
        await _initializeGoogle();
        await _google.signOut();
      } catch (_) {}
    }
  }

  Future<String?> loadProfileName(fb.User user) async {
    if (_firestore == null) return user.displayName;
    try {
      final reference = _firestore.collection('users').doc(user.uid);
      final name = user.displayName?.trim();
      if (name == null || name.isEmpty) {
        return await reference.get().then(
          (snapshot) => snapshot.data()?['displayName'] as String?,
        );
      }

      final displayName = String.fromCharCodes(name.runes.take(40));
      return await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        if (snapshot.exists) return snapshot.data()?['displayName'] as String?;

        transaction.set(reference, <String, Object>{
          'displayName': displayName,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return displayName;
      });
    } catch (_) {
      return user.displayName;
    }
  }
}

String authErrorMessage(Object error) {
  if (error is fb.FirebaseAuthException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => '이메일 또는 비밀번호를 확인해 주세요.',
      'email-already-in-use' => '이미 가입된 이메일이에요.',
      'password-provider-required' => '이메일로 로그인한 계정에서 변경할 수 있어요.',
      'requires-recent-login' => '다시 로그인한 후 변경해 주세요.',
      'weak-password' => '더 안전한 비밀번호를 입력해 주세요.',
      'network-request-failed' => '네트워크 연결을 확인해 주세요.',
      'too-many-requests' => '잠시 후 다시 시도해 주세요.',
      _ => '인증에 실패했어요. 다시 시도해 주세요.',
    };
  }
  if (error is GoogleSignInException) {
    if (error.code == GoogleSignInExceptionCode.canceled) {
      return 'Google 로그인을 취소했어요.';
    }
    return 'Google 로그인에 실패했어요. 오류 코드: ${error.code.name}';
  }
  return '로그인 처리에 실패했어요. 연결과 앱 인증 설정을 확인해 주세요.';
}
