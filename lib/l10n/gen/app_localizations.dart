import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_he.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('he'),
    Locale('ru'),
  ];

  /// Name of the app
  ///
  /// In he, this message translates to:
  /// **'שיחה טובה'**
  String get appTitle;

  /// No description provided for @demo.
  ///
  /// In he, this message translates to:
  /// **'הדגמה'**
  String get demo;

  /// No description provided for @demoNotice.
  ///
  /// In he, this message translates to:
  /// **'גרסת הדגמה. יש להזין פרטים בדויים בלבד.'**
  String get demoNotice;

  /// No description provided for @startResident.
  ///
  /// In he, this message translates to:
  /// **'המכשיר של הדייר'**
  String get startResident;

  /// No description provided for @staffSignIn.
  ///
  /// In he, this message translates to:
  /// **'כניסת צוות'**
  String get staffSignIn;

  /// No description provided for @email.
  ///
  /// In he, this message translates to:
  /// **'אימייל'**
  String get email;

  /// No description provided for @password.
  ///
  /// In he, this message translates to:
  /// **'סיסמה'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In he, this message translates to:
  /// **'כניסה'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In he, this message translates to:
  /// **'יציאה'**
  String get signOut;

  /// No description provided for @staffUsers.
  ///
  /// In he, this message translates to:
  /// **'משתמשי צוות'**
  String get staffUsers;

  /// No description provided for @addStaffUser.
  ///
  /// In he, this message translates to:
  /// **'הוספת איש צוות'**
  String get addStaffUser;

  /// No description provided for @staffName.
  ///
  /// In he, this message translates to:
  /// **'שם'**
  String get staffName;

  /// No description provided for @role.
  ///
  /// In he, this message translates to:
  /// **'תפקיד'**
  String get role;

  /// No description provided for @roleCaregiver.
  ///
  /// In he, this message translates to:
  /// **'מטפל/ת'**
  String get roleCaregiver;

  /// No description provided for @roleCoordinator.
  ///
  /// In he, this message translates to:
  /// **'רכז/ת'**
  String get roleCoordinator;

  /// No description provided for @firstPassword.
  ///
  /// In he, this message translates to:
  /// **'סיסמה ראשונה'**
  String get firstPassword;

  /// No description provided for @passwordRule.
  ///
  /// In he, this message translates to:
  /// **'לפחות 8 תווים'**
  String get passwordRule;

  /// No description provided for @emailTaken.
  ///
  /// In he, this message translates to:
  /// **'כבר יש משתמש עם האימייל הזה'**
  String get emailTaken;

  /// No description provided for @yourAccount.
  ///
  /// In he, this message translates to:
  /// **'החשבון שלך'**
  String get yourAccount;

  /// No description provided for @removeUser.
  ///
  /// In he, this message translates to:
  /// **'הסרה'**
  String get removeUser;

  /// No description provided for @removeUserQuestion.
  ///
  /// In he, this message translates to:
  /// **'להסיר את {name}? לא תהיה אפשרות להתחבר עם החשבון הזה.'**
  String removeUserQuestion(String name);

  /// No description provided for @userAdded.
  ///
  /// In he, this message translates to:
  /// **'איש הצוות נוסף'**
  String get userAdded;

  /// No description provided for @userRemoved.
  ///
  /// In he, this message translates to:
  /// **'איש הצוות הוסר'**
  String get userRemoved;

  /// No description provided for @roleChanged.
  ///
  /// In he, this message translates to:
  /// **'התפקיד עודכן'**
  String get roleChanged;

  /// No description provided for @lastCoordinator.
  ///
  /// In he, this message translates to:
  /// **'צריך להישאר לפחות רכז/ת אחד/ת'**
  String get lastCoordinator;

  /// No description provided for @deleteResident.
  ///
  /// In he, this message translates to:
  /// **'מחיקת הדייר'**
  String get deleteResident;

  /// No description provided for @deleteResidentQuestion.
  ///
  /// In he, this message translates to:
  /// **'למחוק את כל הנתונים של {name}? הפרופיל, ההסכמה, השיחות והקריאות יימחקו. אי אפשר לבטל את המחיקה.'**
  String deleteResidentQuestion(String name);

  /// No description provided for @deleteForever.
  ///
  /// In he, this message translates to:
  /// **'מחיקה'**
  String get deleteForever;

  /// No description provided for @residentDeleted.
  ///
  /// In he, this message translates to:
  /// **'נתוני הדייר נמחקו'**
  String get residentDeleted;

  /// No description provided for @deletionRecord.
  ///
  /// In he, this message translates to:
  /// **'יומן מחיקות'**
  String get deletionRecord;

  /// No description provided for @noDeletions.
  ///
  /// In he, this message translates to:
  /// **'עדיין לא נמחקו נתונים'**
  String get noDeletions;

  /// No description provided for @deletionEntry.
  ///
  /// In he, this message translates to:
  /// **'נמחקו נתוני דייר על ידי {name}'**
  String deletionEntry(String name);

  /// No description provided for @deleteNotAllowed.
  ///
  /// In he, this message translates to:
  /// **'רק רכז/ת יכול/ה למחוק דייר'**
  String get deleteNotAllowed;

  /// No description provided for @invalidEmail.
  ///
  /// In he, this message translates to:
  /// **'כתובת האימייל אינה תקינה'**
  String get invalidEmail;

  /// No description provided for @wrongCredentials.
  ///
  /// In he, this message translates to:
  /// **'האימייל או הסיסמה שגויים'**
  String get wrongCredentials;

  /// No description provided for @signInFailed.
  ///
  /// In he, this message translates to:
  /// **'לא ניתן להתחבר כרגע. נסו שוב.'**
  String get signInFailed;

  /// No description provided for @noAccess.
  ///
  /// In he, this message translates to:
  /// **'אין לך הרשאה למסך הזה'**
  String get noAccess;

  /// No description provided for @demoSignInNotice.
  ///
  /// In he, this message translates to:
  /// **'כניסת הדגמה עם חשבונות בדויים בלבד. היא אינה מאובטחת.'**
  String get demoSignInNotice;

  /// No description provided for @resetData.
  ///
  /// In he, this message translates to:
  /// **'איפוס נתוני ההדגמה'**
  String get resetData;

  /// No description provided for @resetQuestion.
  ///
  /// In he, this message translates to:
  /// **'לאפס את הנתונים? כל השינויים יימחקו.'**
  String get resetQuestion;

  /// No description provided for @resetDone.
  ///
  /// In he, this message translates to:
  /// **'הנתונים אופסו'**
  String get resetDone;

  /// No description provided for @cancel.
  ///
  /// In he, this message translates to:
  /// **'ביטול'**
  String get cancel;

  /// No description provided for @chooseResident.
  ///
  /// In he, this message translates to:
  /// **'בחירת דייר'**
  String get chooseResident;

  /// No description provided for @roomNumber.
  ///
  /// In he, this message translates to:
  /// **'חדר {room}'**
  String roomNumber(String room);

  /// No description provided for @greetingMorning.
  ///
  /// In he, this message translates to:
  /// **'בוקר טוב, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In he, this message translates to:
  /// **'צהריים טובים, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In he, this message translates to:
  /// **'ערב טוב, {name}'**
  String greetingEvening(String name);

  /// No description provided for @greetingNight.
  ///
  /// In he, this message translates to:
  /// **'שלום, {name}'**
  String greetingNight(String name);

  /// No description provided for @topicPast.
  ///
  /// In he, this message translates to:
  /// **'מסע אל העבר'**
  String get topicPast;

  /// No description provided for @topicInterests.
  ///
  /// In he, this message translates to:
  /// **'תחומי עניין'**
  String get topicInterests;

  /// No description provided for @topicListening.
  ///
  /// In he, this message translates to:
  /// **'אוזן קשבת'**
  String get topicListening;

  /// No description provided for @topicFree.
  ///
  /// In he, this message translates to:
  /// **'שיחה חופשית'**
  String get topicFree;

  /// No description provided for @callCaregiver.
  ///
  /// In he, this message translates to:
  /// **'קריאה למטפל'**
  String get callCaregiver;

  /// No description provided for @companionNotReady.
  ///
  /// In he, this message translates to:
  /// **'השיחות עדיין לא מוכנות. אפשר לבקש עזרה ממטפל.'**
  String get companionNotReady;

  /// No description provided for @alertPendingResident.
  ///
  /// In he, this message translates to:
  /// **'{form, select, feminine{הקריאה עדיין לא נשלחה. לחצי בבקשה על כפתור הקריאה שליד המיטה.} other{הקריאה עדיין לא נשלחה. לחץ בבקשה על כפתור הקריאה שליד המיטה.}}'**
  String alertPendingResident(String form);

  /// No description provided for @alertSentResident.
  ///
  /// In he, this message translates to:
  /// **'הקריאה שלך נמצאת ברשימה של הצוות.'**
  String get alertSentResident;

  /// No description provided for @alertAcknowledgedResident.
  ///
  /// In he, this message translates to:
  /// **'{form, select, feminine{מטפל בדרך אלייך.} other{מטפל בדרך אליך.}}'**
  String alertAcknowledgedResident(String form);

  /// No description provided for @alertHandledResident.
  ///
  /// In he, this message translates to:
  /// **'הקריאה טופלה.'**
  String get alertHandledResident;

  /// No description provided for @back.
  ///
  /// In he, this message translates to:
  /// **'חזרה'**
  String get back;

  /// No description provided for @staffBoard.
  ///
  /// In he, this message translates to:
  /// **'לוח הצוות'**
  String get staffBoard;

  /// No description provided for @coordinatorBoard.
  ///
  /// In he, this message translates to:
  /// **'לוח הרכז'**
  String get coordinatorBoard;

  /// No description provided for @profilesAndConsent.
  ///
  /// In he, this message translates to:
  /// **'פרופילים והסכמות'**
  String get profilesAndConsent;

  /// No description provided for @countNoConsent.
  ///
  /// In he, this message translates to:
  /// **'ללא הסכמה'**
  String get countNoConsent;

  /// No description provided for @countNotToday.
  ///
  /// In he, this message translates to:
  /// **'לא שוחחו היום'**
  String get countNotToday;

  /// No description provided for @openAlerts.
  ///
  /// In he, this message translates to:
  /// **'קריאות פתוחות'**
  String get openAlerts;

  /// No description provided for @noOpenAlerts.
  ///
  /// In he, this message translates to:
  /// **'אין קריאות פתוחות'**
  String get noOpenAlerts;

  /// No description provided for @alertDistress.
  ///
  /// In he, this message translates to:
  /// **'מצוקה'**
  String get alertDistress;

  /// No description provided for @alertButton.
  ///
  /// In he, this message translates to:
  /// **'קריאה בכפתור'**
  String get alertButton;

  /// No description provided for @alertSetup.
  ///
  /// In he, this message translates to:
  /// **'המיקרופון לא פועל'**
  String get alertSetup;

  /// No description provided for @statusSent.
  ///
  /// In he, this message translates to:
  /// **'ממתינה למענה'**
  String get statusSent;

  /// No description provided for @statusAcknowledged.
  ///
  /// In he, this message translates to:
  /// **'מטפל בדרך'**
  String get statusAcknowledged;

  /// No description provided for @statusHandled.
  ///
  /// In he, this message translates to:
  /// **'טופלה'**
  String get statusHandled;

  /// No description provided for @onMyWay.
  ///
  /// In he, this message translates to:
  /// **'בדרך'**
  String get onMyWay;

  /// No description provided for @handledAction.
  ///
  /// In he, this message translates to:
  /// **'טופל'**
  String get handledAction;

  /// No description provided for @handledAlerts.
  ///
  /// In he, this message translates to:
  /// **'קריאות שטופלו'**
  String get handledAlerts;

  /// No description provided for @noHandledAlerts.
  ///
  /// In he, this message translates to:
  /// **'עדיין לא טופלו קריאות'**
  String get noHandledAlerts;

  /// No description provided for @handledAt.
  ///
  /// In he, this message translates to:
  /// **'טופלה: {time}'**
  String handledAt(String time);

  /// No description provided for @residents.
  ///
  /// In he, this message translates to:
  /// **'דיירים'**
  String get residents;

  /// No description provided for @noResidents.
  ///
  /// In he, this message translates to:
  /// **'עדיין אין דיירים'**
  String get noResidents;

  /// No description provided for @addResident.
  ///
  /// In he, this message translates to:
  /// **'הוספת דייר'**
  String get addResident;

  /// No description provided for @sortLabel.
  ///
  /// In he, this message translates to:
  /// **'מיון'**
  String get sortLabel;

  /// No description provided for @sortLastConversation.
  ///
  /// In he, this message translates to:
  /// **'לפי שיחה אחרונה'**
  String get sortLastConversation;

  /// No description provided for @sortName.
  ///
  /// In he, this message translates to:
  /// **'לפי שם'**
  String get sortName;

  /// No description provided for @lastConversation.
  ///
  /// In he, this message translates to:
  /// **'שיחה אחרונה: {time}'**
  String lastConversation(String time);

  /// No description provided for @todayAt.
  ///
  /// In he, this message translates to:
  /// **'היום, {time}'**
  String todayAt(String time);

  /// No description provided for @neverTalked.
  ///
  /// In he, this message translates to:
  /// **'עדיין לא שוחח'**
  String get neverTalked;

  /// No description provided for @notToday.
  ///
  /// In he, this message translates to:
  /// **'לא שוחח היום'**
  String get notToday;

  /// No description provided for @noConsent.
  ///
  /// In he, this message translates to:
  /// **'אין הסכמה'**
  String get noConsent;

  /// No description provided for @residentProfile.
  ///
  /// In he, this message translates to:
  /// **'פרופיל דייר'**
  String get residentProfile;

  /// No description provided for @newResident.
  ///
  /// In he, this message translates to:
  /// **'דייר חדש'**
  String get newResident;

  /// No description provided for @basicDetails.
  ///
  /// In he, this message translates to:
  /// **'פרטים בסיסיים'**
  String get basicDetails;

  /// No description provided for @firstName.
  ///
  /// In he, this message translates to:
  /// **'שם פרטי'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In he, this message translates to:
  /// **'שם משפחה'**
  String get lastName;

  /// No description provided for @preferredName.
  ///
  /// In he, this message translates to:
  /// **'איך לפנות (אם שונה מהשם הפרטי)'**
  String get preferredName;

  /// No description provided for @room.
  ///
  /// In he, this message translates to:
  /// **'חדר'**
  String get room;

  /// No description provided for @birthYear.
  ///
  /// In he, this message translates to:
  /// **'שנת לידה'**
  String get birthYear;

  /// No description provided for @addressForm.
  ///
  /// In he, this message translates to:
  /// **'לשון פנייה'**
  String get addressForm;

  /// No description provided for @feminine.
  ///
  /// In he, this message translates to:
  /// **'נקבה'**
  String get feminine;

  /// No description provided for @masculine.
  ///
  /// In he, this message translates to:
  /// **'זכר'**
  String get masculine;

  /// No description provided for @language.
  ///
  /// In he, this message translates to:
  /// **'שפה'**
  String get language;

  /// No description provided for @hebrew.
  ///
  /// In he, this message translates to:
  /// **'עברית'**
  String get hebrew;

  /// No description provided for @arabic.
  ///
  /// In he, this message translates to:
  /// **'ערבית'**
  String get arabic;

  /// No description provided for @lifeStory.
  ///
  /// In he, this message translates to:
  /// **'סיפור חיים'**
  String get lifeStory;

  /// No description provided for @placeOfOrigin.
  ///
  /// In he, this message translates to:
  /// **'מקום מוצא'**
  String get placeOfOrigin;

  /// No description provided for @occupation.
  ///
  /// In he, this message translates to:
  /// **'עיסוק'**
  String get occupation;

  /// No description provided for @hobbies.
  ///
  /// In he, this message translates to:
  /// **'תחביבים'**
  String get hobbies;

  /// No description provided for @favoriteTopics.
  ///
  /// In he, this message translates to:
  /// **'נושאים אהובים'**
  String get favoriteTopics;

  /// No description provided for @topicsToAvoid.
  ///
  /// In he, this message translates to:
  /// **'נושאים שלא לדבר עליהם'**
  String get topicsToAvoid;

  /// No description provided for @separateWithCommas.
  ///
  /// In he, this message translates to:
  /// **'להפריד בפסיקים, עד 10'**
  String get separateWithCommas;

  /// No description provided for @family.
  ///
  /// In he, this message translates to:
  /// **'משפחה'**
  String get family;

  /// No description provided for @addFamilyMember.
  ///
  /// In he, this message translates to:
  /// **'הוספת בן משפחה'**
  String get addFamilyMember;

  /// No description provided for @familyName.
  ///
  /// In he, this message translates to:
  /// **'שם'**
  String get familyName;

  /// No description provided for @relationship.
  ///
  /// In he, this message translates to:
  /// **'קרבה'**
  String get relationship;

  /// No description provided for @isLiving.
  ///
  /// In he, this message translates to:
  /// **'בחיים'**
  String get isLiving;

  /// No description provided for @notLiving.
  ///
  /// In he, this message translates to:
  /// **'לא בחיים'**
  String get notLiving;

  /// No description provided for @remove.
  ///
  /// In he, this message translates to:
  /// **'הסרה'**
  String get remove;

  /// No description provided for @consent.
  ///
  /// In he, this message translates to:
  /// **'הסכמה'**
  String get consent;

  /// No description provided for @consentValid.
  ///
  /// In he, this message translates to:
  /// **'יש הסכמה מתועדת'**
  String get consentValid;

  /// No description provided for @consentMissing.
  ///
  /// In he, this message translates to:
  /// **'אין הסכמה. אי אפשר להתחיל שיחה.'**
  String get consentMissing;

  /// No description provided for @consentWithdrawn.
  ///
  /// In he, this message translates to:
  /// **'ההסכמה בוטלה ב־{date}. אי אפשר להתחיל שיחה.'**
  String consentWithdrawn(String date);

  /// No description provided for @consentFormOnFile.
  ///
  /// In he, this message translates to:
  /// **'יש טופס הסכמה חתום'**
  String get consentFormOnFile;

  /// No description provided for @signedBy.
  ///
  /// In he, this message translates to:
  /// **'מי חתם'**
  String get signedBy;

  /// No description provided for @signerRelationship.
  ///
  /// In he, this message translates to:
  /// **'הקשר לדייר'**
  String get signerRelationship;

  /// No description provided for @signedOn.
  ///
  /// In he, this message translates to:
  /// **'תאריך חתימה'**
  String get signedOn;

  /// No description provided for @recordedBy.
  ///
  /// In he, this message translates to:
  /// **'מי תיעד'**
  String get recordedBy;

  /// No description provided for @withdrawConsent.
  ///
  /// In he, this message translates to:
  /// **'ביטול ההסכמה'**
  String get withdrawConsent;

  /// No description provided for @withdrawQuestion.
  ///
  /// In he, this message translates to:
  /// **'לבטל את ההסכמה? לא יהיה אפשר להתחיל שיחות חדשות.'**
  String get withdrawQuestion;

  /// No description provided for @save.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In he, this message translates to:
  /// **'נשמר'**
  String get saved;

  /// No description provided for @saveFailed.
  ///
  /// In he, this message translates to:
  /// **'השמירה נכשלה. הפרטים עדיין כאן, אפשר לנסות שוב.'**
  String get saveFailed;

  /// No description provided for @fixErrors.
  ///
  /// In he, this message translates to:
  /// **'יש לתקן את השדות המסומנים'**
  String get fixErrors;

  /// No description provided for @requiredField.
  ///
  /// In he, this message translates to:
  /// **'שדה חובה'**
  String get requiredField;

  /// No description provided for @invalidYear.
  ///
  /// In he, this message translates to:
  /// **'שנה בין 1900 ל־{year}'**
  String invalidYear(int year);

  /// No description provided for @tooManyItems.
  ///
  /// In he, this message translates to:
  /// **'עד 10 פריטים'**
  String get tooManyItems;

  /// No description provided for @unsavedQuestion.
  ///
  /// In he, this message translates to:
  /// **'יש שינויים שלא נשמרו. לצאת בלי לשמור?'**
  String get unsavedQuestion;

  /// No description provided for @leave.
  ///
  /// In he, this message translates to:
  /// **'יציאה בלי לשמור'**
  String get leave;

  /// No description provided for @notFilled.
  ///
  /// In he, this message translates to:
  /// **'לא מולא'**
  String get notFilled;

  /// No description provided for @conversationListening.
  ///
  /// In he, this message translates to:
  /// **'הקשבה'**
  String get conversationListening;

  /// No description provided for @conversationSpeaking.
  ///
  /// In he, this message translates to:
  /// **'דיבור'**
  String get conversationSpeaking;

  /// No description provided for @conversationThinking.
  ///
  /// In he, this message translates to:
  /// **'רגע'**
  String get conversationThinking;

  /// No description provided for @goodbyeButton.
  ///
  /// In he, this message translates to:
  /// **'להתראות'**
  String get goodbyeButton;

  /// No description provided for @microphoneOff.
  ///
  /// In he, this message translates to:
  /// **'צריך לקרוא למטפל כדי להפעיל את השיחה.'**
  String get microphoneOff;

  /// No description provided for @sayGreetPlace.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, שמעתי שהגעת מ{detail}. מה אהבת שם?'**
  String sayGreetPlace(String name, String detail, String form);

  /// No description provided for @sayGreetWork.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, שמעתי על העבודה שלך בתור {detail}. מה אהבת בה?'**
  String sayGreetWork(String name, String detail, String form);

  /// No description provided for @sayGreetHobby.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, שמעתי על התחביב שלך, {detail}. מה הכי נעים בו?'**
  String sayGreetHobby(String name, String detail, String form);

  /// No description provided for @sayGreetFavorite.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, שמעתי שנעים לך לדבר על {detail}. מה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayGreetFavorite(String name, String detail, String form);

  /// No description provided for @sayOpenPast.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, נעים לי לדבר איתך. איזה זיכרון יפה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayOpenPast(String name, String form);

  /// No description provided for @sayOpenInterests.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, נעים לי לדבר איתך. מה {form, select, feminine{את אוהבת} other{אתה אוהב}} לעשות?'**
  String sayOpenInterests(String name, String form);

  /// No description provided for @sayOpenListening.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, אני כאן בשבילך. איך {form, select, feminine{את מרגישה} other{אתה מרגיש}} היום?'**
  String sayOpenListening(String name, String form);

  /// No description provided for @sayOpenFree.
  ///
  /// In he, this message translates to:
  /// **'שלום {name}, נעים לי לדבר איתך. על מה {form, select, feminine{תרצי} other{תרצה}} לדבר?'**
  String sayOpenFree(String name, String form);

  /// No description provided for @sayGreetHome.
  ///
  /// In he, this message translates to:
  /// **'{greeting}, נעים לי לדבר איתך. על מה {form, select, feminine{תרצי} other{תרצה}} לדבר היום?'**
  String sayGreetHome(String greeting, String form);

  /// No description provided for @sayChooseTopic.
  ///
  /// In he, this message translates to:
  /// **'נעים לי לשמוע אותך. נדבר על העבר, על דברים שאהובים {form, select, feminine{עלייך} other{עליך}}, או סתם נפטפט?'**
  String sayChooseTopic(String form);

  /// No description provided for @sayTopicPlace.
  ///
  /// In he, this message translates to:
  /// **'שמעתי שהגעת מ{detail}. מה אהבת שם?'**
  String sayTopicPlace(String detail, String form);

  /// No description provided for @sayTopicWork.
  ///
  /// In he, this message translates to:
  /// **'שמעתי על העבודה שלך בתור {detail}. מה אהבת בה?'**
  String sayTopicWork(String detail, String form);

  /// No description provided for @sayTopicHobby.
  ///
  /// In he, this message translates to:
  /// **'שמעתי על התחביב שלך, {detail}. מה הכי נעים בו?'**
  String sayTopicHobby(String detail, String form);

  /// No description provided for @sayTopicFavorite.
  ///
  /// In he, this message translates to:
  /// **'שמעתי שנעים לך לדבר על {detail}. מה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayTopicFavorite(String detail, String form);

  /// No description provided for @sayTopicPast.
  ///
  /// In he, this message translates to:
  /// **'נעים לי לשמוע על ימים שעברו. איזה זיכרון יפה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayTopicPast(String form);

  /// No description provided for @sayTopicInterests.
  ///
  /// In he, this message translates to:
  /// **'נעים לי לשמוע מה אהוב {form, select, feminine{עלייך} other{עליך}}. מה {form, select, feminine{את אוהבת} other{אתה אוהב}} לעשות?'**
  String sayTopicInterests(String form);

  /// No description provided for @sayTopicListening.
  ///
  /// In he, this message translates to:
  /// **'אני כאן בשבילך. איך {form, select, feminine{את מרגישה} other{אתה מרגיש}} היום?'**
  String sayTopicListening(String form);

  /// No description provided for @sayTopicFree.
  ///
  /// In he, this message translates to:
  /// **'אני כאן בשבילך. מה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayTopicFree(String form);

  /// No description provided for @touchToTalk.
  ///
  /// In he, this message translates to:
  /// **'{form, select, feminine{געי בי ונדבר} other{גע בי ונדבר}}'**
  String touchToTalk(String form);

  /// No description provided for @saySea1.
  ///
  /// In he, this message translates to:
  /// **'הים נשמע נפלא. מה אהבת לעשות שם?'**
  String saySea1(String form);

  /// No description provided for @saySea2.
  ///
  /// In he, this message translates to:
  /// **'אפשר ממש לדמיין את הגלים. איך {form, select, feminine{את מרגישה} other{אתה מרגיש}} ליד הים?'**
  String saySea2(String form);

  /// No description provided for @sayFood1.
  ///
  /// In he, this message translates to:
  /// **'זה נשמע טעים. איזה מאכל הכי אהוב {form, select, feminine{עלייך} other{עליך}}?'**
  String sayFood1(String form);

  /// No description provided for @sayFood2.
  ///
  /// In he, this message translates to:
  /// **'אוכל טוב מחמם את הלב. אילו ריחות של מטבח {form, select, feminine{את זוכרת} other{אתה זוכר}}?'**
  String sayFood2(String form);

  /// No description provided for @sayGarden1.
  ///
  /// In he, this message translates to:
  /// **'איזה יופי, צמחים ופרחים עושים טוב. איזה פרח הכי אהוב {form, select, feminine{עלייך} other{עליך}}?'**
  String sayGarden1(String form);

  /// No description provided for @sayGarden2.
  ///
  /// In he, this message translates to:
  /// **'נעים לחשוב על גינה ירוקה. מה היה נעים לך לגדל?'**
  String sayGarden2(String form);

  /// No description provided for @sayMusic1.
  ///
  /// In he, this message translates to:
  /// **'מוזיקה ממלאת את הלב. איזה שיר הכי אהוב {form, select, feminine{עלייך} other{עליך}}?'**
  String sayMusic1(String form);

  /// No description provided for @sayMusic2.
  ///
  /// In he, this message translates to:
  /// **'איזה כיף, שירים מחזירים רגעים יפים. מתי היית {form, select, feminine{שרה או רוקדת} other{שר או רוקד}}?'**
  String sayMusic2(String form);

  /// No description provided for @sayWork1.
  ///
  /// In he, this message translates to:
  /// **'נשמע שהעבודה הייתה חשובה לך. מה הכי אהבת בה?'**
  String sayWork1(String form);

  /// No description provided for @sayWork2.
  ///
  /// In he, this message translates to:
  /// **'יש במה להתגאות. איך נראה יום רגיל בעבודה?'**
  String sayWork2(String form);

  /// No description provided for @sayFamily1.
  ///
  /// In he, this message translates to:
  /// **'אפשר לשמוע כמה זה קרוב ללב שלך. מה {form, select, feminine{תרצי} other{תרצה}} לספר לי עוד?'**
  String sayFamily1(String form);

  /// No description provided for @sayFamily2.
  ///
  /// In he, this message translates to:
  /// **'תודה ששיתפת אותי. איזה רגע יפה ביחד {form, select, feminine{את זוכרת} other{אתה זוכר}}?'**
  String sayFamily2(String form);

  /// No description provided for @sayChildhood1.
  ///
  /// In he, this message translates to:
  /// **'ימי הילדות מלאים בסיפורים. באילו משחקים היית {form, select, feminine{משחקת} other{משחק}}?'**
  String sayChildhood1(String form);

  /// No description provided for @sayChildhood2.
  ///
  /// In he, this message translates to:
  /// **'נעים לי לשמוע על הימים האלה. איך נראה המקום שבו גדלת?'**
  String sayChildhood2(String form);

  /// No description provided for @sayHome1.
  ///
  /// In he, this message translates to:
  /// **'הבית הוא מקום מיוחד. מה הכי אהבת בבית שלך?'**
  String sayHome1(String form);

  /// No description provided for @sayHome2.
  ///
  /// In he, this message translates to:
  /// **'אפשר להרגיש כמה המקום הזה יקר לך. איזו פינה שם הייתה הכי נעימה?'**
  String sayHome2(String form);

  /// No description provided for @sayPastime1.
  ///
  /// In he, this message translates to:
  /// **'זה נשמע כמו זמן נעים. איך התחלת עם זה?'**
  String sayPastime1(String form);

  /// No description provided for @sayPastime2.
  ///
  /// In he, this message translates to:
  /// **'איזה כיף שיש דברים שעושים טוב. מה הכי נעים בזה?'**
  String sayPastime2(String form);

  /// No description provided for @sayWeather1.
  ///
  /// In he, this message translates to:
  /// **'מזג האוויר משפיע על הלב. איזו עונה הכי אהובה {form, select, feminine{עלייך} other{עליך}}?'**
  String sayWeather1(String form);

  /// No description provided for @sayWeather2.
  ///
  /// In he, this message translates to:
  /// **'נעים לדבר על זה. מה {form, select, feminine{את אוהבת} other{אתה אוהב}} לעשות ביום יפה?'**
  String sayWeather2(String form);

  /// No description provided for @saySad1.
  ///
  /// In he, this message translates to:
  /// **'תודה שסיפרת לי, אני כאן איתך. {form, select, feminine{תרצי} other{תרצה}} לספר לי עוד?'**
  String saySad1(String form);

  /// No description provided for @saySad2.
  ///
  /// In he, this message translates to:
  /// **'זה באמת לא קל, וטוב לדבר על זה. מה עושה לך קצת טוב?'**
  String saySad2(String form);

  /// No description provided for @sayHappy1.
  ///
  /// In he, this message translates to:
  /// **'איזה יופי, שמחתי לשמוע. מה עשה לך טוב?'**
  String sayHappy1(String form);

  /// No description provided for @sayHappy2.
  ///
  /// In he, this message translates to:
  /// **'נעים מאוד לשמוע. מה עוד {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayHappy2(String form);

  /// No description provided for @sayPast1.
  ///
  /// In he, this message translates to:
  /// **'איזה סיפור מעניין. מה עוד {form, select, feminine{את זוכרת} other{אתה זוכר}} מהימים האלה?'**
  String sayPast1(String form);

  /// No description provided for @sayPast2.
  ///
  /// In he, this message translates to:
  /// **'תודה ששיתפת אותי בזיכרון הזה. איך הרגשת אז?'**
  String sayPast2(String form);

  /// No description provided for @sayPast3.
  ///
  /// In he, this message translates to:
  /// **'נעים לי להקשיב לך. איזה מקום מהעבר הכי אהוב {form, select, feminine{עלייך} other{עליך}}?'**
  String sayPast3(String form);

  /// No description provided for @sayInterests1.
  ///
  /// In he, this message translates to:
  /// **'זה מעניין מאוד. מה הכי נעים לך בזה?'**
  String sayInterests1(String form);

  /// No description provided for @sayInterests2.
  ///
  /// In he, this message translates to:
  /// **'אפשר ללמוד ממך הרבה. {form, select, feminine{תספרי} other{תספר}} לי עוד קצת?'**
  String sayInterests2(String form);

  /// No description provided for @sayInterests3.
  ///
  /// In he, this message translates to:
  /// **'נעים לי לשמוע. מה עוד {form, select, feminine{את אוהבת} other{אתה אוהב}}?'**
  String sayInterests3(String form);

  /// No description provided for @sayListening1.
  ///
  /// In he, this message translates to:
  /// **'אני כאן, איתך. {form, select, feminine{תרצי} other{תרצה}} לספר לי עוד?'**
  String sayListening1(String form);

  /// No description provided for @sayListening2.
  ///
  /// In he, this message translates to:
  /// **'תודה ששיתפת אותי. איך זה מרגיש לך עכשיו?'**
  String sayListening2(String form);

  /// No description provided for @sayListening3.
  ///
  /// In he, this message translates to:
  /// **'זה חשוב, וטוב לדבר על זה. מה עוד יש לך על הלב?'**
  String sayListening3(String form);

  /// No description provided for @sayFree1.
  ///
  /// In he, this message translates to:
  /// **'נעים לי לדבר איתך. {form, select, feminine{תספרי} other{תספר}} לי עוד?'**
  String sayFree1(String form);

  /// No description provided for @sayFree2.
  ///
  /// In he, this message translates to:
  /// **'זה נשמע מעניין. מה קרה אחר כך?'**
  String sayFree2(String form);

  /// No description provided for @sayFree3.
  ///
  /// In he, this message translates to:
  /// **'תודה שסיפרת לי. על מה עוד {form, select, feminine{תרצי} other{תרצה}} לדבר?'**
  String sayFree3(String form);

  /// No description provided for @sayProgram.
  ///
  /// In he, this message translates to:
  /// **'אני תוכנת מחשב שנעים לה לדבר איתך. מה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayProgram(String form);

  /// No description provided for @sayMyName.
  ///
  /// In he, this message translates to:
  /// **'קוראים לי שיחה טובה. נעים מאוד לדבר איתך.'**
  String sayMyName(String form);

  /// No description provided for @sayHello.
  ///
  /// In he, this message translates to:
  /// **'שלום לך, טוב לשמוע אותך. מה שלומך?'**
  String sayHello(String form);

  /// No description provided for @sayIAmWell.
  ///
  /// In he, this message translates to:
  /// **'טוב לי לדבר איתך, תודה ששאלת. ומה שלומך?'**
  String sayIAmWell(String form);

  /// No description provided for @sayAskStaff.
  ///
  /// In he, this message translates to:
  /// **'אנשי הצוות ישמחו לענות על זה. בינתיים, מה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayAskStaff(String form);

  /// No description provided for @sayWelcome.
  ///
  /// In he, this message translates to:
  /// **'בשמחה רבה. על מה עוד {form, select, feminine{תרצי} other{תרצה}} לדבר?'**
  String sayWelcome(String form);

  /// No description provided for @sayAfterYes.
  ///
  /// In he, this message translates to:
  /// **'נהדר. מה {form, select, feminine{תרצי} other{תרצה}} לספר לי?'**
  String sayAfterYes(String form);

  /// No description provided for @sayAfterNo.
  ///
  /// In he, this message translates to:
  /// **'זה בסדר גמור. אני כאן, ואפשר פשוט לנוח רגע.'**
  String sayAfterNo(String form);

  /// No description provided for @sayUnclear.
  ///
  /// In he, this message translates to:
  /// **'סליחה, לא שמעתי טוב. אפשר לומר את זה שוב?'**
  String sayUnclear(String form);

  /// No description provided for @sayYesOrNo.
  ///
  /// In he, this message translates to:
  /// **'נעים לך לדבר עכשיו? אפשר לענות כן או לא.'**
  String sayYesOrNo(String form);

  /// No description provided for @sayStillHere1.
  ///
  /// In he, this message translates to:
  /// **'אני כאן איתך, אין שום לחץ. על מה {form, select, feminine{תרצי} other{תרצה}} לדבר?'**
  String sayStillHere1(String form);

  /// No description provided for @sayStillHere2.
  ///
  /// In he, this message translates to:
  /// **'נעים לי לשבת איתך גם בשקט. {form, select, feminine{תרצי} other{תרצה}} להמשיך לדבר?'**
  String sayStillHere2(String form);

  /// No description provided for @sayImBack.
  ///
  /// In he, this message translates to:
  /// **'אני שוב איתך. איך {form, select, feminine{את מרגישה} other{אתה מרגיש}} עכשיו?'**
  String sayImBack(String form);

  /// No description provided for @sayGoodbye.
  ///
  /// In he, this message translates to:
  /// **'היה לי נעים לדבר איתך. להתראות, {name}.'**
  String sayGoodbye(String name, String form);

  /// No description provided for @sayNeedRest.
  ///
  /// In he, this message translates to:
  /// **'יש לי צורך לנוח רגע. נדבר שוב בקרוב.'**
  String sayNeedRest(String form);

  /// No description provided for @sayReferral.
  ///
  /// In he, this message translates to:
  /// **'זאת שאלה טובה לאחות או לצוות. {form, select, feminine{תרצי} other{תרצה}} לספר לי איך עבר {form, select, feminine{עלייך} other{עליך}} היום?'**
  String sayReferral(String form);

  /// No description provided for @sayCallingCaregiver.
  ///
  /// In he, this message translates to:
  /// **'הקריאה למטפל יוצאת עכשיו.'**
  String sayCallingCaregiver(String form);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'he', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'he':
      return AppLocalizationsHe();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
