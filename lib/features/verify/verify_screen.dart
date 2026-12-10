import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/tabs.dart';
import '../../domain/matching.dart';
import '../../domain/models.dart';
import '../../domain/verification.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import '../../widgets/photo_field.dart';
import '../../widgets/record_card.dart';
import '../../widgets/step_tile.dart';
import '../sms_log/sms_sheet.dart';
import 'receipt.dart';
import 'verify_controller.dart';

class VerifyScreen extends ConsumerWidget {
  const VerifyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(verifyProvider);
    final recs = {for (final r in ref.watch(recsProvider)) r.id: r};
    final lost = recs[session?.lostId];
    final found = recs[session?.foundId];
    return AppPage(
      tab: AppTab.verify,
      child: session == null || lost == null || found == null
          ? const _PickPair()
          : session.closed != null
          ? _Done(lost: lost, found: session.closed!)
          : _Checklist(
              key: ValueKey((lost.id, found.id, session.id)),
              lost: lost,
              found: found,
              session: session,
            ),
    );
  }
}

/// Choosing the claimant's report and the stored record by hand.
class _PickPair extends ConsumerStatefulWidget {
  const _PickPair();

  @override
  ConsumerState<_PickPair> createState() => _PickPairState();
}

class _PickPairState extends ConsumerState<_PickPair> {
  String? _lostId;
  String? _foundId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);
    final recs = ref.watch(recsProvider);
    final open = recs.where((r) => r.status == RecStatus.open).toList();
    final lost =
        open.where((r) => r.id == _lostId).firstOrNull ?? open.firstOrNull;
    // A bag report must never lead to a child, so only the same kind is listed.
    final stored = recs
        .where((r) => r.status == RecStatus.stored && r.sub == lost?.sub)
        .toList();
    final found =
        stored.where((r) => r.id == _foundId).firstOrNull ?? stored.firstOrNull;

    return Gapped(
      children: [
        PageTitle(l.verifyTitle, intro: l.verifyPickIntro),
        KpCard(
          child: Gapped(
            children: [
              if (lost == null)
                Muted(l.matchEmpty)
              else
                AutoGrid(
                  minWidth: 260,
                  children: [
                    Labeled(
                      label: l.verifyPickLost,
                      child: KpDropdown<String>(
                        value: lost.id,
                        items: [
                          for (final r in open)
                            (r.id, '${r.id} · ${labels.title(r)} · ${r.name}'),
                        ],
                        onChanged: (id) => setState(() => _lostId = id),
                      ),
                    ),
                    Labeled(
                      label: l.verifyPickFound,
                      child: found == null
                          ? Muted(l.verifyPickNone)
                          : KpDropdown<String>(
                              value: found.id,
                              items: [
                                for (final r in stored)
                                  (r.id, '${r.id} · ${labels.title(r)}'),
                              ],
                              onChanged: (id) => setState(() => _foundId = id),
                            ),
                    ),
                  ],
                ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton(
                    onPressed: lost == null || found == null
                        ? null
                        : () => ref
                              .read(verifyProvider.notifier)
                              .start(lost.id, found.id),
                    child: Text(l.verifyStart),
                  ),
                  OutlinedButton(
                    onPressed: () => context.go(AppTab.lost.path),
                    child: Text(l.verifyNewLost),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Checklist extends ConsumerStatefulWidget {
  const _Checklist({
    super.key,
    required this.lost,
    required this.found,
    required this.session,
  });

  final Rec lost;
  final Rec found;
  final VerifySession session;

  @override
  ConsumerState<_Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends ConsumerState<_Checklist> {
  late final _otp = TextEditingController(text: _v.otpInput);
  late final _last4 = TextEditingController(text: _v.idLast4);
  late final _officer = TextEditingController(text: _v.officer);
  late final _supervisor = TextEditingController(text: _v.supervisor);
  bool _busy = false;
  bool _sendingOtp = false;

  Verification get _v => widget.session.checklist;
  VerifyController get _controller => ref.read(verifyProvider.notifier);

  @override
  void dispose() {
    _otp.dispose();
    _last4.dispose();
    _officer.dispose();
    _supervisor.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (_sendingOtp) return;
    setState(() => _sendingOtp = true);
    try {
      await _controller.sendOtp();
      if (!mounted) return;
      _otp.clear();
      toast(context, context.l.vOtpSent);
      await showSmsSheet(context);
    } catch (_) {
      if (mounted) toast(context, context.l.saveFailed);
    } finally {
      if (mounted) setState(() => _sendingOtp = false);
    }
  }

  Future<void> _handOver() async {
    setState(() => _busy = true);
    final l = context.l;
    try {
      await _controller.handOver();
      if (!mounted) return;
      AppPage.scrollToTop(context);
      toast(context, l.vDoneToast);
    } catch (_) {
      if (mounted) toast(context, l.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lost = widget.lost;
    final found = widget.found;
    final check = _v.check(found);
    final score = MatchEngine(ref.watch(kendrasProvider)).score(lost, found);

    return Gapped(
      children: [
        PageTitle(
          l.verifyPairTitle(lost.id, found.id),
          intro: l.verifyPairIntro(score?.value ?? 0),
        ),
        AutoGrid(
          minWidth: 340,
          children: [
            Gapped(
              children: [
                KpCard(
                  child: Gapped(
                    gap: 8,
                    children: [Muted(l.verifyClaimant), RecordView(lost)],
                  ),
                ),
                KpCard(
                  child: Gapped(
                    gap: 8,
                    children: [Muted(l.verifyStored), RecordView(found)],
                  ),
                ),
              ],
            ),
            KpCard(
              child: Gapped(
                children: [
                  StepTile(
                    number: 1,
                    done: check.otp,
                    title: l.vOtpTitle,
                    child: _otpStep(),
                  ),
                  StepTile(
                    number: 2,
                    done: check.identity,
                    title: found.isPerson ? l.vIdentTitle : l.vSecretTitle,
                    child: found.isPerson ? _identStep() : _secretStep(),
                  ),
                  StepTile(
                    number: 3,
                    done: check.idProof,
                    title: l.vIdTitle,
                    child: _idStep(),
                  ),
                  StepTile(
                    number: 4,
                    done: check.officer,
                    title: found.isPerson ? l.vOfficerPerson : l.vOfficerItem,
                    child: _officerStep(),
                  ),
                  StepTile(
                    number: 5,
                    done: widget.session.photo != null,
                    title: l.vPhotoTitle,
                    child: PhotoField(
                      photo: widget.session.photo,
                      onChanged: _controller.setPhoto,
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SaffronButton(
                        label: found.isPerson ? l.vHandPerson : l.vHandItem,
                        onPressed: check.canHandOver && !_busy
                            ? _handOver
                            : null,
                      ),
                      OutlinedButton(
                        onPressed: _controller.cancel,
                        child: Text(l.cancel),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _otpStep() {
    final l = context.l;
    return Gapped(
      gap: 8,
      children: [
        Muted(l.vOtpNote(widget.lost.mobile!.masked)),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton(
              onPressed: _sendingOtp ? null : _sendOtp,
              child: Text(_v.otp == null ? l.vOtpSend : l.vOtpResend),
            ),
            SizedBox(
              width: 120,
              child: TextField(
                controller: _otp,
                keyboardType: TextInputType.number,
                inputFormatters: const [DigitsFormatter(4)],
                decoration: InputDecoration(hintText: l.vOtpHint),
                onChanged: (t) =>
                    _controller.update((v) => v.copyWith(otpInput: t)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _secretStep() {
    final l = context.l;
    void answer(bool ok) => _controller.update((v) => v.copyWith(secretOk: ok));
    return Gapped(
      gap: 8,
      children: [
        Muted(l.vSecretNote),
        SecretMark(widget.found.secret),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton(
              onPressed: () => answer(true),
              child: Text(l.vSecretYes),
            ),
            RedButton(label: l.vSecretNo, onPressed: () => answer(false)),
          ],
        ),
        if (_v.secretOk == true) Text(l.vSecretOk),
        if (_v.secretOk == false)
          ToneBox(tone: BoxTone.warn, child: Text(l.vSecretWarn)),
      ],
    );
  }

  Widget _identStep() {
    final l = context.l;
    final token = widget.lost.token ?? '';
    return Gapped(
      gap: 8,
      children: [
        Muted(l.vIdentNote),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (method, label) in [
              (IdentMethod.band, l.vIdentBand),
              (IdentMethod.child, l.vIdentChild),
              (IdentMethod.photo, l.vIdentPhoto),
            ])
              KpChip(
                label: label,
                selected: _v.ident == method,
                onTap: () =>
                    _controller.update((v) => v.copyWith(ident: method)),
              ),
          ],
        ),
        if (token.isNotEmpty && token == widget.found.token)
          Muted(l.vIdentTokenSame),
      ],
    );
  }

  Widget _idStep() {
    final l = context.l;
    return Gapped(
      gap: 8,
      children: [
        Muted(l.vIdNote),
        AutoGrid(
          minWidth: 150,
          gap: 10,
          children: [
            KpDropdown<IdType?>(
              value: _v.idType,
              items: [
                if (_v.idType == null) (null, l.vIdPick),
                for (final t in IdType.values) (t, l.idTypeName(t.name)),
              ],
              onChanged: (t) =>
                  _controller.update((v) => v.copyWith(idType: t)),
            ),
            TextField(
              controller: _last4,
              keyboardType: TextInputType.number,
              inputFormatters: const [DigitsFormatter(4)],
              decoration: InputDecoration(hintText: l.vIdLast4),
              onChanged: (t) =>
                  _controller.update((v) => v.copyWith(idLast4: t)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _officerStep() {
    final l = context.l;
    return Gapped(
      gap: 8,
      children: [
        TextField(
          controller: _officer,
          decoration: InputDecoration(hintText: l.vOfficerHint),
          onChanged: (t) => _controller.update((v) => v.copyWith(officer: t)),
        ),
        if (widget.found.isValuable) ...[
          Muted(l.vSupervisorNote),
          TextField(
            controller: _supervisor,
            decoration: InputDecoration(hintText: l.vSupervisorHint),
            onChanged: (t) =>
                _controller.update((v) => v.copyWith(supervisor: t)),
          ),
        ],
      ],
    );
  }
}

class _Done extends ConsumerWidget {
  const _Done({required this.lost, required this.found});

  final Rec lost;
  final Rec found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: KpCard(
        child: Gapped(
          children: [
            PageTitle(found.isPerson ? l.vDonePerson : l.vDoneItem),
            Receipt(found),
            Muted(l.vDoneNote(lost.mobile!.masked)),
            if (found.isPerson) Muted(l.vDoneWiped),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(
                  onPressed: ref.read(verifyProvider.notifier).cancel,
                  child: Text(l.vNext),
                ),
                OutlinedButton(
                  onPressed: () => context.go(AppTab.recs.path),
                  child: Text(l.vSeeRegister),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
