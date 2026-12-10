import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository.dart';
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
  });

  /// What was chosen on the last run. The splash screen still comes first.
  static Future<Session> load(KendraRepository repo) async {
    final role = await repo.db.setting('role');
    final kendra = await repo.db.setting('kendra');
    final known = kendra != null && repo.config.kendras[kendra] != null;
    return Session(
      role: Role.values.asNameMap()[role],
      kendraId: known ? kendra : repo.config.kendras.all.first.id,
      language: repo.language,
    );
  }

  /// Null until someone chooses on the demo login screen.
  final Role? role;
  final String kendraId;
  final Language language;

  /// True once a language was picked on the splash screen.
  final bool started;

  Session copyWith({
    Role? role,
    String? kendraId,
    Language? language,
    bool? started,
  }) => Session(
    role: role ?? this.role,
    kendraId: kendraId ?? this.kendraId,
    language: language ?? this.language,
    started: started ?? this.started,
  );
}

/// The session saved on the last run, read in `main()`.
final initialSessionProvider = Provider<Session>(
  (ref) => Session(kendraId: ref.watch(configProvider).kendras.all.first.id),
);

class SessionNotifier extends Notifier<Session> {
  @override
  Session build() => ref.watch(initialSessionProvider);

  KendraRepository get _repo => ref.read(repoProvider);

  /// Switches screens, new SMS and untouched sample data to [language]. On the
  /// splash screen this also opens the app.
  Future<void> setLanguage(Language language) async {
    await _repo.setLanguage(language);
    state = state.copyWith(language: language, started: true);
  }

  Future<void> setRole(Role role) {
    state = state.copyWith(role: role);
    return _repo.db.putSetting('role', role.name);
  }

  Future<void> setKendra(String id) {
    state = state.copyWith(kendraId: id);
    return _repo.db.putSetting('kendra', id);
  }

  Future<void> setWorkspace(Role role, String kendraId) async {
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
