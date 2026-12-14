// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'שיחה טובה';

  @override
  String get demo => 'הדגמה';

  @override
  String get demoNotice => 'גרסת הדגמה. יש להזין פרטים בדויים בלבד.';

  @override
  String get startResident => 'המכשיר של הדייר';

  @override
  String get startStaff => 'צוות';

  @override
  String get startCoordinator => 'רכז';

  @override
  String get resetData => 'איפוס נתוני ההדגמה';

  @override
  String get resetQuestion => 'לאפס את הנתונים? כל השינויים יימחקו.';

  @override
  String get resetDone => 'הנתונים אופסו';

  @override
  String get cancel => 'ביטול';

  @override
  String get chooseResident => 'בחירת דייר';

  @override
  String roomNumber(String room) {
    return 'חדר $room';
  }

  @override
  String greetingMorning(String name) {
    return 'בוקר טוב, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'צהריים טובים, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'ערב טוב, $name';
  }

  @override
  String greetingNight(String name) {
    return 'שלום, $name';
  }

  @override
  String get topicPast => 'מסע אל העבר';

  @override
  String get topicInterests => 'תחומי עניין';

  @override
  String get topicListening => 'אוזן קשבת';

  @override
  String get topicFree => 'שיחה חופשית';

  @override
  String get callCaregiver => 'קריאה למטפל';

  @override
  String get volumeUp => 'הגברה';

  @override
  String get volumeDown => 'הנמכה';

  @override
  String volumeLevel(int step) {
    return 'עוצמה $step מתוך 5';
  }

  @override
  String get companionNotReady =>
      'השיחות עדיין לא מוכנות. אפשר לבקש עזרה ממטפל.';

  @override
  String alertPendingResident(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine':
          'הקריאה עדיין לא נשלחה. לחצי בבקשה על כפתור הקריאה שליד המיטה.',
      'other': 'הקריאה עדיין לא נשלחה. לחץ בבקשה על כפתור הקריאה שליד המיטה.',
    });
    return '$_temp0';
  }

  @override
  String get alertSentResident => 'הקריאה שלך נמצאת ברשימה של הצוות.';

  @override
  String alertAcknowledgedResident(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'מטפל בדרך אלייך.',
      'other': 'מטפל בדרך אליך.',
    });
    return '$_temp0';
  }

  @override
  String get alertHandledResident => 'הקריאה טופלה.';

  @override
  String get back => 'חזרה';

  @override
  String get staffBoard => 'לוח הצוות';

  @override
  String get coordinatorBoard => 'לוח הרכז';

  @override
  String get profilesAndConsent => 'פרופילים והסכמות';

  @override
  String get countNoConsent => 'ללא הסכמה';

  @override
  String get countNotToday => 'לא שוחחו היום';

  @override
  String get openAlerts => 'קריאות פתוחות';

  @override
  String get noOpenAlerts => 'אין קריאות פתוחות';

  @override
  String get alertDistress => 'מצוקה';

  @override
  String get alertButton => 'קריאה בכפתור';

  @override
  String get alertSetup => 'המיקרופון לא פועל';

  @override
  String get statusSent => 'ממתינה למענה';

  @override
  String get statusAcknowledged => 'מטפל בדרך';

  @override
  String get statusHandled => 'טופלה';

  @override
  String get onMyWay => 'בדרך';

  @override
  String get handledAction => 'טופל';

  @override
  String get handledAlerts => 'קריאות שטופלו';

  @override
  String get noHandledAlerts => 'עדיין לא טופלו קריאות';

  @override
  String handledAt(String time) {
    return 'טופלה: $time';
  }

  @override
  String get residents => 'דיירים';

  @override
  String get noResidents => 'עדיין אין דיירים';

  @override
  String get addResident => 'הוספת דייר';

  @override
  String get sortLabel => 'מיון';

  @override
  String get sortLastConversation => 'לפי שיחה אחרונה';

  @override
  String get sortName => 'לפי שם';

  @override
  String lastConversation(String time) {
    return 'שיחה אחרונה: $time';
  }

  @override
  String todayAt(String time) {
    return 'היום, $time';
  }

  @override
  String get neverTalked => 'עדיין לא שוחח';

  @override
  String get notToday => 'לא שוחח היום';

  @override
  String get noConsent => 'אין הסכמה';

  @override
  String get residentProfile => 'פרופיל דייר';

  @override
  String get newResident => 'דייר חדש';

  @override
  String get basicDetails => 'פרטים בסיסיים';

  @override
  String get firstName => 'שם פרטי';

  @override
  String get lastName => 'שם משפחה';

  @override
  String get preferredName => 'איך לפנות (אם שונה מהשם הפרטי)';

  @override
  String get room => 'חדר';

  @override
  String get birthYear => 'שנת לידה';

  @override
  String get addressForm => 'לשון פנייה';

  @override
  String get feminine => 'נקבה';

  @override
  String get masculine => 'זכר';

  @override
  String get language => 'שפה';

  @override
  String get hebrew => 'עברית';

  @override
  String get arabic => 'ערבית';

  @override
  String get lifeStory => 'סיפור חיים';

  @override
  String get placeOfOrigin => 'מקום מוצא';

  @override
  String get occupation => 'עיסוק';

  @override
  String get hobbies => 'תחביבים';

  @override
  String get favoriteTopics => 'נושאים אהובים';

  @override
  String get topicsToAvoid => 'נושאים שלא לדבר עליהם';

  @override
  String get separateWithCommas => 'להפריד בפסיקים, עד 10';

  @override
  String get family => 'משפחה';

  @override
  String get addFamilyMember => 'הוספת בן משפחה';

  @override
  String get familyName => 'שם';

  @override
  String get relationship => 'קרבה';

  @override
  String get isLiving => 'בחיים';

  @override
  String get notLiving => 'לא בחיים';

  @override
  String get remove => 'הסרה';

  @override
  String get consent => 'הסכמה';

  @override
  String get consentValid => 'יש הסכמה מתועדת';

  @override
  String get consentMissing => 'אין הסכמה. אי אפשר להתחיל שיחה.';

  @override
  String consentWithdrawn(String date) {
    return 'ההסכמה בוטלה ב־$date. אי אפשר להתחיל שיחה.';
  }

  @override
  String get consentFormOnFile => 'יש טופס הסכמה חתום';

  @override
  String get signedBy => 'מי חתם';

  @override
  String get signerRelationship => 'הקשר לדייר';

  @override
  String get signedOn => 'תאריך חתימה';

  @override
  String get recordedBy => 'מי תיעד';

  @override
  String get withdrawConsent => 'ביטול ההסכמה';

  @override
  String get withdrawQuestion =>
      'לבטל את ההסכמה? לא יהיה אפשר להתחיל שיחות חדשות.';

  @override
  String get save => 'שמירה';

  @override
  String get saved => 'נשמר';

  @override
  String get saveFailed => 'השמירה נכשלה. הפרטים עדיין כאן, אפשר לנסות שוב.';

  @override
  String get fixErrors => 'יש לתקן את השדות המסומנים';

  @override
  String get requiredField => 'שדה חובה';

  @override
  String invalidYear(int year) {
    return 'שנה בין 1900 ל־$year';
  }

  @override
  String get tooManyItems => 'עד 10 פריטים';

  @override
  String get unsavedQuestion => 'יש שינויים שלא נשמרו. לצאת בלי לשמור?';

  @override
  String get leave => 'יציאה בלי לשמור';

  @override
  String get notFilled => 'לא מולא';
}
