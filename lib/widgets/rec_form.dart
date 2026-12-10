import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/providers.dart';
import '../app/theme.dart';
import '../data/repository.dart';
import '../domain/ids.dart';
import '../domain/models.dart';
import '../domain/phone.dart';
import '../domain/qr_payload.dart';
import 'band_info.dart';
import 'common.dart';
import 'open_qr.dart';
import 'photo_field.dart';
import 'record_card.dart';

/// What a scanned band already tells us about a found child.
class PersonPrefill {
  const PersonPrefill({
    required this.token,
    required this.age,
    required this.gender,
  });

  final String token;
  final int age;
  final Gender gender;
}

/// The form for both "मिला" and "खोया".
class RecForm extends ConsumerStatefulWidget {
  const RecForm({
    super.key,
    required this.kind,
    required this.kendra,
    required this.onSaved,
    this.prefill,
  });

  final RecKind kind;

  /// Registering kendra, or [webKendra] when a pilgrim files the report.
  final String kendra;
  final PersonPrefill? prefill;

  /// Gets the new record and how many reports were told about a match.
  final void Function(Rec rec, int told) onSaved;

  @override
  ConsumerState<RecForm> createState() => _RecFormState();
}

class _RecFormState extends ConsumerState<RecForm> {
  final _form = GlobalKey<FormState>();
  final _brand = TextEditingController();
  final _pname = TextEditingController();
  late final _age = TextEditingController(
    text: widget.prefill?.age.toString() ?? '',
  );
  final _clothes = TextEditingController();
  late final _token = TextEditingController(text: widget.prefill?.token ?? '');
  final _desc = TextEditingController();
  final _secret = TextEditingController();
  final _name = TextEditingController();
  final _mobile = TextEditingController();

  late RecSub _sub = widget.prefill == null ? RecSub.item : RecSub.person;
  ItemCat _cat = ItemCat.bag;
  ItemColor? _color;
  late Gender? _gender = widget.prefill?.gender;
  late String _place = _isPublic
      ? ref.read(kendrasProvider).all.first.id
      : widget.kendra;
  late DateTime _time = ref.read(repoProvider).now();
  Uint8List? _photo;
  String? _checkedToken;
  bool _saving = false;
  bool _showMobile = false;

  bool get _isFound => widget.kind == RecKind.found;
  bool get _isPublic => widget.kendra == webKendra;
  bool get _isItem => _sub == RecSub.item;

