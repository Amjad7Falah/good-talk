// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حديث طيّب';

  @override
  String get demo => 'عرض';

  @override
  String get demoNotice => 'نسخة تجريبية. يُرجى إدخال بيانات وهمية فقط.';

  @override
  String get startResident => 'جهاز المقيم';

  @override
  String get staffSignIn => 'دخول الطاقم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'دخول';

  @override
  String get signOut => 'خروج';

  @override
  String get staffUsers => 'مستخدمو الطاقم';

  @override
  String get addStaffUser => 'إضافة عضو طاقم';

  @override
  String get staffName => 'الاسم';

  @override
  String get role => 'الدور';

  @override
  String get roleCaregiver => 'مقدّم رعاية';

  @override
  String get roleCoordinator => 'منسّق';

  @override
  String get firstPassword => 'كلمة المرور الأولى';

  @override
  String get passwordRule => '8 أحرف على الأقل';

  @override
  String get emailTaken => 'يوجد مستخدم بهذا البريد الإلكتروني';

  @override
  String get yourAccount => 'حسابك';

  @override
  String get removeUser => 'إزالة';

  @override
  String removeUserQuestion(String name) {
    return 'إزالة $name؟ لن يكون بالإمكان تسجيل الدخول بهذا الحساب.';
  }

  @override
  String get userAdded => 'تمت إضافة عضو الطاقم';

  @override
  String get userRemoved => 'تمت إزالة عضو الطاقم';

  @override
  String get roleChanged => 'تم تحديث الدور';

  @override
  String get lastCoordinator => 'يجب أن يبقى منسّق واحد على الأقل';

  @override
  String get deleteResident => 'حذف المقيم';

  @override
  String deleteResidentQuestion(String name) {
    return 'حذف جميع بيانات $name؟ سيتم حذف الملف والموافقة والمحادثات والنداءات. لا يمكن التراجع عن الحذف.';
  }

  @override
  String get deleteForever => 'حذف';

  @override
  String get residentDeleted => 'تم حذف بيانات المقيم';

  @override
  String get deletionRecord => 'سجل الحذف';

  @override
  String get noDeletions => 'لم تُحذف أي بيانات بعد';

  @override
  String deletionEntry(String name) {
    return 'حذف بيانات مقيم: $name';
  }

  @override
  String get deleteNotAllowed => 'المنسّق فقط يمكنه حذف مقيم';

  @override
  String get invalidEmail => 'عنوان البريد الإلكتروني غير صالح';

  @override
  String get wrongCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get signInFailed => 'تعذّر تسجيل الدخول الآن. حاولوا مرة أخرى.';

  @override
  String get noAccess => 'ليست لديك صلاحية لهذه الشاشة';

  @override
  String get demoSignInNotice => 'دخول تجريبي بحسابات وهمية فقط. وهو غير آمن.';

  @override
  String get resetData => 'إعادة ضبط بيانات العرض';

  @override
  String get resetQuestion => 'إعادة ضبط البيانات؟ ستُحذف كل التغييرات.';

  @override
  String get resetDone => 'تمت إعادة الضبط';

  @override
  String get cancel => 'إلغاء';

  @override
  String get chooseResident => 'اختيار المقيم';

  @override
  String roomNumber(String room) {
    return 'غرفة $room';
  }

  @override
  String greetingMorning(String name) {
    return 'صباح الخير، $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'نهارك سعيد، $name';
  }

  @override
  String greetingEvening(String name) {
    return 'مساء الخير، $name';
  }

  @override
  String greetingNight(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get topicPast => 'رحلة إلى الماضي';

  @override
  String get topicInterests => 'مواضيع تهمّني';

  @override
  String get topicListening => 'أذن صاغية';

  @override
  String get topicFree => 'دردشة حرّة';

  @override
  String get callCaregiver => 'استدعاء مقدّم الرعاية';

  @override
  String get companionNotReady =>
      'المحادثات ليست جاهزة بعد. يمكن طلب المساعدة من مقدّم الرعاية.';

  @override
  String alertPendingResident(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine':
          'لم يُرسل النداء بعد. اضغطي من فضلك على زر النداء بجانب السرير.',
      'other': 'لم يُرسل النداء بعد. اضغط من فضلك على زر النداء بجانب السرير.',
    });
    return '$_temp0';
  }

  @override
  String get alertSentResident => 'نداؤك موجود الآن في قائمة الطاقم.';

  @override
  String alertAcknowledgedResident(String form) {
    return 'مقدّم الرعاية في طريقه إليك.';
  }

  @override
  String get alertHandledResident => 'تمت معالجة النداء.';

  @override
  String get back => 'رجوع';

  @override
  String get staffBoard => 'لوحة الطاقم';

  @override
  String get coordinatorBoard => 'لوحة المركّز';

  @override
  String get profilesAndConsent => 'الملفات والموافقات';

  @override
  String get countNoConsent => 'بدون موافقة';

  @override
  String get countNotToday => 'لم يتحدثوا اليوم';

  @override
  String get openAlerts => 'النداءات المفتوحة';

  @override
  String get noOpenAlerts => 'لا توجد نداءات مفتوحة';

  @override
  String get alertDistress => 'ضائقة';

  @override
  String get alertButton => 'نداء بالزر';

  @override
  String get alertSetup => 'الميكروفون لا يعمل';

  @override
  String get statusSent => 'بانتظار الاستجابة';

  @override
  String get statusAcknowledged => 'مقدّم الرعاية في الطريق';

  @override
  String get statusHandled => 'تمت المعالجة';

  @override
  String get onMyWay => 'في الطريق';

  @override
  String get handledAction => 'تمت المعالجة';

  @override
  String get handledAlerts => 'النداءات المعالَجة';

  @override
  String get noHandledAlerts => 'لم تُعالَج نداءات بعد';

  @override
  String handledAt(String time) {
    return 'عولج: $time';
  }

  @override
  String get residents => 'المقيمون';

  @override
  String get noResidents => 'لا يوجد مقيمون بعد';

  @override
  String get addResident => 'إضافة مقيم';

  @override
  String get sortLabel => 'ترتيب';

  @override
  String get sortLastConversation => 'حسب آخر محادثة';

  @override
  String get sortName => 'حسب الاسم';

  @override
  String lastConversation(String time) {
    return 'آخر محادثة: $time';
  }

  @override
  String todayAt(String time) {
    return 'اليوم، $time';
  }

  @override
  String get neverTalked => 'لم يتحدث بعد';

  @override
  String get notToday => 'لم يتحدث اليوم';

  @override
  String get noConsent => 'لا توجد موافقة';

  @override
  String get residentProfile => 'ملف المقيم';

  @override
  String get newResident => 'مقيم جديد';

  @override
  String get basicDetails => 'التفاصيل الأساسية';

  @override
  String get firstName => 'الاسم الشخصي';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get preferredName => 'الاسم المفضّل (إن كان مختلفًا)';

  @override
  String get room => 'الغرفة';

  @override
  String get birthYear => 'سنة الميلاد';

  @override
  String get addressForm => 'صيغة المخاطبة';

  @override
  String get feminine => 'مؤنث';

  @override
  String get masculine => 'مذكر';

  @override
  String get language => 'اللغة';

  @override
  String get hebrew => 'العبرية';

  @override
  String get arabic => 'العربية';

  @override
  String get lifeStory => 'قصة الحياة';

  @override
  String get placeOfOrigin => 'مكان المنشأ';

  @override
  String get occupation => 'المهنة';

  @override
  String get hobbies => 'الهوايات';

  @override
  String get favoriteTopics => 'المواضيع المفضلة';

  @override
  String get topicsToAvoid => 'مواضيع يجب تجنّبها';

  @override
  String get separateWithCommas => 'افصل بفواصل، حتى 10';

  @override
  String get family => 'العائلة';

  @override
  String get addFamilyMember => 'إضافة فرد من العائلة';

  @override
  String get familyName => 'الاسم';

  @override
  String get relationship => 'صلة القرابة';

  @override
  String get isLiving => 'على قيد الحياة';

  @override
  String get notLiving => 'متوفى';

  @override
  String get remove => 'إزالة';

  @override
  String get consent => 'الموافقة';

  @override
  String get consentValid => 'توجد موافقة موثّقة';

  @override
  String get consentMissing => 'لا توجد موافقة. لا يمكن بدء محادثة.';

  @override
  String consentWithdrawn(String date) {
    return 'سُحبت الموافقة في $date. لا يمكن بدء محادثة.';
  }

  @override
  String get consentFormOnFile => 'يوجد نموذج موافقة موقّع';

  @override
  String get signedBy => 'الموقّع';

  @override
  String get signerRelationship => 'صلة الموقّع بالمقيم';

  @override
  String get signedOn => 'تاريخ التوقيع';

  @override
  String get recordedBy => 'من وثّق';

  @override
  String get withdrawConsent => 'سحب الموافقة';

  @override
  String get withdrawQuestion =>
      'سحب الموافقة؟ لن يكون ممكنًا بدء محادثات جديدة.';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get saveFailed =>
      'فشل الحفظ. التفاصيل ما زالت هنا، يمكن المحاولة مجددًا.';

  @override
  String get fixErrors => 'يجب تصحيح الحقول المُعلّمة';

  @override
  String get requiredField => 'حقل إلزامي';

  @override
  String invalidYear(int year) {
    return 'سنة بين 1900 و $year';
  }

  @override
  String get tooManyItems => 'حتى 10 عناصر';

  @override
  String get unsavedQuestion => 'توجد تغييرات غير محفوظة. الخروج دون حفظ؟';

  @override
  String get leave => 'الخروج دون حفظ';

  @override
  String get notFilled => 'غير مُعبّأ';

  @override
  String get conversationListening => 'أستمع';

  @override
  String get conversationSpeaking => 'أتحدّث';

  @override
  String get conversationThinking => 'لحظة';

  @override
  String get goodbyeButton => 'إلى اللقاء';

  @override
  String get microphoneOff => 'يجب استدعاء مقدّم الرعاية لتشغيل المحادثة.';

  @override
  String sayGreetPlace(String name, String detail, String form) {
    return 'مرحبًا $name، سمعت أنك من $detail. ماذا أحببت هناك؟';
  }

  @override
  String sayGreetWork(String name, String detail, String form) {
    return 'مرحبًا $name، سمعت أن مهنتك كانت $detail. ماذا أحببت فيها؟';
  }

  @override
  String sayGreetHobby(String name, String detail, String form) {
    return 'مرحبًا $name، سمعت عن هوايتك، $detail. ما أجمل ما فيها؟';
  }

  @override
  String sayGreetFavorite(String name, String detail, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp2 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'مرحبًا $name، سمعت أنك $_temp0 الحديث عن $detail. ماذا $_temp1 أن $_temp2؟';
  }

  @override
  String sayOpenPast(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return 'مرحبًا $name، يسعدني الحديث معك. أي ذكرى جميلة $_temp0 أن تحكيها لي؟';
  }

  @override
  String sayOpenInterests(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تفعلي',
      'other': 'تفعل',
    });
    return 'مرحبًا $name، يسعدني الحديث معك. ماذا $_temp0 أن $_temp1؟';
  }

  @override
  String sayOpenListening(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تشعرين',
      'other': 'تشعر',
    });
    return 'مرحبًا $name، أنا هنا من أجلك. كيف $_temp0 اليوم؟';
  }

  @override
  String sayOpenFree(String name, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return 'مرحبًا $name، يسعدني الحديث معك. عن ماذا $_temp0 أن نتحدث؟';
  }

  @override
  String sayGreetHome(String greeting, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return '$greeting، يسعدني الحديث معك. عن ماذا $_temp0 أن نتحدث اليوم؟';
  }

  @override
  String sayChooseTopic(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبينها',
      'other': 'تحبها',
    });
    return 'يسعدني سماع صوتك. هل نتحدث عن الماضي، أو عن أشياء $_temp0، أو ندردش فقط؟';
  }

  @override
  String sayTopicPlace(String detail, String form) {
    return 'سمعت أنك من $detail. ماذا أحببت هناك؟';
  }

  @override
  String sayTopicWork(String detail, String form) {
    return 'سمعت أن مهنتك كانت $detail. ماذا أحببت فيها؟';
  }

  @override
  String sayTopicHobby(String detail, String form) {
    return 'سمعت عن هوايتك، $detail. ما أجمل ما فيها؟';
  }

  @override
  String sayTopicFavorite(String detail, String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp2 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'سمعت أنك $_temp0 الحديث عن $detail. ماذا $_temp1 أن $_temp2؟';
  }

  @override
  String sayTopicPast(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return 'يسعدني أن أسمع عن الأيام الماضية. أي ذكرى جميلة $_temp0 أن تحكيها لي؟';
  }

  @override
  String sayTopicInterests(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبينه',
      'other': 'تحبه',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    String _temp2 = intl.Intl.selectLogic(form, {
      'feminine': 'تفعلي',
      'other': 'تفعل',
    });
    return 'يسعدني أن أعرف ما $_temp0. ماذا $_temp1 أن $_temp2؟';
  }

  @override
  String sayTopicListening(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تشعرين',
      'other': 'تشعر',
    });
    return 'أنا هنا من أجلك. كيف $_temp0 اليوم؟';
  }

  @override
  String sayTopicFree(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'أنا هنا من أجلك. ماذا $_temp0 أن $_temp1؟';
  }

  @override
  String touchToTalk(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'المسيني لنتحدث',
      'other': 'المسني لنتحدث',
    });
    return '$_temp0';
  }

  @override
  String saySea1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تفعلي',
      'other': 'تفعل',
    });
    return 'البحر رائع. ماذا كنت $_temp0 أن $_temp1 هناك؟';
  }

  @override
  String saySea2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تشعرين',
      'other': 'تشعر',
    });
    return 'أكاد أسمع صوت الأمواج. كيف $_temp0 بجانب البحر؟';
  }

  @override
  String sayFood1(String form) {
    return 'يبدو هذا لذيذًا. ما هي أكلتك المفضلة؟';
  }

  @override
  String sayFood2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تتذكرين',
      'other': 'تتذكر',
    });
    return 'الأكل الطيب يدفئ القلب. أي روائح من المطبخ $_temp0؟';
  }

  @override
  String sayGarden1(String form) {
    return 'ما أجمل ذلك، النباتات والزهور تريح النفس. ما هي زهرتك المفضلة؟';
  }

  @override
  String sayGarden2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تزرعي',
      'other': 'تزرع',
    });
    return 'جميل أن نتخيل حديقة خضراء. ماذا كنت $_temp0 أن $_temp1؟';
  }

  @override
  String sayMusic1(String form) {
    return 'الموسيقى تملأ القلب. ما هي أغنيتك المفضلة؟';
  }

  @override
  String sayMusic2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تغنين أو ترقصين',
      'other': 'تغني أو ترقص',
    });
    return 'ما أحلى ذلك، الأغاني تعيد لحظات جميلة. متى كنت $_temp0؟';
  }

  @override
  String sayWork1(String form) {
    return 'يبدو أن العمل كان مهمًا لك. ما أكثر شيء أحببته فيه؟';
  }

  @override
  String sayWork2(String form) {
    return 'هذا شيء يدعو للفخر. كيف كان يومك في العمل؟';
  }

  @override
  String sayFamily1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'أسمع كم هذا قريب من قلبك. ماذا $_temp0 أن $_temp1 أيضًا؟';
  }

  @override
  String sayFamily2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تتذكرين',
      'other': 'تتذكر',
    });
    return 'شكرًا لأنك شاركتني. أي لحظة جميلة معًا $_temp0؟';
  }

  @override
  String sayChildhood1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تلعبين',
      'other': 'تلعب',
    });
    return 'أيام الطفولة مليئة بالحكايات. بماذا كنت $_temp0؟';
  }

  @override
  String sayChildhood2(String form) {
    return 'يسعدني أن أسمع عن تلك الأيام. كيف كان المكان الذي كبرت فيه؟';
  }

  @override
  String sayHome1(String form) {
    return 'البيت مكان مميز. ما أكثر شيء أحببته في بيتك؟';
  }

  @override
  String sayHome2(String form) {
    return 'أشعر كم هذا المكان عزيز عليك. أي زاوية فيه كانت الأجمل؟';
  }

  @override
  String sayPastime1(String form) {
    return 'يبدو هذا وقتًا ممتعًا. كيف بدأت بذلك؟';
  }

  @override
  String sayPastime2(String form) {
    return 'جميل أن تكون هناك أشياء تسعدنا. ما أجمل ما في ذلك؟';
  }

  @override
  String sayWeather1(String form) {
    return 'الطقس يؤثر في القلب. أي فصل هو المفضل لديك؟';
  }

  @override
  String sayWeather2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تفعلي',
      'other': 'تفعل',
    });
    return 'جميل أن نتحدث عن ذلك. ماذا $_temp0 أن $_temp1 في يوم جميل؟';
  }

  @override
  String saySad1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'شكرًا لأنك أخبرتني، أنا هنا معك. هل $_temp0 أن $_temp1 أكثر؟';
  }

  @override
  String saySad2(String form) {
    return 'هذا ليس سهلًا فعلًا، ومن الجيد أن نتحدث عنه. ما الذي يريحك قليلًا؟';
  }

  @override
  String sayHappy1(String form) {
    return 'ما أجمل ذلك، سعدت بسماعه. ما الذي أسعدك؟';
  }

  @override
  String sayHappy2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'يسعدني سماع ذلك. ماذا $_temp0 أن $_temp1 أيضًا؟';
  }

  @override
  String sayPast1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تتذكرين',
      'other': 'تتذكر',
    });
    return 'يا لها من حكاية جميلة. ماذا $_temp0 أيضًا من تلك الأيام؟';
  }

  @override
  String sayPast2(String form) {
    return 'شكرًا لأنك شاركتني هذه الذكرى. كيف كان شعورك حينها؟';
  }

  @override
  String sayPast3(String form) {
    return 'يسعدني أن أستمع إليك. أي مكان من الماضي هو الأحب إليك؟';
  }

  @override
  String sayInterests1(String form) {
    return 'هذا ممتع جدًا. ما أكثر ما يعجبك في ذلك؟';
  }

  @override
  String sayInterests2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبرينني',
      'other': 'تخبرني',
    });
    return 'يمكنني أن أتعلم منك الكثير. هل $_temp0 بالمزيد؟';
  }

  @override
  String sayInterests3(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تحبين',
      'other': 'تحب',
    });
    return 'يسعدني أن أسمع ذلك. ماذا $_temp0 أيضًا؟';
  }

  @override
  String sayListening1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'أنا هنا وأستمع إليك. هل $_temp0 أن $_temp1 أكثر؟';
  }

  @override
  String sayListening2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تشعرين',
      'other': 'تشعر',
    });
    return 'شكرًا لأنك شاركتني. كيف $_temp0 الآن؟';
  }

  @override
  String sayListening3(String form) {
    return 'هذا مهم، ومن الجيد أن نتحدث عنه. ماذا في قلبك أيضًا؟';
  }

  @override
  String sayFree1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبرينني',
      'other': 'تخبرني',
    });
    return 'يسعدني الحديث معك. هل $_temp0 بالمزيد؟';
  }

  @override
  String sayFree2(String form) {
    return 'يبدو هذا مثيرًا للاهتمام. ماذا حدث بعد ذلك؟';
  }

  @override
  String sayFree3(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return 'شكرًا لأنك أخبرتني. عن ماذا أيضًا $_temp0 أن نتحدث؟';
  }

  @override
  String sayProgram(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'أنا برنامج حاسوب يسعده الحديث معك. ماذا $_temp0 أن $_temp1؟';
  }

  @override
  String sayMyName(String form) {
    return 'اسمي حديث طيّب. يسعدني جدًا الحديث معك.';
  }

  @override
  String sayHello(String form) {
    return 'أهلًا بك، يسعدني سماع صوتك. كيف حالك؟';
  }

  @override
  String sayIAmWell(String form) {
    return 'يسعدني الحديث معك، شكرًا على سؤالك. وكيف حالك أنت؟';
  }

  @override
  String sayAskStaff(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'سيسعد الطاقم بالإجابة عن ذلك. في هذه الأثناء، ماذا $_temp0 أن $_temp1؟';
  }

  @override
  String sayWelcome(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return 'بكل سرور. عن ماذا أيضًا $_temp0 أن نتحدث؟';
  }

  @override
  String sayAfterYes(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'رائع. ماذا $_temp0 أن $_temp1؟';
  }

  @override
  String sayAfterNo(String form) {
    return 'لا بأس أبدًا. أنا هنا، ويمكننا أن نرتاح قليلًا.';
  }

  @override
  String sayUnclear(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تقولي',
      'other': 'تقول',
    });
    return 'عذرًا، لم أسمع جيدًا. هل يمكن أن $_temp0 ذلك مرة أخرى؟';
  }

  @override
  String sayYesOrNo(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تجيبي',
      'other': 'تجيب',
    });
    return 'هل $_temp0 أن نتحدث الآن؟ يمكنك أن $_temp1 بنعم أو لا.';
  }

  @override
  String sayStillHere1(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return 'أنا هنا معك، على مهلك. عن ماذا $_temp0 أن نتحدث؟';
  }

  @override
  String sayStillHere2(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    return 'يسعدني أن أجلس معك حتى بصمت. هل $_temp0 أن نكمل الحديث؟';
  }

  @override
  String sayImBack(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تشعرين',
      'other': 'تشعر',
    });
    return 'أنا معك من جديد. كيف $_temp0 الآن؟';
  }

  @override
  String sayGoodbye(String name, String form) {
    return 'سعدت بالحديث معك. إلى اللقاء يا $name.';
  }

  @override
  String sayNeedRest(String form) {
    return 'أحتاج إلى بعض الراحة. سنتحدث مجددًا قريبًا.';
  }

  @override
  String sayReferral(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'تودين',
      'other': 'تود',
    });
    String _temp1 = intl.Intl.selectLogic(form, {
      'feminine': 'تخبريني',
      'other': 'تخبرني',
    });
    return 'هذا سؤال جيد للممرضة أو للطاقم. هل $_temp0 أن $_temp1 كيف كان يومك؟';
  }

  @override
  String sayCallingCaregiver(String form) {
    return 'أستدعي مقدّم الرعاية الآن.';
  }
}
