import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_scope.dart';
import '../core/app_store.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/resident_deletion.dart';
import '../core/staff_auth.dart';
import '../core/staff_directory.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'staff_access.dart';

/// S-12: a resident's details, life story and consent (PRD 4).
///
/// The coordinator can edit. Caregivers see the same details without any
/// controls (PROF-8). Who may edit comes from the signed-in account, not from
/// the screen that opened this one (GTAI-11); only a coordinator may add a
/// resident or delete one (PRD 9).
class ResidentProfileScreen extends StatelessWidget {
  const ResidentProfileScreen({super.key, this.residentId});

  /// Null when adding a new resident.
  final String? residentId;

  @override
  Widget build(BuildContext context) {
    final id = residentId;
    final scope = AppScope.of(context);
    final resident = id == null ? null : scope.store.residentById(id);
    final role = scope.auth.current?.role;
    return StaffOnly(
      allowed: id == null ? const {StaffRole.coordinator} : StaffOnly.anyRole,
      child: role != null && role.canEditProfiles
          // Just deleted: nothing to show while the screen closes.
          ? id != null && resident == null
                ? const Scaffold()
                : _ProfileForm(original: resident)
          : resident == null
          ? const Scaffold()
          : _ProfileView(resident: resident),
    );
  }
}

String _consentText(AppLocalizations texts, Consent? consent) {
  final withdrawnAt = consent?.withdrawnAt;
  if (consent == null) return texts.consentMissing;
  if (withdrawnAt == null) return texts.consentValid;
  return texts.consentWithdrawn(IsraelTime.dateAndTime(withdrawnAt));
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.resident});

  final Resident resident;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final consent = resident.consent;
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.softInk),
          ),
          Text(
            value.isEmpty ? texts.notFilled : value,
            style: const TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(resident.fullName)),
      body: _Page(
        children: [
          _Section(texts.basicDetails, [
            row(texts.preferredName, resident.preferredName),
            row(texts.room, resident.room),
            row(
              texts.addressForm,
              resident.addressForm == AddressForm.feminine
                  ? texts.feminine
                  : texts.masculine,
            ),
            row(
              texts.language,
              resident.language == ResidentLanguage.hebrew
                  ? texts.hebrew
                  : texts.arabic,
            ),
            row(texts.birthYear, resident.birthYear?.toString() ?? ''),
          ]),
          _Section(texts.lifeStory, [
            row(texts.placeOfOrigin, resident.placeOfOrigin),
            row(texts.occupation, resident.occupation),
            row(texts.hobbies, resident.hobbies.join(', ')),
            row(texts.favoriteTopics, resident.favoriteTopics.join(', ')),
            row(texts.topicsToAvoid, resident.topicsToAvoid.join(', ')),
          ]),
          _Section(texts.family, [
            if (resident.family.isEmpty) Text(texts.notFilled),
            for (final member in resident.family)
              row(
                member.relationship,
                '${member.name} · '
                '${member.isLiving ? texts.isLiving : texts.notLiving}',
              ),
          ]),
          _Section(texts.consent, [
            Text(
              _consentText(texts, consent),
              style: const TextStyle(fontSize: 18),
            ),
            if (consent != null) ...[
              row(texts.signedBy, consent.signedBy),
              row(texts.signerRelationship, consent.relationship),
              row(texts.signedOn, IsraelTime.calendarDate(consent.signedOn)),
              row(texts.recordedBy, consent.recordedBy),
            ],
          ]),
        ],
      ),
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.original});

  final Resident? original;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _FamilyFields {
  _FamilyFields([FamilyMember? member])
    : name = TextEditingController(text: member?.name),
      relationship = TextEditingController(text: member?.relationship),
      isLiving = member?.isLiving ?? true;

  final TextEditingController name;
  final TextEditingController relationship;
  bool isLiving;

  void dispose() {
    name.dispose();
    relationship.dispose();
  }
}

