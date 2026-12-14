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
  String get startStaff => 'الطاقم';

  @override
  String get startCoordinator => 'المركّز';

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
  String get volumeUp => 'رفع الصوت';

  @override
  String get volumeDown => 'خفض الصوت';

  @override
  String volumeLevel(int step) {
    return 'مستوى الصوت $step من 5';
  }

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
}
