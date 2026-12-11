import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../app/session.dart';
import '../../app/tabs.dart';
import '../../widgets/common.dart';
import '../location/device_sharing.dart';
import 'account_api.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  Timer? _timer;
  String? _code;
  String _status = 'off';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (AccountApi.canRemember) {
      unawaited(_refresh());
      _timer = Timer.periodic(const Duration(seconds: 3), (_) => _refresh());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final state = await sharingChannel.invokeMapMethod<String, dynamic>(
        'status',
      );
      if (!mounted || state == null) return;
      setState(() {
        _code = state['code'] as String?;
        _status = state['state'] as String? ?? 'off';
      });
    } catch (_) {
      if (mounted) setState(() => _status = 'error');
    }
  }

  Future<void> _share() async {
    final l = context.l;
    final stop = _code != null || _status == 'starting';
    if (!stop) {
      final approved = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.accountShift),
          content: Text(l.accountShiftExplain),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.accountSubmit),
            ),
          ],
        ),
      );
      if (approved != true || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      if (stop) {
        await sharingChannel.invokeMethod<void>('stop');
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever ||
            !await Geolocator.isLocationServiceEnabled() ||
            await sharingChannel.invokeMethod<bool>('notifications') != true) {
          throw StateError('location permission unavailable');
        }
        if (!mounted) return;
        await startDeviceSharing(
          hindi: Localizations.localeOf(context).languageCode == 'hi',
          named: true,
          token: ref.read(sessionProvider.notifier).token,
        );
      }
      await _refresh();
    } catch (_) {
      if (mounted) toast(context, l.accountError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final session = ref.watch(sessionProvider);
    final account = session.account;
    if (account == null) return const SizedBox.shrink();
    final central = account.role == 'central_staff';
    final canOpenKendra =
        account.kendraCases && account.assignments.contains(session.kendraId);
    final backPath = account.role == 'yatri'
        ? AppTab.home(Role.public).path
        : !central && canOpenKendra
        ? AppTab.home(Role.staff).path
        : null;
    final stacked = context.canPop();
    final hasBack = stacked || backPath != null;
    void back() {
      if (context.canPop()) {
        context.pop();
      } else if (backPath != null) {
        context.go(backPath);
      }
    }

    return PopScope(
      canPop: stacked || !hasBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(central ? l.accountCentral : l.accountTitle),
          automaticallyImplyLeading: false,
          leading: hasBack ? BackButton(onPressed: back) : null,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              account.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            if (central) ...[
              if (AccountApi.canRemember)
                FilledButton.icon(
                  onPressed: _busy ? null : _share,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(
                    _code != null || _status == 'starting'
                        ? l.stopLocation
                        : l.accountShift,
                  ),
                )
              else
                Text(l.accountAndroid),
              if (_code != null) SelectableText(_code!),
              if (_status == 'error') Text(l.accountError),
            ] else if (account.role == 'yatri')
              FilledButton(
                onPressed: () => context.push(AppTab.pkendra.path),
                child: Text(l.shareLocation),
              ),
            if (canOpenKendra)
              OutlinedButton(
                onPressed: central
                    ? () => context.push(AppTab.dash.path)
                    : () => context.go(AppTab.dash.path),
                child: Text(l.accountWorkspace),
              ),
            TextButton(
              onPressed: () async {
                try {
                  await ref.read(sessionProvider.notifier).signOut();
                } catch (_) {
                  if (context.mounted) toast(context, l.accountUnavailable);
                }
              },
              child: Text(l.accountSignOut),
            ),
          ],
        ),
      ),
    );
  }
}
