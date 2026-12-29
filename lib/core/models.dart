/// The data shared by all features (see docs/prd/README.md, "Data").
library;

/// Hebrew and Arabic sentences differ by the gender of the person addressed.
enum AddressForm { feminine, masculine }

enum ResidentLanguage {
  hebrew('he'),
  arabic('ar');

  const ResidentLanguage(this.code);

  final String code;
}

enum Topic { past, interests, listening, free }

enum EndReason { goodbye, silence, distress, error }

/// In order of urgency: the staff board lists distress first (BOARD-1).
enum AlertType { distress, button, setup }

enum AlertStatus { pending, sent, acknowledged, handled }

class Consent {
  const Consent({
    required this.signedBy,
    required this.relationship,
    required this.signedOn,
    required this.recordedBy,
    this.withdrawnAt,
  });

  factory Consent.fromJson(Map<String, dynamic> json) => Consent(
    signedBy: json['signedBy'] as String,
    relationship: json['relationship'] as String,
    signedOn: DateTime.parse(json['signedOn'] as String),
    recordedBy: json['recordedBy'] as String,
    withdrawnAt: _date(json['withdrawnAt']),
  );

  final String signedBy;
  final String relationship;

  /// A calendar date, not a moment in time.
  final DateTime signedOn;
  final String recordedBy;
  final DateTime? withdrawnAt;

  bool get isValid => withdrawnAt == null;

  Consent withdrawn(DateTime at) => Consent(
    signedBy: signedBy,
    relationship: relationship,
    signedOn: signedOn,
    recordedBy: recordedBy,
    withdrawnAt: at.toUtc(),
  );

  Map<String, dynamic> toJson() => {
    'signedBy': signedBy,
    'relationship': relationship,
    'signedOn': signedOn.toIso8601String(),
    'recordedBy': recordedBy,
    'withdrawnAt': withdrawnAt?.toIso8601String(),
  };
}

class FamilyMember {
  const FamilyMember({
    required this.name,
    required this.relationship,
    required this.isLiving,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
    name: json['name'] as String,
    relationship: json['relationship'] as String,
    isLiving: json['isLiving'] as bool,
  );

  final String name;
  final String relationship;
  final bool isLiving;

  Map<String, dynamic> toJson() => {
    'name': name,
    'relationship': relationship,
    'isLiving': isLiving,
  };
}

class Resident {
  const Resident({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.addressForm,
    required this.language,
    required this.room,
    this.preferredName = '',
    this.birthYear,
    this.placeOfOrigin = '',
    this.occupation = '',
    this.hobbies = const [],
    this.favoriteTopics = const [],
    this.topicsToAvoid = const [],
    this.family = const [],
    this.consent,
  });

  factory Resident.fromJson(Map<String, dynamic> json) => Resident(
    id: json['id'] as String,
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String,
    preferredName: json['preferredName'] as String,
    addressForm: AddressForm.values.byName(json['addressForm'] as String),
    language: ResidentLanguage.values.byName(json['language'] as String),
    room: json['room'] as String,
    birthYear: json['birthYear'] as int?,
    placeOfOrigin: json['placeOfOrigin'] as String,
    occupation: json['occupation'] as String,
    hobbies: List<String>.from(json['hobbies'] as List),
    favoriteTopics: List<String>.from(json['favoriteTopics'] as List),
    topicsToAvoid: List<String>.from(json['topicsToAvoid'] as List),
    family: [
      for (final member in json['family'] as List)
        FamilyMember.fromJson(member as Map<String, dynamic>),
    ],
    consent: json['consent'] == null
        ? null
        : Consent.fromJson(json['consent'] as Map<String, dynamic>),
  );

  static const maxNameLength = 40;
  static const maxRoomLength = 10;
  static const maxDetailLength = 60;
  static const maxListItems = 10;
  static const minBirthYear = 1900;

  final String id;
  final String firstName;
  final String lastName;
  final String preferredName;
  final AddressForm addressForm;
  final ResidentLanguage language;
  final String room;
  final int? birthYear;
  final String placeOfOrigin;
  final String occupation;
  final List<String> hobbies;
  final List<String> favoriteTopics;
  final List<String> topicsToAvoid;
  final List<FamilyMember> family;
  final Consent? consent;

  String get fullName => '$firstName $lastName';

  /// What the companion calls the resident (PROF-4).
  String get nameToUse => preferredName.isEmpty ? firstName : preferredName;

  bool get hasValidConsent => consent?.isValid ?? false;

  /// Whether the profile follows the rules in PRD 4 (PROF-2). The form explains
  /// each problem; this is the final check before saving.
  bool isValid({required DateTime today}) {
    bool filled(String text, int max) =>
        text.trim().isNotEmpty && text.length <= max;
    final year = birthYear;
    final signed = consent;
    return filled(firstName, maxNameLength) &&
        filled(lastName, maxNameLength) &&
        filled(room, maxRoomLength) &&
        preferredName.length <= maxNameLength &&
        placeOfOrigin.length <= maxDetailLength &&
        occupation.length <= maxDetailLength &&
        (year == null || (year >= minBirthYear && year <= today.year)) &&
        [
          hobbies,
          favoriteTopics,
          topicsToAvoid,
        ].every((list) => list.length <= maxListItems) &&
        (signed == null ||
            (signed.signedBy.trim().isNotEmpty &&
                signed.relationship.trim().isNotEmpty &&
                signed.recordedBy.trim().isNotEmpty &&
                !_dateOnly(signed.signedOn).isAfter(_dateOnly(today))));
  }