class _ProfileFormState extends State<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final String _id = widget.original?.id ?? newId();
  late final _firstName = _controller(widget.original?.firstName);
  late final _lastName = _controller(widget.original?.lastName);
  late final _preferredName = _controller(widget.original?.preferredName);
  late final _room = _controller(widget.original?.room);
  late final _birthYear = _controller(widget.original?.birthYear?.toString());
  late final _placeOfOrigin = _controller(widget.original?.placeOfOrigin);
  late final _occupation = _controller(widget.original?.occupation);
  late final _hobbies = _controller(widget.original?.hobbies.join(', '));
  late final _favoriteTopics = _controller(
    widget.original?.favoriteTopics.join(', '),
  );
  late final _topicsToAvoid = _controller(
    widget.original?.topicsToAvoid.join(', '),
  );
  final _signedBy = TextEditingController();
  final _signerRelationship = TextEditingController();
  final _recordedBy = TextEditingController();
  final _controllers = <TextEditingController>[];

  late AddressForm? _addressForm = widget.original?.addressForm;
  late ResidentLanguage? _language = widget.original?.language;
  late final List<_FamilyFields> _family = [
    for (final member in widget.original?.family ?? const <FamilyMember>[])
      _FamilyFields(member),
  ];

  /// Consent already saved, which may have been withdrawn.
  late Consent? _consent = widget.original?.consent;

  /// Whether a newly signed form is being recorded.
  bool _recordingConsent = false;
  DateTime? _signedOn;

  late String _savedState;
  bool _saving = false;

  TextEditingController _controller(String? text) {
    final controller = TextEditingController(text: text);
    _controllers.add(controller);
    return controller;
  }

  @override
  void initState() {
    super.initState();
    _savedState = _state;
  }

  @override
  void dispose() {
    for (final controller in [
      ..._controllers,
      _signedBy,
      _signerRelationship,
      _recordedBy,
    ]) {
      controller.dispose();
    }
    for (final member in _family) {
      member.dispose();
    }
    super.dispose();
  }

  /// Everything on the form as text, to notice unsaved changes (PROF-11).
  String get _state => jsonEncode([
    _firstName.text,
    _lastName.text,
    _preferredName.text,
    _room.text,
    _birthYear.text,
    _placeOfOrigin.text,
    _occupation.text,
    _hobbies.text,
    _favoriteTopics.text,
    _topicsToAvoid.text,
    _addressForm?.name,
    _language?.name,
    for (final member in _family) ...[
      member.name.text,
      member.relationship.text,
      member.isLiving,
    ],
    _recordingConsent,
    _signedBy.text,
    _signerRelationship.text,
    _recordedBy.text,
    _signedOn?.toIso8601String(),
  ]);

  static List<String> _items(TextEditingController controller) => [
    for (final item in controller.text.split(RegExp('[,،\n]')))
      if (item.trim().isNotEmpty) item.trim(),
  ];

  Resident _draft() => Resident(
    id: _id,
    firstName: _firstName.text.trim(),
    lastName: _lastName.text.trim(),
    preferredName: _preferredName.text.trim(),
    addressForm: _addressForm!,
    language: _language!,
    room: _room.text.trim(),
    birthYear: int.tryParse(_birthYear.text),
    placeOfOrigin: _placeOfOrigin.text.trim(),
    occupation: _occupation.text.trim(),
    hobbies: _items(_hobbies),
    favoriteTopics: _items(_favoriteTopics),
    topicsToAvoid: _items(_topicsToAvoid),
    family: [
      for (final member in _family)
        FamilyMember(
          name: member.name.text.trim(),
          relationship: member.relationship.text.trim(),
          isLiving: member.isLiving,
        ),
    ],
    consent: _recordingConsent
        ? Consent(
            signedBy: _signedBy.text.trim(),
            relationship: _signerRelationship.text.trim(),
            signedOn: _signedOn!,
            recordedBy: _recordedBy.text.trim(),
          )
        : _consent,
  );

  void _show(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    final texts = AppLocalizations.of(context);
    final store = AppScope.read(context).store;
    if (_saving) return;
    if (!_form.currentState!.validate()) return _show(texts.fixErrors);
    setState(() => _saving = true);
    try {
      await store.saveResident(_draft());
      _savedState = _state;
      if (!mounted) return;
      _show(texts.saved);
      Navigator.of(context).pop();
    } on Object catch (error) {
      // The form stays open with everything that was typed.
      debugPrint('Profile not saved: ${error.runtimeType}');
      if (mounted) _show(texts.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _withdrawConsent() async {
    final texts = AppLocalizations.of(context);
    final store = AppScope.read(context).store;
    final confirmed = await _confirm(
      texts.withdrawQuestion,
      texts.withdrawConsent,
    );
    if (!confirmed) return;
    try {
      await store.withdrawConsent(_id);
      if (!mounted) return;
      setState(() => _consent = store.residentById(_id)?.consent);
    } on Object catch (error) {
      debugPrint('Consent not withdrawn: ${error.runtimeType}');
      if (mounted) _show(texts.saveFailed);
    }
  }

  /// Deletes everything about the resident after a question (FR-27, DEL-1).
  Future<void> _delete() async {
    final texts = AppLocalizations.of(context);
    final scope = AppScope.read(context);
    final by = scope.auth.current;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(texts.deleteResidentQuestion(widget.original!.fullName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(texts.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.help),
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.deleteForever),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || by == null) return;
    // The form goes away as soon as the resident does, so these are kept.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await deleteResident(
        store: scope.store,
        alerts: scope.alerts,
        staff: scope.staff,
        by: by,
        residentId: _id,
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texts.residentDeleted)));
      navigator.pop();
    } on StaffNotAllowedException {
      if (mounted) _show(texts.deleteNotAllowed);
    } on Object catch (error) {
      // Whatever was deleted stays deleted; trying again finishes the job.
      debugPrint('Resident not deleted: ${error.runtimeType}');
      if (mounted) _show(texts.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _confirm(String question, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(question),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _leave() async {
    final texts = AppLocalizations.of(context);
    if (_state == _savedState ||
        await _confirm(texts.unsavedQuestion, texts.leave)) {
      _savedState = _state;
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final today = IsraelTime.from(AppScope.of(context).store.now());
    final consent = _consent;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.original == null ? texts.newResident : texts.residentProfile,
          ),
        ),
        body: Form(
          key: _form,
          child: _Page(
            children: [
              _Section(texts.basicDetails, [
                _text(
                  _firstName,
                  texts.firstName,
                  required: true,
                  max: Resident.maxNameLength,
                ),
                _text(
                  _lastName,
                  texts.lastName,
                  required: true,
                  max: Resident.maxNameLength,
                ),
                _text(
                  _preferredName,
                  texts.preferredName,
                  max: Resident.maxNameLength,
                ),
                _text(
                  _room,
                  texts.room,
                  required: true,
                  max: Resident.maxRoomLength,
                ),
                _choice<AddressForm>(
                  label: texts.addressForm,
                  value: _addressForm,
                  options: {
                    AddressForm.feminine: texts.feminine,
                    AddressForm.masculine: texts.masculine,
                  },
                  onChanged: (value) => _addressForm = value,
                ),
                _choice<ResidentLanguage>(
                  label: texts.language,
                  value: _language,
                  options: {
                    ResidentLanguage.hebrew: texts.hebrew,
                    ResidentLanguage.arabic: texts.arabic,
                  },
                  onChanged: (value) => _language = value,
                ),
                _text(
                  _birthYear,
                  texts.birthYear,
                  max: 4,
                  digitsOnly: true,
                  check: (text) {
                    final year = int.tryParse(text);
                    final valid =
                        text.isEmpty ||
                        (year != null &&
                            year >= Resident.minBirthYear &&
                            year <= today.year);
                    return valid ? null : texts.invalidYear(today.year);
                  },
                ),
              ]),
              _Section(texts.lifeStory, [
                _text(
                  _placeOfOrigin,
                  texts.placeOfOrigin,
                  max: Resident.maxDetailLength,
                ),
                _text(
                  _occupation,
                  texts.occupation,
                  max: Resident.maxDetailLength,
                ),
                _list(_hobbies, texts.hobbies),
                _list(_favoriteTopics, texts.favoriteTopics),
                _list(_topicsToAvoid, texts.topicsToAvoid),
              ]),
              _Section(texts.family, [
                for (final member in _family) _familyMember(member),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _family.add(_FamilyFields())),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(texts.addFamilyMember),
                ),
              ]),
              _Section(texts.consent, [
                Text(
                  _consentText(texts, consent),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (consent != null && consent.isValid) ...[
                  Text(
                    '${consent.signedBy} · ${consent.relationship} · '
                    '${IsraelTime.calendarDate(consent.signedOn)} · '
                    '${texts.recordedBy}: ${consent.recordedBy}',
                  ),
                  OutlinedButton(
                    onPressed: _withdrawConsent,
                    child: Text(texts.withdrawConsent),
                  ),
                ] else ...[
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(texts.consentFormOnFile),
                    value: _recordingConsent,
                    onChanged: (value) =>
                        setState(() => _recordingConsent = value!),
                  ),
                  if (_recordingConsent) ...[
                    _text(
                      _signedBy,
                      texts.signedBy,
                      required: true,
                      max: Resident.maxDetailLength,
                    ),
                    _text(
                      _signerRelationship,
                      texts.signerRelationship,
                      required: true,
                      max: Resident.maxDetailLength,
                    ),
                    _signedOnField(today),
                    _text(
                      _recordedBy,
                      texts.recordedBy,
                      required: true,
                      max: Resident.maxDetailLength,
                    ),
                  ],
                ],
              ]),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(texts.save),
              ),
              if (widget.original != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.help,
                    side: const BorderSide(color: AppColors.help),
                  ),
                  onPressed: _saving ? null : _delete,
                  icon: const Icon(Icons.delete_forever_rounded),
                  label: Text(texts.deleteResident),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool digitsOnly = false,
    int? max,
    String? helper,
    String? Function(String text)? check,
  }) => TextFormField(
    controller: controller,
    maxLength: max,
    keyboardType: digitsOnly ? TextInputType.number : null,
    inputFormatters: [if (digitsOnly) FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      labelText: required ? '$label *' : label,
      helperText: helper,
      counterText: '',
    ),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (required && text.isEmpty) {
        return AppLocalizations.of(context).requiredField;
      }
      return check?.call(text);
    },
  );

  Widget _list(TextEditingController controller, String label) {
    final texts = AppLocalizations.of(context);
    return _text(
      controller,
      label,
      helper: texts.separateWithCommas,
      check: (_) => _items(controller).length > Resident.maxListItems
          ? texts.tooManyItems
          : null,
    );
  }

  Widget _choice<T extends Object>({
    required String label,
    required T? value,
    required Map<T, String> options,
    required ValueChanged<T> onChanged,
  }) => FormField<T>(
    initialValue: value,
    validator: (value) =>
        value == null ? AppLocalizations.of(context).requiredField : null,
    builder: (field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text('$label *'),
        SegmentedButton<T>(
          emptySelectionAllowed: true,
          segments: [
            for (final MapEntry(:key, :value) in options.entries)
              ButtonSegment(value: key, label: Text(value)),
          ],
          selected: {?field.value},
          onSelectionChanged: (choice) {
            if (choice.isEmpty) return;
            onChanged(choice.single);
            field.didChange(choice.single);
          },
        ),
        if (field.errorText case final error?)
          Text(
            error,
            style: const TextStyle(fontSize: 13, color: AppColors.help),
          ),
      ],
    ),
  );

  Widget _familyMember(_FamilyFields member) {
    final texts = AppLocalizations.of(context);
    return Card(
      key: ObjectKey(member),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 10,
          children: [
            _text(
              member.name,
              texts.familyName,
              required: true,
              max: Resident.maxNameLength,
            ),
            _text(
              member.relationship,
              texts.relationship,
              required: true,
              max: Resident.maxNameLength,
            ),
            Row(
              children: [
                Expanded(
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      member.isLiving ? texts.isLiving : texts.notLiving,
                    ),
                    value: member.isLiving,
                    onChanged: (value) =>
                        setState(() => member.isLiving = value),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _family.remove(member)),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(texts.remove),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _signedOnField(DateTime today) {
    final texts = AppLocalizations.of(context);
    return FormField<DateTime>(
      initialValue: _signedOn,
      validator: (value) => value == null ? texts.requiredField : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          OutlinedButton.icon(
            onPressed: () async {
              final lastDate = DateTime(today.year, today.month, today.day);
              final date = await showDatePicker(
                context: context,
                initialDate: field.value ?? lastDate,
                firstDate: DateTime(2020),
                lastDate: lastDate,
              );
              if (date == null) return;
              _signedOn = date;
              field.didChange(date);
            },
            icon: const Icon(Icons.calendar_today_rounded),
            label: Text(switch (field.value) {
              null => '${texts.signedOn} *',
              final date =>
                '${texts.signedOn}: ${IsraelTime.calendarDate(date)}',
            }),
          ),
          if (field.errorText case final error?)
            Text(
              error,
              style: const TextStyle(fontSize: 13, color: AppColors.help),
            ),
        ],
      ),
    );
  }
}

/// A scrolling page that keeps every field in memory, so that checking the form
/// also covers fields that are out of sight.
class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 40),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: children,
        ),
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          ...children,
        ],
      ),
    ),
  );
}
