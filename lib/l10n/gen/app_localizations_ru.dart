// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Добрая беседа';

  @override
  String get demo => 'Демо';

  @override
  String get demoNotice => 'Демоверсия. Вводите только вымышленные данные.';

  @override
  String get startResident => 'Устройство жильца';

  @override
  String get startStaff => 'Персонал';

  @override
  String get startCoordinator => 'Координатор';

  @override
  String get resetData => 'Сбросить демоданные';

  @override
  String get resetQuestion => 'Сбросить данные? Все изменения будут удалены.';

  @override
  String get resetDone => 'Данные сброшены';

  @override
  String get cancel => 'Отмена';

  @override
  String get chooseResident => 'Выбор жильца';

  @override
  String roomNumber(String room) {
    return 'Комната $room';
  }

  @override
  String greetingMorning(String name) {
    return 'Доброе утро, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Добрый день, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Добрый вечер, $name';
  }

  @override
  String greetingNight(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String get topicPast => 'Путешествие в прошлое';

  @override
  String get topicInterests => 'Мои интересы';

  @override
  String get topicListening => 'Просто выслушать';

  @override
  String get topicFree => 'Свободная беседа';

  @override
  String get callCaregiver => 'Позвать на помощь';

  @override
  String get volumeUp => 'Громче';

  @override
  String get volumeDown => 'Тише';

  @override
  String volumeLevel(int step) {
    return 'Громкость $step из 5';
  }

  @override
  String get companionNotReady =>
      'Беседы пока не готовы. Можно попросить помощи у персонала.';

  @override
  String alertPendingResident(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'Вызов ещё не отправлен. Нажмите, пожалуйста, кнопку вызова у кровати.',
      'other': 'Вызов ещё не отправлен. Нажмите, пожалуйста, кнопку вызова у кровати.',
    });
    return '$_temp0';
  }

  @override
  String get alertSentResident => 'Ваш вызов в списке у персонала.';

  @override
  String alertAcknowledgedResident(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'feminine': 'Сотрудник уже идёт к вам.',
      'other': 'Сотрудник уже идёт к вам.',
    });
    return '$_temp0';
  }

  @override
  String get alertHandledResident => 'Вызов выполнен.';

  @override
  String get back => 'Назад';

  @override
  String get staffBoard => 'Панель персонала';

  @override
  String get coordinatorBoard => 'Панель координатора';

  @override
  String get profilesAndConsent => 'Профили и согласия';

  @override
  String get countNoConsent => 'Без согласия';

  @override
  String get countNotToday => 'Не беседовали сегодня';

  @override
  String get openAlerts => 'Открытые вызовы';

  @override
  String get noOpenAlerts => 'Открытых вызовов нет';

  @override
  String get alertDistress => 'Бедствие';

  @override
  String get alertButton => 'Вызов кнопкой';

  @override
  String get alertSetup => 'Микрофон не работает';

  @override
  String get statusSent => 'Ожидает ответа';

  @override
  String get statusAcknowledged => 'Сотрудник в пути';

  @override
  String get statusHandled => 'Выполнен';

  @override
  String get onMyWay => 'Иду';

  @override
  String get handledAction => 'Выполнено';

  @override
  String get handledAlerts => 'Выполненные вызовы';

  @override
  String get noHandledAlerts => 'Выполненных вызовов пока нет';

  @override
  String handledAt(String time) {
    return 'Выполнен: $time';
  }

  @override
  String get residents => 'Жильцы';

  @override
  String get noResidents => 'Жильцов пока нет';

  @override
  String get addResident => 'Добавить жильца';

  @override
  String get sortLabel => 'Сортировка';

  @override
  String get sortLastConversation => 'По последней беседе';

  @override
  String get sortName => 'По имени';

  @override
  String lastConversation(String time) {
    return 'Последняя беседа: $time';
  }

  @override
  String todayAt(String time) {
    return 'сегодня, $time';
  }

  @override
  String get neverTalked => 'Бесед ещё не было';

  @override
  String get notToday => 'Сегодня бесед не было';

  @override
  String get noConsent => 'Нет согласия';

  @override
  String get residentProfile => 'Профиль жильца';

  @override
  String get newResident => 'Новый жилец';

  @override
  String get basicDetails => 'Основные данные';

  @override
  String get firstName => 'Имя';

  @override
  String get lastName => 'Фамилия';

  @override
  String get preferredName => 'Как обращаться (если не по имени)';

  @override
  String get room => 'Комната';

  @override
  String get birthYear => 'Год рождения';

  @override
  String get addressForm => 'Форма обращения';

  @override
  String get feminine => 'Женская';

  @override
  String get masculine => 'Мужская';

  @override
  String get language => 'Язык';

  @override
  String get hebrew => 'Иврит';

  @override
  String get arabic => 'Арабский';

  @override
  String get lifeStory => 'История жизни';

  @override
  String get placeOfOrigin => 'Откуда родом';

  @override
  String get occupation => 'Профессия';

  @override
  String get hobbies => 'Увлечения';

  @override
  String get favoriteTopics => 'Любимые темы';

  @override
  String get topicsToAvoid => 'Нежелательные темы';

  @override
  String get separateWithCommas => 'Через запятую, до 10';

  @override
  String get family => 'Семья';

  @override
  String get addFamilyMember => 'Добавить родственника';

  @override
  String get familyName => 'Имя';

  @override
  String get relationship => 'Кем приходится';

  @override
  String get isLiving => 'Жив';

  @override
  String get notLiving => 'Умер';

  @override
  String get remove => 'Удалить';

  @override
  String get consent => 'Согласие';

  @override
  String get consentValid => 'Согласие оформлено';

  @override
  String get consentMissing => 'Согласия нет. Начать беседу нельзя.';

  @override
  String consentWithdrawn(String date) {
    return 'Согласие отозвано $date. Начать беседу нельзя.';
  }

  @override
  String get consentFormOnFile => 'Есть подписанная форма согласия';

  @override
  String get signedBy => 'Кто подписал';

  @override
  String get signerRelationship => 'Связь с жильцом';

  @override
  String get signedOn => 'Дата подписи';

  @override
  String get recordedBy => 'Кто оформил';

  @override
  String get withdrawConsent => 'Отозвать согласие';

  @override
  String get withdrawQuestion =>
      'Отозвать согласие? Новые беседы начать будет нельзя.';

  @override
  String get save => 'Сохранить';

  @override
  String get saved => 'Сохранено';

  @override
  String get saveFailed =>
      'Не удалось сохранить. Данные остались здесь, попробуйте ещё раз.';

  @override
  String get fixErrors => 'Исправьте отмеченные поля';

  @override
  String get requiredField => 'Обязательное поле';

  @override
  String invalidYear(int year) {
    return 'Год от 1900 до $year';
  }

  @override
  String get tooManyItems => 'Не больше 10';

  @override
  String get unsavedQuestion =>
      'Есть несохранённые изменения. Выйти без сохранения?';

  @override
  String get leave => 'Выйти';

  @override
  String get notFilled => 'Не указано';
}