  @override
  void didUpdateWidget(covariant RecForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isPublic &&
        widget.kendra != oldWidget.kendra &&
        _place == oldWidget.kendra) {
      _place = widget.kendra;
    }
  }

  @override
  void dispose() {
    for (final c in [
      _brand,
      _pname,
      _age,
      _clothes,
      _token,
      _desc,
      _secret,
      _name,
      _mobile,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final (rec, told) = await ref
          .read(repoProvider)
          .register(
            RecDraft(
              kind: widget.kind,
              sub: _sub,
              time: _time,
              place: _place,
              desc: _desc.text,
              brand: _brand.text,
              secret: _secret.text,
              cat: _cat,
              color: _color,
              age: int.tryParse(_age.text),
              gender: _gender,
              clothes: _clothes.text,
              pname: _pname.text,
              token: _token.text,
              name: _name.text,
              mobile: _mobile.text,
              photo: _photo,
            ),
            kendra: widget.kendra,
          );
      if (mounted) widget.onSaved(rec, told);
    } catch (_) {
      if (mounted) toast(context, context.l.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _scanToken() async {
    final code = await context.push<QrPayload>(scanPath);
    if (code == null || !mounted) return;
    if (code.kind != QrKind.band) return toast(context, context.l.bandUnknown);
    setState(() => _token.text = _checkedToken = code.value);
    await _applyBandPrefill(code.value);
  }

  Future<void> _applyBandPrefill(String raw) async {
    final token = normalizeToken(raw);
    if (token.isEmpty) return;
    final bands =
        ref.read(bandsProvider).value ?? await ref.read(bandsProvider.future);
    if (!mounted) return;
    final band = bands?.where((b) => b.token == token).firstOrNull;
    if (band == null) return;
    setState(() {
      if (_age.text.trim().isEmpty) _age.text = band.age.toString();
      _gender ??= band.gender;
    });
  }

  Future<void> _pickTime() async {
    final now = ref.read(repoProvider).now();
    final day = await showDatePicker(
      context: context,
      initialDate: _time,
      firstDate: now.subtract(const Duration(days: 120)),
      lastDate: now,
    );
    if (day == null || !mounted) return;
    final at = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (at == null || !mounted) return;
    final t = DateTime(day.year, day.month, day.day, at.hour, at.minute);
    setState(() => _time = t.isAfter(now) ? now : t);
  }

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? context.l.errRequired : null;

  String? _validMobile(String? v) {
    if ((v ?? '').isEmpty) return _isFound ? null : context.l.errRequired;
    return isValidMobile(v!) ? null : context.l.errMobile;
  }

  String? _validAge(String? v) {
    if ((v ?? '').trim().isEmpty) return null;
    final n = int.tryParse(v!.trim());
    return n != null && n >= 1 && n <= 110 ? null : context.l.errAge(110);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);

    Widget text(
      String label,
      TextEditingController controller, {
      String? hint,
      int lines = 1,
      FormFieldValidator<String>? validator,
    }) => Labeled(
      label: label,
      child: TextFormField(
        controller: controller,
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 3,
        decoration: InputDecoration(hintText: hint),
        validator: validator,
      ),
    );

    Widget digits(
      String label,
      TextEditingController controller,
      int length,
      FormFieldValidator<String> validator,
    ) {
      final isMobile = controller == _mobile;
      return Labeled(
        label: label,
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          obscureText: isMobile && !_showMobile,
          inputFormatters: [DigitsFormatter(length)],
          decoration: isMobile
              ? InputDecoration(
                  suffixIcon: IconButton(
                    tooltip: _showMobile ? l.hideNumber : l.showNumber,
                    onPressed: () =>
                        setState(() => _showMobile = !_showMobile),
                    icon: Icon(
                      _showMobile
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                )
              : const InputDecoration(),
          validator: validator,
        ),
      );
    }

    return KpCard(
      child: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Gapped(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                KpChip(
                  label: l.subItem,
                  icon: categoryIcon(ItemCat.bag),
                  selected: _isItem,
                  onTap: () => setState(() => _sub = RecSub.item),
                ),
                KpChip(
                  label: _isFound ? l.subPersonFound : l.subPersonLost,
                  icon: personIcon,
                  selected: !_isItem,
                  onTap: () => setState(() => _sub = RecSub.person),
                ),
              ],
            ),
            if (_isItem) ...[
              Labeled(
                label: l.fCat,
                child: CategoryPicker(
                  value: _cat,
                  onChanged: (c) => setState(() => _cat = c!),
                ),
              ),
              AutoGrid(
                minWidth: 170,
                children: [
                  Labeled(
                    label: l.fColor,
                    child: KpDropdown<ItemColor?>(
                      value: _color,
                      items: [
                        (null, l.fColorPick),
                        for (final c in ItemColor.values)
                          (c, l.colorName(c.name)),
                      ],
                      onChanged: (c) => setState(() => _color = c),
                    ),
                  ),
                  text(l.fBrand, _brand, hint: l.fBrandHint),
                ],
              ),
            ] else ...[
              AutoGrid(
                minWidth: 170,
                children: [
                  text(_isFound ? l.fPnameFound : l.fPnameLost, _pname),
                  digits(l.fAge, _age, 3, _validAge),
                  Labeled(
                    label: l.fGender,
                    child: KpDropdown<Gender?>(
                      value: _gender,
                      items: [
                        (null, l.fGenderPick),
                        (Gender.m, l.fGenderM),
                        (Gender.f, l.fGenderF),
                      ],
                      onChanged: (g) => setState(() => _gender = g),
                    ),
                  ),
                  text(l.fClothes, _clothes, hint: l.fClothesHint),
                ],
              ),
              Labeled(
                label: l.fToken,
                child: Gapped(
                  gap: 10,
                  children: [
                    TextField(
                      controller: _token,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(hintText: l.fTokenHint),
                    ),
                    // The lookup shows the child's name, so it is staff only.
                    if (!_isPublic) ...[
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              setState(() => _checkedToken = _token.text);
                              _applyBandPrefill(_token.text);
                            },
                            child: Text(l.check),
                          ),
                          OutlinedButton.icon(
                            onPressed: _scanToken,
                            icon: const Icon(Icons.qr_code_scanner),
                            label: Text(l.scan),
                          ),
                        ],
                      ),
                      if (_checkedToken != null) BandInfo(_checkedToken!),
                    ],
                  ],
                ),
              ),
            ],
            AutoGrid(
              minWidth: 320,
              children: [
                text(
                  _isFound ? l.fDescFound : l.fDescLost,
                  _desc,
                  hint: _isFound ? l.fDescFoundHint : l.fDescLostHint,
                  lines: 2,
                  validator: _required,
                ),
                if (_isFound && _isItem)
                  text(l.fSecret, _secret, hint: l.fSecretHint, lines: 2),
              ],
            ),
            AutoGrid(
              minWidth: 170,
              children: [
                Labeled(
                  label: _isFound ? l.fPlaceFound : l.fPlaceLost,
                  child: KpDropdown<String>(
                    value: _place,
                    items: [
                      for (final k in labels.kendras.all)
                        (k.id, labels.kendra(k.id)),
                    ],
                    onChanged: (p) => setState(() => _place = p),
                  ),
                ),
                Labeled(
                  label: _isFound ? l.fTimeFound : l.fTimeLost,
                  child: InkWell(
                    onTap: _pickTime,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        suffixIcon: Icon(Icons.schedule),
                      ),
                      child: Text(labels.time(_time)),
                    ),
                  ),
                ),
                text(
                  _isFound ? l.fNameFound : l.fNameLost,
                  _name,
                  validator: _isFound ? null : _required,
                ),
                digits(
                  _isFound ? l.fMobileFound : l.fMobileLost,
                  _mobile,
                  10,
                  _validMobile,
                ),
              ],
            ),
            Labeled(
              label: l.fPhoto,
              child: Gapped(
                gap: 6,
                children: [
                  if (_isItem && _cat == ItemCat.docs)
                    Text(
                      l.fPhotoDocsNote,
                      style: context.text.labelMedium!.copyWith(
                        color: context.kp.red,
                      ),
                    ),
                  PhotoField(
                    photo: _photo,
                    onChanged: (p) => setState(() => _photo = p),
                  ),
                ],
              ),
            ),
            SaffronButton(
              label: _isFound ? l.submitFound : l.submitLost,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
