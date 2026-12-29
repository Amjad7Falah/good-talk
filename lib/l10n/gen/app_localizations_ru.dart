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
  String get staffSignIn => 'Вход для персонала';

  @override
  String get email => 'Эл. почта';

  @override
  String get password => 'Пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get signOut => 'Выйти';

  @override
  String get staffUsers => 'Сотрудники';

  @override
  String get addStaffUser => 'Добавить сотрудника';

  @override
  String get staffName => 'Имя';

  @override
  String get role => 'Роль';

  @override
  String get roleCaregiver => 'Работник по уходу';

  @override
  String get roleCoordinator => 'Координатор';

  @override
  String get firstPassword => 'Первый пароль';

  @override
  String get passwordRule => 'Не менее 8 символов';

  @override
  String get emailTaken => 'Пользователь с этой эл. почтой уже есть';

  @override
  String get yourAccount => 'Ваша учётная запись';

  @override
  String get removeUser => 'Удалить';

  @override
  String removeUserQuestion(String name) {
    return 'Удалить $name? С этой учётной записью больше нельзя будет войти.';
  }

  @override
  String get userAdded => 'Сотрудник добавлен';

  @override
  String get userRemoved => 'Сотрудник удалён';

  @override
  String get roleChanged => 'Роль изменена';

  @override
  String get lastCoordinator => 'Должен остаться хотя бы один координатор';

  @override
  String get deleteResident => 'Удалить жильца';

  @override
  String deleteResidentQuestion(String name) {
    return 'Удалить все данные: $name? Профиль, согласие, разговоры и вызовы будут удалены. Отменить это нельзя.';
  }

  @override
  String get deleteForever => 'Удалить';

  @override
  String get residentDeleted => 'Данные жильца удалены';

  @override
  String get deletionRecord => 'Журнал удалений';

  @override
  String get noDeletions => 'Удалений пока нет';

  @override
  String deletionEntry(String name) {
    return 'Данные жильца удалил(а): $name';
  }

  @override
  String get deleteNotAllowed => 'Удалить жильца может только координатор';

  @override
  String get invalidEmail => 'Неверный адрес эл. почты';

  @override
  String get wrongCredentials => 'Неверная эл. почта или пароль';

  @override
  String get signInFailed => 'Сейчас войти не удалось. Попробуйте ещё раз.';

  @override
  String get noAccess => 'У вас нет доступа к этому экрану';

  @override
  String get demoSignInNotice =>
      'Демо-вход только с вымышленными учётными записями. Он не защищён.';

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

  @override
  String get conversationListening => 'Слушаю';

  @override
  String get conversationSpeaking => 'Говорю';

  @override
  String get conversationThinking => 'Минутку';

  @override
  String get goodbyeButton => 'До свидания';

  @override
  String get microphoneOff => 'Позовите сотрудника, чтобы включить беседу.';

  @override
  String sayGreetPlace(String name, String detail, String form) {
    return 'Здравствуйте, $name, я знаю, что ваш родной край: $detail. Что вы там любили?';
  }

  @override
  String sayGreetWork(String name, String detail, String form) {
    return 'Здравствуйте, $name, я знаю о вашей профессии: $detail. Что вам в ней нравилось?';
  }

  @override
  String sayGreetHobby(String name, String detail, String form) {
    return 'Здравствуйте, $name, я знаю о вашем увлечении: $detail. Что в нём самое приятное?';
  }

  @override
  String sayGreetFavorite(String name, String detail, String form) {
    return 'Здравствуйте, $name, я знаю, что вам приятна тема: $detail. Что вы хотите рассказать?';
  }

  @override
  String sayOpenPast(String name, String form) {
    return 'Здравствуйте, $name, мне приятно говорить с вами. Какое доброе воспоминание вы хотите рассказать?';
  }

  @override
  String sayOpenInterests(String name, String form) {
    return 'Здравствуйте, $name, мне приятно говорить с вами. Что вы любите делать?';
  }

  @override
  String sayOpenListening(String name, String form) {
    return 'Здравствуйте, $name, я здесь ради вас. Как вы себя чувствуете сегодня?';
  }

  @override
  String sayOpenFree(String name, String form) {
    return 'Здравствуйте, $name, мне приятно говорить с вами. О чём вы хотите поговорить?';
  }

  @override
  String sayGreetHome(String greeting, String form) {
    return '$greeting, мне приятно говорить с вами. О чём вы хотите поговорить сегодня?';
  }

  @override
  String sayChooseTopic(String form) {
    return 'Приятно вас слышать. Поговорим о прошлом, о том, что вы любите, или просто поболтаем?';
  }

  @override
  String sayTopicPlace(String detail, String form) {
    return 'Я знаю, что ваш родной край: $detail. Что вы там любили?';
  }

  @override
  String sayTopicWork(String detail, String form) {
    return 'Я знаю о вашей профессии: $detail. Что вам в ней нравилось?';
  }

  @override
  String sayTopicHobby(String detail, String form) {
    return 'Я знаю о вашем увлечении: $detail. Что в нём самое приятное?';
  }

  @override
  String sayTopicFavorite(String detail, String form) {
    return 'Я знаю, что вам приятна тема: $detail. Что вы хотите рассказать?';
  }

  @override
  String sayTopicPast(String form) {
    return 'Мне приятно послушать о прошлых днях. Каким хорошим воспоминанием вы хотите поделиться?';
  }

  @override
  String sayTopicInterests(String form) {
    return 'Мне приятно узнать, что вы любите. Чем вам нравится заниматься?';
  }

  @override
  String sayTopicListening(String form) {
    return 'Я здесь ради вас. Как вы себя чувствуете сегодня?';
  }

  @override
  String sayTopicFree(String form) {
    return 'Я здесь ради вас. Что вы хотите мне рассказать?';
  }

  @override
  String touchToTalk(String form) {
    return 'Коснитесь меня, и поговорим';
  }

  @override
  String saySea1(String form) {
    return 'Море звучит чудесно. Что вы любили там делать?';
  }

  @override
  String saySea2(String form) {
    return 'Я прямо представляю волны. Что вы чувствуете у моря?';
  }

  @override
  String sayFood1(String form) {
    return 'Звучит вкусно. Какое у вас любимое блюдо?';
  }

  @override
  String sayFood2(String form) {
    return 'Хорошая еда согревает сердце. Какие запахи кухни вы помните?';
  }

  @override
  String sayGarden1(String form) {
    return 'Как красиво, растения и цветы радуют. Какой ваш любимый цветок?';
  }

  @override
  String sayGarden2(String form) {
    return 'Приятно думать о зелёном саде. Что вы любили выращивать?';
  }

  @override
  String sayMusic1(String form) {
    return 'Музыка наполняет сердце. Какая ваша любимая песня?';
  }

  @override
  String sayMusic2(String form) {
    return 'Как здорово, песни возвращают добрые минуты. Когда вы пели или танцевали?';
  }

  @override
  String sayWork1(String form) {
    return 'Похоже, работа была важна для вас. Что вам в ней больше всего нравилось?';
  }

  @override
  String sayWork2(String form) {
    return 'Этим можно гордиться. Как проходил обычный рабочий день?';
  }

  @override
  String sayFamily1(String form) {
    return 'Слышно, как это близко вашему сердцу. Что ещё вы хотите рассказать?';
  }

  @override
  String sayFamily2(String form) {
    return 'Спасибо, что поделились. Какую добрую минуту вместе вы помните?';
  }

  @override
  String sayChildhood1(String form) {
    return 'Детство полно историй. В какие игры вы играли?';
  }

  @override
  String sayChildhood2(String form) {
    return 'Мне приятно слышать о тех днях. Как выглядело место, где вы росли?';
  }

  @override
  String sayHome1(String form) {
    return 'Дом особое место. Что вы больше всего любили в своём доме?';
  }

  @override
  String sayHome2(String form) {
    return 'Чувствуется, как дорого вам это место. Какой уголок там был самым уютным?';
  }

  @override
  String sayPastime1(String form) {
    return 'Похоже на приятное время. Как вы начали этим заниматься?';
  }

  @override
  String sayPastime2(String form) {
    return 'Хорошо, когда есть любимое дело. Что в нём самое приятное?';
  }

  @override
  String sayWeather1(String form) {
    return 'Погода влияет на настроение. Какое время года вы любите больше всего?';
  }

  @override
  String sayWeather2(String form) {
    return 'Приятно об этом говорить. Что вы любите делать в хороший день?';
  }

  @override
  String saySad1(String form) {
    return 'Спасибо, что рассказали, я здесь с вами. Хотите рассказать ещё?';
  }

  @override
  String saySad2(String form) {
    return 'Это правда нелегко, и хорошо об этом говорить. Что вас немного радует?';
  }

  @override
  String sayHappy1(String form) {
    return 'Как хорошо, я рад это слышать. Что вас порадовало?';
  }

  @override
  String sayHappy2(String form) {
    return 'Очень приятно слышать. Что ещё вы хотите рассказать?';
  }

  @override
  String sayPast1(String form) {
    return 'Какая интересная история. Что ещё вы помните о тех днях?';
  }

  @override
  String sayPast2(String form) {
    return 'Спасибо за это воспоминание. Что вы тогда чувствовали?';
  }

  @override
  String sayPast3(String form) {
    return 'Мне приятно вас слушать. Какое место из прошлого вы любите больше всего?';
  }

  @override
  String sayInterests1(String form) {
    return 'Это очень интересно. Что вам в этом приятнее всего?';
  }

  @override
  String sayInterests2(String form) {
    return 'У вас можно многому научиться. Расскажете ещё немного?';
  }

  @override
  String sayInterests3(String form) {
    return 'Мне приятно это слышать. Что ещё вы любите?';
  }

  @override
  String sayListening1(String form) {
    return 'Я здесь и слушаю вас. Хотите рассказать ещё?';
  }

  @override
  String sayListening2(String form) {
    return 'Спасибо, что поделились. Что вы чувствуете сейчас?';
  }

  @override
  String sayListening3(String form) {
    return 'Это важно, и хорошо об этом говорить. Что ещё у вас на душе?';
  }

  @override
  String sayFree1(String form) {
    return 'Мне приятно с вами говорить. Расскажете ещё?';
  }

  @override
  String sayFree2(String form) {
    return 'Звучит интересно. Что было потом?';
  }

  @override
  String sayFree3(String form) {
    return 'Спасибо, что рассказали. О чём ещё вы хотите поговорить?';
  }

  @override
  String sayProgram(String form) {
    return 'Я компьютерная программа, и мне приятно с вами говорить. Что вы хотите рассказать?';
  }

  @override
  String sayMyName(String form) {
    return 'Меня зовут Добрая беседа. Мне очень приятно с вами говорить.';
  }

  @override
  String sayHello(String form) {
    return 'Здравствуйте, рад вас слышать. Как ваши дела?';
  }

  @override
  String sayIAmWell(String form) {
    return 'Мне хорошо с вами, спасибо, что спросили. А как ваши дела?';
  }

  @override
  String sayAskStaff(String form) {
    return 'Сотрудники с радостью ответят на это. А пока, что вы хотите рассказать?';
  }

  @override
  String sayWelcome(String form) {
    return 'С большой радостью. О чём ещё вы хотите поговорить?';
  }

  @override
  String sayAfterYes(String form) {
    return 'Чудесно. Что вы хотите рассказать?';
  }

  @override
  String sayAfterNo(String form) {
    return 'Всё хорошо. Я здесь, и можно просто немного отдохнуть.';
  }

  @override
  String sayUnclear(String form) {
    return 'Извините, я не расслышал. Можете сказать это ещё раз?';
  }

  @override
  String sayYesOrNo(String form) {
    return 'Вам приятно поговорить сейчас? Можно ответить да или нет.';
  }

  @override
  String sayStillHere1(String form) {
    return 'Я здесь с вами, не торопитесь. О чём вы хотите поговорить?';
  }

  @override
  String sayStillHere2(String form) {
    return 'Мне приятно побыть с вами и в тишине. Хотите продолжить разговор?';
  }

  @override
  String sayImBack(String form) {
    return 'Я снова с вами. Как вы себя чувствуете сейчас?';
  }

  @override
  String sayGoodbye(String name, String form) {
    return 'Мне было приятно с вами поговорить. До свидания, $name.';
  }

  @override
  String sayNeedRest(String form) {
    return 'Мне нужно немного отдохнуть. Скоро поговорим снова.';
  }

  @override
  String sayReferral(String form) {
    return 'Это хороший вопрос для медсестры или персонала. Расскажете, как прошёл ваш день?';
  }

  @override
  String sayCallingCaregiver(String form) {
    return 'Я зову сотрудника прямо сейчас.';
  }
}