  Resident withConsent(Consent? consent) =>
      Resident.fromJson({...toJson(), 'consent': consent?.toJson()});

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'preferredName': preferredName,
    'addressForm': addressForm.name,
    'language': language.name,
    'room': room,
    'birthYear': birthYear,
    'placeOfOrigin': placeOfOrigin,
    'occupation': occupation,
    'hobbies': hobbies,
    'favoriteTopics': favoriteTopics,
    'topicsToAvoid': topicsToAvoid,
    'family': [for (final member in family) member.toJson()],
    'consent': consent?.toJson(),
  };
}

class Conversation {
  const Conversation({
    required this.id,
    required this.residentId,
    required this.topic,
    required this.startedAt,
    this.endedAt,
    this.endReason,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    id: json['id'] as String,
    residentId: json['residentId'] as String,
    topic: Topic.values.byName(json['topic'] as String),
    startedAt: DateTime.parse(json['startedAt'] as String),
    endedAt: _date(json['endedAt']),
    endReason: json['endReason'] == null
        ? null
        : EndReason.values.byName(json['endReason'] as String),
  );

  final String id;
  final String residentId;
  final Topic topic;
  final DateTime startedAt;
  final DateTime? endedAt;
  final EndReason? endReason;

  Conversation ended(DateTime at, EndReason reason) => Conversation(
    id: id,
    residentId: residentId,
    topic: topic,
    startedAt: startedAt,
    endedAt: at.toUtc(),
    endReason: reason,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'residentId': residentId,
    'topic': topic.name,
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt?.toIso8601String(),
    'endReason': endReason?.name,
  };
}

class Alert {
  const Alert({
    required this.id,
    required this.residentId,
    required this.type,
    required this.status,
    required this.createdAt,
    this.quote,
    this.acknowledgedAt,
    this.handledAt,
  });

  factory Alert.fromJson(Map<String, dynamic> json) => Alert(
    id: json['id'] as String,
    residentId: json['residentId'] as String,
    type: AlertType.values.byName(json['type'] as String),
    status: AlertStatus.values.byName(json['status'] as String),
    quote: json['quote'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    acknowledgedAt: _date(json['acknowledgedAt']),
    handledAt: _date(json['handledAt']),
  );

  final String id;
  final String residentId;
  final AlertType type;
  final AlertStatus status;

  /// The sentence that caused a distress alert. Nothing else a resident says is
  /// ever saved.
  final String? quote;
  final DateTime createdAt;
  final DateTime? acknowledgedAt;
  final DateTime? handledAt;

  bool get isOpen => status != AlertStatus.handled;
  bool get isHelpCall => type != AlertType.setup;

  Alert copyWith({
    AlertType? type,
    AlertStatus? status,
    String? quote,
    DateTime? acknowledgedAt,
    DateTime? handledAt,
  }) => Alert(
    id: id,
    residentId: residentId,
    type: type ?? this.type,
    status: status ?? this.status,
    quote: quote ?? this.quote,
    createdAt: createdAt,
    acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
    handledAt: handledAt ?? this.handledAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'residentId': residentId,
    'type': type.name,
    'status': status.name,
    'quote': quote,
    'createdAt': createdAt.toIso8601String(),
    'acknowledgedAt': acknowledgedAt?.toIso8601String(),
    'handledAt': handledAt?.toIso8601String(),
  };
}

/// One line of the AuditLog (main PRD, NFR-4, FR-27): who did what, on which
/// record, and when.
///
/// It keeps ids only. A deleted resident's name, room and story are not kept
/// here, so nothing identifying survives the deletion (PRD 9).
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.action,
    required this.residentId,
    required this.byUserId,
    required this.byName,
    required this.at,
  });

  factory AuditEntry.fromJson(Map<String, dynamic> json) => AuditEntry(
    id: json['id'] as String,
    action: AuditAction.values.byName(json['action'] as String),
    residentId: json['residentId'] as String,
    byUserId: json['byUserId'] as String,
    byName: json['byName'] as String,
    at: DateTime.parse(json['at'] as String),
  );

  final String id;
  final AuditAction action;
  final String residentId;

  /// The staff user who did it, and their name at the time, so the record
  /// stays readable after that user is removed.
  final String byUserId;
  final String byName;

  /// UTC.
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'id': id,
    'action': action.name,
    'residentId': residentId,
    'byUserId': byUserId,
    'byName': byName,
    'at': at.toIso8601String(),
  };
}

enum AuditAction { residentDeleted }

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
