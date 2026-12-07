import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final _google = GoogleSignIn.instance;
  Future<void>? _googleInitialization;

  late final Stream<User?> users = _auth.userChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signInWithEmail(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<bool> createAccount(String name, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      await result.user!.updateDisplayName(name);
      return true;
    } on FirebaseAuthException {
      return false;
    }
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
    await _initializeGoogle();
    final account = await _google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(code: 'invalid-credential');
    }
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  Future<void> signOut() async {
    final usedGoogle =
        currentUser?.providerData.any(
          (provider) => provider.providerId == GoogleAuthProvider.PROVIDER_ID,
        ) ??
        false;

    await _auth.signOut();
    if (usedGoogle) {
      await _initializeGoogle();
      await _google.signOut();
    }
  }

  Future<String?> loadProfileName(User user) {
    final reference = _firestore.collection('users').doc(user.uid);
    final name = user.displayName?.trim();
    if (name == null || name.isEmpty) {
      return reference.get().then(
        (snapshot) => snapshot.data()?['displayName'] as String?,
      );
    }

    final displayName = String.fromCharCodes(name.runes.take(40));
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (snapshot.exists) return snapshot.data()?['displayName'] as String?;

      transaction.set(reference, <String, Object>{
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return displayName;
    });
  }
}

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-email' => '이메일 주소를 확인해 주세요.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => '이메일과 비밀번호를 확인해 주세요.',
      'email-already-in-use' => '이미 사용 중인 이메일이에요. 로그인해 주세요.',
      'account-exists-with-different-credential' =>
        '이 이메일은 다른 로그인 방식으로 가입되어 있어요.',
      'weak-password' => '더 강한 비밀번호를 입력해 주세요.',
      'user-disabled' => '이 계정은 현재 사용할 수 없어요.',
      'too-many-requests' => '요청이 너무 많아요. 잠시 후 다시 시도해 주세요.',
      'network-request-failed' => '네트워크 연결을 확인해 주세요.',
      'operation-not-allowed' => '이 로그인 방식을 현재 사용할 수 없어요.',
      _ => '계정 인증 중 문제가 발생했어요. 다시 시도해 주세요.',
    };
  }
  if (error is GoogleSignInException) {
    return 'Google 로그인에 실패했어요. 계정과 네트워크 연결을 확인해 주세요.';
  }
  return '요청을 완료하지 못했어요. 다시 시도해 주세요.';
}
