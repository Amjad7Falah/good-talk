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
  String get staffSignIn => 'כניסת צוות';

  @override
  String get email => 'אימייל';

  @override
  String get password => 'סיסמה';

  @override
  String get signIn => 'כניסה';

  @override
  String get signOut => 'יציאה';

  @override
  String get staffUsers => 'משתמשי צוות';

  @override
  String get addStaffUser => 'הוספת איש צוות';

  @override
  String get staffName => 'שם';

  @override
  String get role => 'תפקיד';

  @override
  String get roleCaregiver => 'מטפל/ת';

  @override
  String get roleCoordinator => 'רכז/ת';

  @override
  String get firstPassword => 'סיסמה ראשונה';

  @override
  String get passwordRule => 'לפחות 8 תווים';

  @override
  String get emailTaken => 'כבר יש משתמש עם האימייל הזה';

  @override
  String get yourAccount => 'החשבון שלך';

  @override
  String get removeUser => 'הסרה';

  @override
  String removeUserQuestion(String name) {
    return 'להסיר את $name? לא תהיה אפשרות להתחבר עם החשבון הזה.';
  }

  @override
  String get userAdded => 'איש הצוות נוסף';

  @override
  String get userRemoved => 'איש הצוות הוסר';

  @override
  String get roleChanged => 'התפקיד עודכן';

  @override
  String get lastCoordinator => 'צריך להישאר לפחות רכז/ת אחד/ת';

  @override
  String get deleteResident => 'מחיקת הדייר';

  @override
  String deleteResidentQuestion(String name) {
    return 'למחוק את כל הנתונים של $name? הפרופיל, ההסכמה, השיחות והקריאות יימחקו. אי אפשר לבטל את המחיקה.';
  }

  @override
  String get deleteForever => 'מחיקה';

  @override
  String get residentDeleted => 'נתוני הדייר נמחקו';

  @override
  String get deletionRecord => 'יומן מחיקות';

  @override
  String get noDeletions => 'עדיין לא נמחקו נתונים';

  @override
  String deletionEntry(String name) {
    return 'נמחקו נתוני דייר על ידי $name';
  }

  @override
  String get deleteNotAllowed => 'רק רכז/ת יכול/ה למחוק דייר';

  @override
  String get invalidEmail => 'כתובת האימייל אינה תקינה';

  @override
  String get wrongCredentials => 'האימייל או הסיסמה שגויים';

  @override
  String get signInFailed => 'לא ניתן להתחבר כרגע. נסו שוב.';

  @override
  String get noAccess => 'אין לך הרשאה למסך הזה';

  @override
  String get demoSignInNotice =>
      'כניסת הדגמה עם חשבונות בדויים בלבד. היא אינה מאובטחת.';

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

  @override
  String get conversationListening => 'הקשבה';

  @override
  String get conversationSpeaking => 'דיבור';

  @override
  String get conversationThinking => 'רגע';

  @override
  String get goodbyeButton => 'להתראות';

  @override
  String get microphoneOff => 'צריך לקרוא למטפל כדי להפעיל את השיחה.';

  @override
  String sayGreetPlace(String name, String detail, String form) {
    return 'שלום $name, שמעתי שהגעת מ$detail. מה אהבת שם?';
  }

  @override
  String sayGreetWork(String name, String detail, String form) {
    return 'שלום $name, שמעתי על העבודה שלך בתור $detail. מה אהבת בה?';
  }

  @override
  String sayGreetHobby(String name, String detail, String form) {
    return 'שלום $name, שמעתי על התחביב שלך, $detail. מה הכי נעים בו?';
  }

  @override
  String sayGreetFavorite(String name, String detail, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'שלום $name, שמעתי שנעים לך לדבר על $detail. מה $_temp0 לספר לי?';
  }

  @override
  String sayOpenPast(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'שלום $name, נעים לי לדבר איתך. איזה זיכרון יפה $_temp0 לספר לי?';
  }

  @override
  String sayOpenInterests(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את אוהבת',
      'other': 'אתה אוהב',
    });
    return 'שלום $name, נעים לי לדבר איתך. מה $_temp0 לעשות?';
  }

  @override
  String sayOpenListening(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את מרגישה',
      'other': 'אתה מרגיש',
    });
    return 'שלום $name, אני כאן בשבילך. איך $_temp0 היום?';
  }

  @override
  String sayOpenFree(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'שלום $name, נעים לי לדבר איתך. על מה $_temp0 לדבר?';
  }

  @override
  String sayGreetHome(String greeting, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return '$greeting, נעים לי לדבר איתך. על מה $_temp0 לדבר היום?';
  }

  @override
  String sayChooseTopic(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    return 'נעים לי לשמוע אותך. נדבר על העבר, על דברים שאהובים $_temp0, או סתם נפטפט?';
  }

  @override
  String sayTopicPlace(String detail, String form) {
    return 'שמעתי שהגעת מ$detail. מה אהבת שם?';
  }

  @override
  String sayTopicWork(String detail, String form) {
    return 'שמעתי על העבודה שלך בתור $detail. מה אהבת בה?';
  }

  @override
  String sayTopicHobby(String detail, String form) {
    return 'שמעתי על התחביב שלך, $detail. מה הכי נעים בו?';
  }

  @override
  String sayTopicFavorite(String detail, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'שמעתי שנעים לך לדבר על $detail. מה $_temp0 לספר לי?';
  }

  @override
  String sayTopicPast(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'נעים לי לשמוע על ימים שעברו. איזה זיכרון יפה $_temp0 לספר לי?';
  }

  @override
  String sayTopicInterests(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'את אוהבת',
      'other': 'אתה אוהב',
    });
    return 'נעים לי לשמוע מה אהוב $_temp0. מה $_temp1 לעשות?';
  }

  @override
  String sayTopicListening(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את מרגישה',
      'other': 'אתה מרגיש',
    });
    return 'אני כאן בשבילך. איך $_temp0 היום?';
  }

  @override
  String sayTopicFree(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'אני כאן בשבילך. מה $_temp0 לספר לי?';
  }

  @override
  String touchToTalk(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'געי בי ונדבר',
      'other': 'גע בי ונדבר',
    });
    return '$_temp0';
  }

  @override
  String saySea1(String form) {
    return 'הים נשמע נפלא. מה אהבת לעשות שם?';
  }

  @override
  String saySea2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את מרגישה',
      'other': 'אתה מרגיש',
    });
    return 'אפשר ממש לדמיין את הגלים. איך $_temp0 ליד הים?';
  }

  @override
  String sayFood1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    return 'זה נשמע טעים. איזה מאכל הכי אהוב $_temp0?';
  }

  @override
  String sayFood2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את זוכרת',
      'other': 'אתה זוכר',
    });
    return 'אוכל טוב מחמם את הלב. אילו ריחות של מטבח $_temp0?';
  }

  @override
  String sayGarden1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    return 'איזה יופי, צמחים ופרחים עושים טוב. איזה פרח הכי אהוב $_temp0?';
  }

  @override
  String sayGarden2(String form) {
    return 'נעים לחשוב על גינה ירוקה. מה היה נעים לך לגדל?';
  }

  @override
  String sayMusic1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    return 'מוזיקה ממלאת את הלב. איזה שיר הכי אהוב $_temp0?';
  }

  @override
  String sayMusic2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'שרה או רוקדת',
      'other': 'שר או רוקד',
    });
    return 'איזה כיף, שירים מחזירים רגעים יפים. מתי היית $_temp0?';
  }

  @override
  String sayWork1(String form) {
    return 'נשמע שהעבודה הייתה חשובה לך. מה הכי אהבת בה?';
  }

  @override
  String sayWork2(String form) {
    return 'יש במה להתגאות. איך נראה יום רגיל בעבודה?';
  }

  @override
  String sayFamily1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'אפשר לשמוע כמה זה קרוב ללב שלך. מה $_temp0 לספר לי עוד?';
  }

  @override
  String sayFamily2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את זוכרת',
      'other': 'אתה זוכר',
    });
    return 'תודה ששיתפת אותי. איזה רגע יפה ביחד $_temp0?';
  }

  @override
  String sayChildhood1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'משחקת',
      'other': 'משחק',
    });
    return 'ימי הילדות מלאים בסיפורים. באילו משחקים היית $_temp0?';
  }

  @override
  String sayChildhood2(String form) {
    return 'נעים לי לשמוע על הימים האלה. איך נראה המקום שבו גדלת?';
  }

  @override
  String sayHome1(String form) {
    return 'הבית הוא מקום מיוחד. מה הכי אהבת בבית שלך?';
  }

  @override
  String sayHome2(String form) {
    return 'אפשר להרגיש כמה המקום הזה יקר לך. איזו פינה שם הייתה הכי נעימה?';
  }

  @override
  String sayPastime1(String form) {
    return 'זה נשמע כמו זמן נעים. איך התחלת עם זה?';
  }

  @override
  String sayPastime2(String form) {
    return 'איזה כיף שיש דברים שעושים טוב. מה הכי נעים בזה?';
  }

  @override
  String sayWeather1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    return 'מזג האוויר משפיע על הלב. איזו עונה הכי אהובה $_temp0?';
  }

  @override
  String sayWeather2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את אוהבת',
      'other': 'אתה אוהב',
    });
    return 'נעים לדבר על זה. מה $_temp0 לעשות ביום יפה?';
  }

  @override
  String saySad1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'תודה שסיפרת לי, אני כאן איתך. $_temp0 לספר לי עוד?';
  }

  @override
  String saySad2(String form) {
    return 'זה באמת לא קל, וטוב לדבר על זה. מה עושה לך קצת טוב?';
  }

  @override
  String sayHappy1(String form) {
    return 'איזה יופי, שמחתי לשמוע. מה עשה לך טוב?';
  }

  @override
  String sayHappy2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'נעים מאוד לשמוע. מה עוד $_temp0 לספר לי?';
  }

  @override
  String sayPast1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את זוכרת',
      'other': 'אתה זוכר',
    });
    return 'איזה סיפור מעניין. מה עוד $_temp0 מהימים האלה?';
  }

  @override
  String sayPast2(String form) {
    return 'תודה ששיתפת אותי בזיכרון הזה. איך הרגשת אז?';
  }

  @override
  String sayPast3(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    return 'נעים לי להקשיב לך. איזה מקום מהעבר הכי אהוב $_temp0?';
  }

  @override
  String sayInterests1(String form) {
    return 'זה מעניין מאוד. מה הכי נעים לך בזה?';
  }

  @override
  String sayInterests2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תספרי',
      'other': 'תספר',
    });
    return 'אפשר ללמוד ממך הרבה. $_temp0 לי עוד קצת?';
  }

  @override
  String sayInterests3(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את אוהבת',
      'other': 'אתה אוהב',
    });
    return 'נעים לי לשמוע. מה עוד $_temp0?';
  }

  @override
  String sayListening1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'אני כאן, איתך. $_temp0 לספר לי עוד?';
  }

  @override
  String sayListening2(String form) {
    return 'תודה ששיתפת אותי. איך זה מרגיש לך עכשיו?';
  }

  @override
  String sayListening3(String form) {
    return 'זה חשוב, וטוב לדבר על זה. מה עוד יש לך על הלב?';
  }

  @override
  String sayFree1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תספרי',
      'other': 'תספר',
    });
    return 'נעים לי לדבר איתך. $_temp0 לי עוד?';
  }

  @override
  String sayFree2(String form) {
    return 'זה נשמע מעניין. מה קרה אחר כך?';
  }

  @override
  String sayFree3(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'תודה שסיפרת לי. על מה עוד $_temp0 לדבר?';
  }

  @override
  String sayProgram(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'אני תוכנת מחשב שנעים לה לדבר איתך. מה $_temp0 לספר לי?';
  }

  @override
  String sayMyName(String form) {
    return 'קוראים לי שיחה טובה. נעים מאוד לדבר איתך.';
  }

  @override
  String sayHello(String form) {
    return 'שלום לך, טוב לשמוע אותך. מה שלומך?';
  }

  @override
  String sayIAmWell(String form) {
    return 'טוב לי לדבר איתך, תודה ששאלת. ומה שלומך?';
  }

  @override
  String sayAskStaff(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'אנשי הצוות ישמחו לענות על זה. בינתיים, מה $_temp0 לספר לי?';
  }

  @override
  String sayWelcome(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'בשמחה רבה. על מה עוד $_temp0 לדבר?';
  }

  @override
  String sayAfterYes(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'נהדר. מה $_temp0 לספר לי?';
  }

  @override
  String sayAfterNo(String form) {
    return 'זה בסדר גמור. אני כאן, ואפשר פשוט לנוח רגע.';
  }

  @override
  String sayUnclear(String form) {
    return 'סליחה, לא שמעתי טוב. אפשר לומר את זה שוב?';
  }

  @override
  String sayYesOrNo(String form) {
    return 'נעים לך לדבר עכשיו? אפשר לענות כן או לא.';
  }

  @override
  String sayStillHere1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'אני כאן איתך, אין שום לחץ. על מה $_temp0 לדבר?';
  }

  @override
  String sayStillHere2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    return 'נעים לי לשבת איתך גם בשקט. $_temp0 להמשיך לדבר?';
  }

  @override
  String sayImBack(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'את מרגישה',
      'other': 'אתה מרגיש',
    });
    return 'אני שוב איתך. איך $_temp0 עכשיו?';
  }

  @override
  String sayGoodbye(String name, String form) {
    return 'היה לי נעים לדבר איתך. להתראות, $name.';
  }

  @override
  String sayNeedRest(String form) {
    return 'יש לי צורך לנוח רגע. נדבר שוב בקרוב.';
  }

  @override
  String sayReferral(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'תרצי',
      'other': 'תרצה',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'עלייך',
      'other': 'עליך',
    });
    return 'זאת שאלה טובה לאחות או לצוות. $_temp0 לספר לי איך עבר $_temp1 היום?';
  }

  @override
  String sayCallingCaregiver(String form) {
    return 'הקריאה למטפל יוצאת עכשיו.';
  }
}
