import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository.dart';
import '../features/account/account_api.dart';
import '../features/location/service.dart';
import 'language.dart';
import 'providers.dart';
import 'tabs.dart';

/// Who is using the app, where and in which language.
class Session {
  const Session({
    required this.kendraId,
    this.role,
    this.language = Language.hi,
    this.started = false,
    this.account,
  });

  /// The saved language and kendra, with a saved role only in demo mode.
  static Future<Session> load(KendraRepository repo) async {
    final role = await repo.db.setting('role');
    final kendra = await repo.db.setting('kendra');
    final known = kendra != null && repo.config.kendras[kendra] != null;
    return Session(
      role: repo.requireStaffIdentity ? null : Role.values.asNameMap()[role],
      kendraId: known ? kendra : repo.config.kendras.all.first.id,
      language: repo.language,
    );
  }

  /// Null until someone chooses on the demo login screen.
  final Role? role;
  final String kendraId;
  final Language language;

  /// True once the demo's language selection has been completed.
  final bool started;
  final AccountIdentity? account;

  Session copyWith({
    Role? role,
    String? kendraId,
    Language? language,
    bool? started,
    AccountIdentity? account,
    bool clearAccount = false,
  }) => Session(
    role: clearAccount ? null : role ?? this.role,
    kendraId: kendraId ?? this.kendraId,
    language: language ?? this.language,
    started: started ?? this.started,
    account: clearAccount ? null : account ?? this.account,
  );
}

/// The session saved on the last run, read in `main()`.
final initialSessionProvider = Provider<Session>(
  (ref) => Session(kendraId: ref.watch(configProvider).kendras.all.first.id),
);

class SessionNotifier extends Notifier<Session> {
  @override
  Session build() {
    if (_repo.requireStaffIdentity) {
      final timer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (state.account != null) unawaited(restore());
      });
      ref.onDispose(timer.cancel);
    }
    return ref.watch(initialSessionProvider);
  }

  KendraRepository get _repo => ref.read(repoProvider);
  String? _token;
  int _revision = 0;
  bool _checking = false;
  String? get token => _token;
  bool get secure => _repo.requireStaffIdentity;

  Future<void> signedIn(Json payload) async {
    _revision++;
    final account = AccountIdentity(payload['account'] as Json);
    _token = payload['token'] as String?;
    await AccountApi.remember(_token);
    _activate(account);
  }

  void _activate(AccountIdentity account) {
    final authorised = account.kendraCases ? account.assignments : <String>{};
    _repo.setCaseAccess(authorised);
    final staff = authorised.isNotEmpty;
    final kendra = !staff || authorised.contains(state.kendraId)
        ? state.kendraId
        : authorised.first;
    state = state.copyWith(
      account: account,
      kendraId: kendra,
      role: staff ? Role.staff : Role.public,
    );
  }

  Future<void> restore() async {
    if (!secure || _checking) return;
    _checking = true;
    final revision = _revision;
    try {
      final stored = _token ?? await AccountApi.rememberedToken();
      if (!kIsWeb && stored == null) return;
      final result = await RoomApi.call('auth/me', token: stored);
      if (revision != _revision) return;
      final account = AccountIdentity(result['account'] as Json);
      if (account.role == 'super_admin') throw ServiceError(403);
      _token = stored;
      _activate(account);
    } catch (error) {
      if (revision != _revision) return;
      if (error is ServiceError && error.status == 401) {
        _token = null;
        await AccountApi.remember(null);
      }
      if (state.account != null && revision == _revision) {
        _repo.setCaseAccess({});
        state = state.copyWith(clearAccount: true);
        unawaited(_stopSharing());
      }
    } finally {
      _checking = false;
    }
  }

  Future<void> signOut() async {
    _revision++;
    final previous = _token;
    _token = null;
    _repo.setCaseAccess({});
    state = state.copyWith(clearAccount: true);
    await AccountApi.remember(null);
    await _stopSharing();
    await RoomApi.call('auth/session', method: 'DELETE', token: previous);
  }

  Future<void> _stopSharing() async {
    if (!AccountApi.canRemember) return;
    try {
      await const MethodChannel('kumbh/sharing').invokeMethod<void>('stop');
    } on PlatformException {
      // The server expires and revokes the previous sharing lease independently.
    }
  }

  /// Switches screens, new SMS and untouched sample data to [language]. On the
  /// splash screen this also opens the app.
  Future<void> setLanguage(Language language) async {
    await _repo.setLanguage(language);
    state = state.copyWith(language: language, started: true);
  }

  Future<void> setRole(Role role) {
    if (secure && role == Role.staff && state.account?.kendraCases != true) {
      return Future.value();
    }
    state = state.copyWith(role: role);
    return _repo.db.putSetting('role', role.name);
  }

  Future<void> setKendra(String id) {
    if (secure &&
        state.role == Role.staff &&
        state.account?.assignments.contains(id) != true) {
      return Future.value();
    }
    state = state.copyWith(kendraId: id);
    return _repo.db.putSetting('kendra', id);
  }

  Future<void> setWorkspace(Role role, String kendraId) async {
    if (secure &&
        (role != state.role ||
            (role == Role.staff &&
                state.account?.assignments.contains(kendraId) != true))) {
      return;
    }
    if (role == state.role && kendraId == state.kendraId) return;
    final db = _repo.db;
    await db.transaction(() async {
      await db.putSetting('role', role.name);
      await db.putSetting('kendra', kendraId);
    });
    state = state.copyWith(role: role, kendraId: kendraId);
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, Session>(
  SessionNotifier.new,
);
