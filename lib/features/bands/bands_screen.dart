import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/session.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../data/repository.dart';
import '../../domain/models.dart';
import '../../domain/phone.dart';
import '../../domain/qr_payload.dart';
import '../../widgets/app_page.dart';
import '../../widgets/band_info.dart';
import '../../widgets/common.dart';
import '../../widgets/open_qr.dart';
import '../../widgets/qr_tag.dart';
import '../../widgets/rec_form.dart';

class BandsScreen extends ConsumerStatefulWidget {
  const BandsScreen({super.key, this.token});

  /// Token from a scan made on another tab.
  final String? token;

  @override
  ConsumerState<BandsScreen> createState() => _BandsScreenState();
}

class _BandsScreenState extends ConsumerState<BandsScreen> {
  late final _scan = TextEditingController(text: widget.token);
  late String? _checked = widget.token;
  Band? _issued;
  int _entry = 0;

  @override
  void didUpdateWidget(BandsScreen old) {
    super.didUpdateWidget(old);
    if (widget.token != old.token && widget.token != null) {
      _scan.text = _checked = widget.token!;
    }
  }

  @override
  void dispose() {
    _scan.dispose();
    super.dispose();
  }

  void _register(Band b) => context.go(
    AppTab.found.path,
    extra: PersonPrefill(token: b.token, age: b.age, gender: b.gender),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);
    final bands = ref.watch(bandsProvider).value ?? const <Band>[];

    final check = KpCard(
      child: Gapped(
        gap: 10,
        children: [
          Text(l.bandCheckTitle, style: context.text.titleLarge),
          Muted(l.bandCheckNote),
          TextField(
            controller: _scan,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(hintText: l.bandToken),
            onSubmitted: (t) => setState(() => _checked = t),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => setState(() => _checked = _scan.text),
                child: Text(l.check),
              ),
              OutlinedButton.icon(
                onPressed: () => scanAndOpen(context),
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(l.scan),
              ),
            ],
          ),
          if (_checked != null) BandInfo(_checked!, onRegister: _register),
        ],
      ),
    );

    final list = KpCard(
      child: Gapped(
        gap: 0,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              l.bandIssuedList(bands.length),
              style: context.text.titleLarge,
            ),
          ),
          for (final b in bands)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.kp.line)),
              ),
              child: Gapped(
                gap: 0,
                children: [
                  Text(
                    '${b.token} · ${l.bandChildLine(b.child, b.age)}',
                    style: context.text.titleSmall,
                  ),
                  Muted(
                    '${l.bandParentLine(b.parent, b.mobile.masked)} · '
                    '${labels.time(b.at)}',
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    return AppPage(
      tab: AppTab.band,
      child: Builder(
        builder: (context) => Gapped(
          children: [
            PageTitle(l.bandTitle, intro: l.bandIntro),
            AutoGrid(
              minWidth: 340,
              children: [
                // A scan from another tab should show its result first.
                if (widget.token != null) check,
                Gapped(
                  children: [
                    if (_issued != null)
                      QrTag(
                        code: QrPayload.band(_issued!.token),
                        heading: _issued!.token,
                        lines: [l.bandTagLine1, l.bandTagLine2],
                      ),
                    _BandForm(
                      key: ValueKey(_entry),
                      onIssued: (b) {
                        setState(() {
                          _issued = b;
                          _entry++;
                        });
                        AppPage.scrollToTop(context);
                        toast(context, l.bandIssuedToast(b.token));
                      },
                    ),
                  ],
                ),
                if (widget.token == null)
                  Gapped(children: [check, list])
                else
                  list,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BandForm extends ConsumerStatefulWidget {
  const _BandForm({super.key, required this.onIssued});

  final ValueChanged<Band> onIssued;

  @override
  ConsumerState<_BandForm> createState() => _BandFormState();
}

class _BandFormState extends ConsumerState<_BandForm> {
  final _form = GlobalKey<FormState>();
  final _parent = TextEditingController();
  final _mobile = TextEditingController();
  final _child = TextEditingController();
  final _age = TextEditingController();
  final _gate = TextEditingController();
  bool _gateEdited = false;
  Gender _gender = Gender.m;
  bool _saving = false;
  bool _showMobile = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final defaultGate = context.l.bandGateDefault;
    if (!_gateEdited && _gate.text != defaultGate) _gate.text = defaultGate;
  }

  @override
  void dispose() {
    for (final c in [_parent, _mobile, _child, _age, _gate]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _issue() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final band = await ref
          .read(repoProvider)
          .issueBand(
            BandDraft(
              parent: _parent.text,
              mobile: _mobile.text,
              child: _child.text,
              age: int.parse(_age.text),
              gender: _gender,
              gate: _gate.text,
            ),
            kendra: ref.read(sessionProvider).kendraId,
          );
      if (mounted) widget.onIssued(band);
    } catch (_) {
      if (mounted) toast(context, context.l.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? context.l.errRequired : null;

  String? _validAge(String? v) {
    final n = int.tryParse(v ?? '') ?? 0;
    return n >= 1 && n <= 17 ? null : context.l.errAge(17);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;

    Widget field(
      String label,
      TextEditingController controller, {
      FormFieldValidator<String>? validator,
      int? digits,
    }) {
      final isMobile = controller == _mobile;
      return Labeled(
        label: label,
        child: TextFormField(
          controller: controller,
          onChanged: controller == _gate ? (_) => _gateEdited = true : null,
          validator: validator,
          keyboardType: digits == null ? null : TextInputType.number,
          obscureText: isMobile && !_showMobile,
          decoration: isMobile
              ? InputDecoration(
                  suffixIcon: IconButton(
                    tooltip: _showMobile ? l.hideNumber : l.showNumber,
                    onPressed: () => setState(() => _showMobile = !_showMobile),
                    icon: Icon(
                      _showMobile
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                )
              : const InputDecoration(),
          inputFormatters: [if (digits != null) DigitsFormatter(digits)],
        ),
      );
    }

    return KpCard(
      child: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Gapped(
          children: [
            Text(l.bandNew, style: context.text.titleLarge),
            AutoGrid(
              minWidth: 150,
              children: [
                field(l.bandParent, _parent, validator: _required),
                field(
                  l.bandMobile,
                  _mobile,
                  digits: 10,
                  validator: (v) =>
                      isValidMobile(v ?? '') ? null : context.l.errMobile,
                ),
                field(l.bandChild, _child, validator: _required),
                field(l.bandAge, _age, digits: 2, validator: _validAge),
                Labeled(
                  label: l.fGender,
                  child: KpDropdown<Gender>(
                    value: _gender,
                    items: [(Gender.m, l.bandBoy), (Gender.f, l.bandGirl)],
                    onChanged: (g) => setState(() => _gender = g),
                  ),
                ),
                field(l.bandGate, _gate),
              ],
            ),
            SaffronButton(
              label: l.bandIssue,
              onPressed: _saving ? null : _issue,
            ),
          ],
        ),
      ),
    );
  }
}
