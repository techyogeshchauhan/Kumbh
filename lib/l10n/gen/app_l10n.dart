import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_l10n_en.dart';
import 'app_l10n_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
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
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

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
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @accountYatriLogin.
  ///
  /// In hi, this message translates to:
  /// **'यात्री साइन इन'**
  String get accountYatriLogin;

  /// No description provided for @accountStaffLogin.
  ///
  /// In hi, this message translates to:
  /// **'स्टाफ साइन इन'**
  String get accountStaffLogin;

  /// No description provided for @accountRegister.
  ///
  /// In hi, this message translates to:
  /// **'यात्री खाता बनाएँ'**
  String get accountRegister;

  /// No description provided for @accountYatriEntry.
  ///
  /// In hi, this message translates to:
  /// **'यात्री साइन इन / पंजीकरण'**
  String get accountYatriEntry;

  /// No description provided for @accountTitle.
  ///
  /// In hi, this message translates to:
  /// **'मेरा खाता'**
  String get accountTitle;

  /// No description provided for @accountEmail.
  ///
  /// In hi, this message translates to:
  /// **'ईमेल पता'**
  String get accountEmail;

  /// No description provided for @accountName.
  ///
  /// In hi, this message translates to:
  /// **'पूरा नाम'**
  String get accountName;

  /// No description provided for @accountPassword.
  ///
  /// In hi, this message translates to:
  /// **'पासवर्ड'**
  String get accountPassword;

  /// No description provided for @accountShowPassword.
  ///
  /// In hi, this message translates to:
  /// **'पासवर्ड दिखाएँ'**
  String get accountShowPassword;

  /// No description provided for @accountHidePassword.
  ///
  /// In hi, this message translates to:
  /// **'पासवर्ड छिपाएँ'**
  String get accountHidePassword;

  /// No description provided for @accountNewPassword.
  ///
  /// In hi, this message translates to:
  /// **'नया पासवर्ड'**
  String get accountNewPassword;

  /// No description provided for @accountPasswordLength.
  ///
  /// In hi, this message translates to:
  /// **'कम से कम 15 अक्षर रखें।'**
  String get accountPasswordLength;

  /// No description provided for @accountForgot.
  ///
  /// In hi, this message translates to:
  /// **'पासवर्ड भूल गए?'**
  String get accountForgot;

  /// No description provided for @accountSend.
  ///
  /// In hi, this message translates to:
  /// **'ईमेल कोड भेजें'**
  String get accountSend;

  /// No description provided for @accountResendCode.
  ///
  /// In hi, this message translates to:
  /// **'ईमेल कोड फिर भेजें'**
  String get accountResendCode;

  /// No description provided for @accountSendCodeFirst.
  ///
  /// In hi, this message translates to:
  /// **'पहले इस ईमेल पते पर कोड भेजें।'**
  String get accountSendCodeFirst;

  /// No description provided for @accountRequestNewCode.
  ///
  /// In hi, this message translates to:
  /// **'नया ईमेल कोड मँगाएँ और फिर प्रयास करें।'**
  String get accountRequestNewCode;

  /// No description provided for @accountCode.
  ///
  /// In hi, this message translates to:
  /// **'छह अंकों का कोड'**
  String get accountCode;

  /// No description provided for @accountVerify.
  ///
  /// In hi, this message translates to:
  /// **'कोड सत्यापित करें'**
  String get accountVerify;

  /// No description provided for @accountCodeSent.
  ///
  /// In hi, this message translates to:
  /// **'पात्र ईमेल पते पर कोड भेजा जाएगा।'**
  String get accountCodeSent;

  /// No description provided for @accountPhoto.
  ///
  /// In hi, this message translates to:
  /// **'फोटो लें'**
  String get accountPhoto;

  /// No description provided for @accountRetake.
  ///
  /// In hi, this message translates to:
  /// **'फोटो फिर लें'**
  String get accountRetake;

  /// No description provided for @accountPhotoRequired.
  ///
  /// In hi, this message translates to:
  /// **'जारी रखने के लिए कैमरे से फोटो लें।'**
  String get accountPhotoRequired;

  /// No description provided for @accountPhotoError.
  ///
  /// In hi, this message translates to:
  /// **'कैमरा उपलब्ध नहीं है। अनुमति जाँचें और फिर प्रयास करें।'**
  String get accountPhotoError;

  /// No description provided for @accountSubmit.
  ///
  /// In hi, this message translates to:
  /// **'जारी रखें'**
  String get accountSubmit;

  /// No description provided for @accountSignOut.
  ///
  /// In hi, this message translates to:
  /// **'साइन आउट'**
  String get accountSignOut;

  /// No description provided for @accountDone.
  ///
  /// In hi, this message translates to:
  /// **'सहेजा गया। जारी रखने के लिए साइन इन करें।'**
  String get accountDone;

  /// No description provided for @accountError.
  ///
  /// In hi, this message translates to:
  /// **'अनुरोध पूरा नहीं हुआ। विवरण जाँचें और फिर प्रयास करें।'**
  String get accountError;

  /// No description provided for @accountUnavailable.
  ///
  /// In hi, this message translates to:
  /// **'खाता सेवा उपलब्ध नहीं है। ऑनलाइन होने पर फिर प्रयास करें।'**
  String get accountUnavailable;

  /// No description provided for @accountThrottle.
  ///
  /// In hi, this message translates to:
  /// **'बहुत अधिक प्रयास हुए। कुछ देर बाद प्रयास करें।'**
  String get accountThrottle;

  /// No description provided for @accountSetup.
  ///
  /// In hi, this message translates to:
  /// **'यह कुंजी अपने ऑथेंटिकेटर ऐप में जोड़ें और उसका मौजूदा कोड भरें।'**
  String get accountSetup;

  /// No description provided for @accountCentral.
  ///
  /// In hi, this message translates to:
  /// **'केंद्रीय स्टाफ खाता'**
  String get accountCentral;

  /// No description provided for @accountShift.
  ///
  /// In hi, this message translates to:
  /// **'ड्यूटी का स्थान साझा करें'**
  String get accountShift;

  /// No description provided for @accountShiftExplain.
  ///
  /// In hi, this message translates to:
  /// **'साझा करना चालू होने पर अधिकृत कर्मचारी आपका लाइव स्थान देख सकते हैं। आप किसी भी समय साझा करना रोक सकते हैं।'**
  String get accountShiftExplain;

  /// No description provided for @accountWorkspace.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र कार्यक्षेत्र खोलें'**
  String get accountWorkspace;

  /// No description provided for @accountAndroid.
  ///
  /// In hi, this message translates to:
  /// **'लाइव स्थान साझा करना एंड्रॉइड ऐप में उपलब्ध है।'**
  String get accountAndroid;

  /// No description provided for @accountProfilePhotoNotice.
  ///
  /// In hi, this message translates to:
  /// **'आपकी पंजीकरण फोटो अधिकृत सुपर एडमिन देख सकते हैं। साइन इन की फोटो जाँच के बाद हटा दी जाती है।'**
  String get accountProfilePhotoNotice;

  /// No description provided for @centreOverview.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र की स्थिति'**
  String get centreOverview;

  /// No description provided for @workspaceSettings.
  ///
  /// In hi, this message translates to:
  /// **'सेटिंग्स'**
  String get workspaceSettings;

  /// No description provided for @settingsRole.
  ///
  /// In hi, this message translates to:
  /// **'भूमिका'**
  String get settingsRole;

  /// No description provided for @saveSettings.
  ///
  /// In hi, this message translates to:
  /// **'सहेजें'**
  String get saveSettings;

  /// No description provided for @navigation.
  ///
  /// In hi, this message translates to:
  /// **'नेविगेशन'**
  String get navigation;

  /// No description provided for @handoverProcess.
  ///
  /// In hi, this message translates to:
  /// **'सौंपने की प्रक्रिया'**
  String get handoverProcess;

  /// No description provided for @accessLog.
  ///
  /// In hi, this message translates to:
  /// **'ऑपरेटर गतिविधि'**
  String get accessLog;

  /// No description provided for @operatorName.
  ///
  /// In hi, this message translates to:
  /// **'ऑपरेटर का नाम'**
  String get operatorName;

  /// No description provided for @passphrase.
  ///
  /// In hi, this message translates to:
  /// **'पासफ़्रेज़'**
  String get passphrase;

  /// No description provided for @signOutControl.
  ///
  /// In hi, this message translates to:
  /// **'साइन आउट करें'**
  String get signOutControl;

  /// No description provided for @loginFailed.
  ///
  /// In hi, this message translates to:
  /// **'प्रवेश विफल। अपना नाम, पासफ़्रेज़ और नेटवर्क जाँचें।'**
  String get loginFailed;

  /// No description provided for @liveMap.
  ///
  /// In hi, this message translates to:
  /// **'लाइव मानचित्र'**
  String get liveMap;

  /// No description provided for @liveSessions.
  ///
  /// In hi, this message translates to:
  /// **'लाइव सत्र'**
  String get liveSessions;

  /// No description provided for @staleSessions.
  ///
  /// In hi, this message translates to:
  /// **'अंतिम बार देखा गया'**
  String get staleSessions;

  /// No description provided for @openCentres.
  ///
  /// In hi, this message translates to:
  /// **'सत्यापित खुले केंद्र'**
  String get openCentres;

  /// No description provided for @waitingFix.
  ///
  /// In hi, this message translates to:
  /// **'जीपीएस की प्रतीक्षा'**
  String get waitingFix;

  /// No description provided for @feedTime.
  ///
  /// In hi, this message translates to:
  /// **'अंतिम अपडेट'**
  String get feedTime;

  /// No description provided for @disconnected.
  ///
  /// In hi, this message translates to:
  /// **'संपर्क टूटा · फिर जुड़ रहा है'**
  String get disconnected;

  /// No description provided for @manageCentres.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र प्रबंधन'**
  String get manageCentres;

  /// No description provided for @newCentre.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र जोड़ें'**
  String get newCentre;

  /// No description provided for @entrance.
  ///
  /// In hi, this message translates to:
  /// **'प्रवेश द्वार'**
  String get entrance;

  /// No description provided for @openCentre.
  ///
  /// In hi, this message translates to:
  /// **'खुला'**
  String get openCentre;

  /// No description provided for @closedCentre.
  ///
  /// In hi, this message translates to:
  /// **'बंद'**
  String get closedCentre;

  /// No description provided for @illustrative.
  ///
  /// In hi, this message translates to:
  /// **'सांकेतिक प्रवेश'**
  String get illustrative;

  /// No description provided for @verifiedEntrance.
  ///
  /// In hi, this message translates to:
  /// **'सत्यापित प्रवेश'**
  String get verifiedEntrance;

  /// No description provided for @sectorLabel.
  ///
  /// In hi, this message translates to:
  /// **'सेक्टर'**
  String get sectorLabel;

  /// No description provided for @landmarkLabel.
  ///
  /// In hi, this message translates to:
  /// **'प्रवेश का संकेत'**
  String get landmarkLabel;

  /// No description provided for @hoursLabel.
  ///
  /// In hi, this message translates to:
  /// **'खुलने का समय'**
  String get hoursLabel;

  /// No description provided for @publishCentre.
  ///
  /// In hi, this message translates to:
  /// **'प्रवेश प्रकाशित करें'**
  String get publishCentre;

  /// No description provided for @reviewCentre.
  ///
  /// In hi, this message translates to:
  /// **'प्रवेश की समीक्षा'**
  String get reviewCentre;

  /// No description provided for @invalidFields.
  ///
  /// In hi, this message translates to:
  /// **'आईडी, दोनों नाम और निर्देशांक जाँचें।'**
  String get invalidFields;

  /// No description provided for @mapView.
  ///
  /// In hi, this message translates to:
  /// **'नक्शा'**
  String get mapView;

  /// No description provided for @listView.
  ///
  /// In hi, this message translates to:
  /// **'सूची'**
  String get listView;

  /// No description provided for @cachedDirectory.
  ///
  /// In hi, this message translates to:
  /// **'ऑफ़लाइन सूची · स्थिति बदल सकती है'**
  String get cachedDirectory;

  /// No description provided for @sampleDirectory.
  ///
  /// In hi, this message translates to:
  /// **'सांकेतिक केंद्र सूची'**
  String get sampleDirectory;

  /// No description provided for @liveUnverifiedDirectory.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र सूची · प्रवेश का सत्यापन बाकी है'**
  String get liveUnverifiedDirectory;

  /// No description provided for @nearestWalk.
  ///
  /// In hi, this message translates to:
  /// **'पैदल निकटतम खुला केंद्र'**
  String get nearestWalk;

  /// No description provided for @walkingDirections.
  ///
  /// In hi, this message translates to:
  /// **'पैदल मार्ग'**
  String get walkingDirections;

  /// No description provided for @myLocation.
  ///
  /// In hi, this message translates to:
  /// **'मेरा स्थान लें'**
  String get myLocation;

  /// No description provided for @manualOrigin.
  ///
  /// In hi, this message translates to:
  /// **'किसी स्थल से शुरू करें'**
  String get manualOrigin;

  /// No description provided for @gpsUnavailable.
  ///
  /// In hi, this message translates to:
  /// **'स्थान उपलब्ध नहीं है। अनुमति और जीपीएस जाँचें या कोई स्थल चुनें।'**
  String get gpsUnavailable;

  /// No description provided for @weakGps.
  ///
  /// In hi, this message translates to:
  /// **'स्थान अनुमानित है। बेहतर संकेत की प्रतीक्षा करें या कोई स्थल चुनें।'**
  String get weakGps;

  /// No description provided for @noRoute.
  ///
  /// In hi, this message translates to:
  /// **'वर्तमान पैदल मार्ग उपलब्ध नहीं है। प्रवेश का संकेत देखें या कोई दूसरा प्रारंभ स्थल चुनें।'**
  String get noRoute;

  /// No description provided for @walkingStep.
  ///
  /// In hi, this message translates to:
  /// **'{path} से {destination} की ओर {metres} मीटर चलें।'**
  String walkingStep(int metres, String path, String destination);

  /// No description provided for @routeStart.
  ///
  /// In hi, this message translates to:
  /// **'{landmark} से चलना शुरू करें।'**
  String routeStart(String landmark);

  /// No description provided for @arrivedAt.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र के प्रवेश पर'**
  String get arrivedAt;

  /// No description provided for @shareLocation.
  ///
  /// In hi, this message translates to:
  /// **'लाइव स्थान साझा करें'**
  String get shareLocation;

  /// No description provided for @shareExplain.
  ///
  /// In hi, this message translates to:
  /// **'क्या इस फ़ोन का स्थान 30 मिनट के लिए अधिकृत कर्मचारियों से साझा करें? आप कभी भी बंद कर सकते हैं। मार्ग के लिए साझा करना ज़रूरी नहीं है।'**
  String get shareExplain;

  /// No description provided for @stopLocation.
  ///
  /// In hi, this message translates to:
  /// **'स्थान साझा करना बंद करें'**
  String get stopLocation;

  /// No description provided for @assistanceCode.
  ///
  /// In hi, this message translates to:
  /// **'सहायता कोड'**
  String get assistanceCode;

  /// No description provided for @untilTime.
  ///
  /// In hi, this message translates to:
  /// **'साझा करने का अंतिम समय'**
  String get untilTime;

  /// No description provided for @delayedLocation.
  ///
  /// In hi, this message translates to:
  /// **'अपडेट में देरी'**
  String get delayedLocation;

  /// No description provided for @sharingEnded.
  ///
  /// In hi, this message translates to:
  /// **'साझा करना समाप्त'**
  String get sharingEnded;

  /// No description provided for @sharingFailed.
  ///
  /// In hi, this message translates to:
  /// **'साझा करना शुरू नहीं हुआ। नेटवर्क और सूचना अनुमति जाँचें।'**
  String get sharingFailed;

  /// No description provided for @searchCode.
  ///
  /// In hi, this message translates to:
  /// **'सहायता कोड खोजें'**
  String get searchCode;

  /// No description provided for @allSessions.
  ///
  /// In hi, this message translates to:
  /// **'सभी सत्र'**
  String get allSessions;

  /// No description provided for @noVisible.
  ///
  /// In hi, this message translates to:
  /// **'इस दृश्य में कोई सत्र नहीं'**
  String get noVisible;

  /// No description provided for @followSession.
  ///
  /// In hi, this message translates to:
  /// **'अनुसरण करें'**
  String get followSession;

  /// No description provided for @releaseSession.
  ///
  /// In hi, this message translates to:
  /// **'अनुसरण बंद करें'**
  String get releaseSession;

  /// No description provided for @refreshMap.
  ///
  /// In hi, this message translates to:
  /// **'सूची ताज़ा करें'**
  String get refreshMap;

  /// No description provided for @accuracyLabel.
  ///
  /// In hi, this message translates to:
  /// **'अनुमानित सटीकता'**
  String get accuracyLabel;

  /// No description provided for @metreUnit.
  ///
  /// In hi, this message translates to:
  /// **'मी'**
  String get metreUnit;

  /// No description provided for @minuteUnit.
  ///
  /// In hi, this message translates to:
  /// **'मिनट'**
  String get minuteUnit;

  /// No description provided for @pickedCentre.
  ///
  /// In hi, this message translates to:
  /// **'चुना हुआ केंद्र'**
  String get pickedCentre;

  /// No description provided for @noCentres.
  ///
  /// In hi, this message translates to:
  /// **'कोई केंद्र नहीं मिला'**
  String get noCentres;

  /// No description provided for @closeMap.
  ///
  /// In hi, this message translates to:
  /// **'बंद करें'**
  String get closeMap;

  /// No description provided for @kmUnit.
  ///
  /// In hi, this message translates to:
  /// **'किमी'**
  String get kmUnit;

  /// No description provided for @airDistance.
  ///
  /// In hi, this message translates to:
  /// **'अनुमानित सीधी दूरी'**
  String get airDistance;

  /// No description provided for @weakFeed.
  ///
  /// In hi, this message translates to:
  /// **'स्थान सेवा उपलब्ध नहीं है'**
  String get weakFeed;

  /// No description provided for @editCentre.
  ///
  /// In hi, this message translates to:
  /// **'प्रवेश संपादित करें'**
  String get editCentre;

  /// No description provided for @signedOperator.
  ///
  /// In hi, this message translates to:
  /// **'ऑपरेटर'**
  String get signedOperator;

  /// No description provided for @mapScope.
  ///
  /// In hi, this message translates to:
  /// **'मानचित्र क्षेत्र'**
  String get mapScope;

  /// No description provided for @allSectors.
  ///
  /// In hi, this message translates to:
  /// **'सभी सेक्टर'**
  String get allSectors;

  /// No description provided for @allKendras.
  ///
  /// In hi, this message translates to:
  /// **'सभी केंद्र'**
  String get allKendras;

  /// No description provided for @feedStatus.
  ///
  /// In hi, this message translates to:
  /// **'फ़ीड की स्थिति'**
  String get feedStatus;

  /// No description provided for @lastFix.
  ///
  /// In hi, this message translates to:
  /// **'अंतिम जीपीएस स्थान'**
  String get lastFix;

  /// No description provided for @verifiedOnly.
  ///
  /// In hi, this message translates to:
  /// **'पैदल मार्ग के लिए सत्यापित खुला प्रवेश आवश्यक है।'**
  String get verifiedOnly;

  /// No description provided for @latitudeLabel.
  ///
  /// In hi, this message translates to:
  /// **'अक्षांश'**
  String get latitudeLabel;

  /// No description provided for @longitudeLabel.
  ///
  /// In hi, this message translates to:
  /// **'देशांतर'**
  String get longitudeLabel;

  /// No description provided for @kendraIdLabel.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र आईडी'**
  String get kendraIdLabel;

  /// No description provided for @viewNetwork.
  ///
  /// In hi, this message translates to:
  /// **'प्रकाशित पैदल मार्ग'**
  String get viewNetwork;

  /// No description provided for @nodesLabel.
  ///
  /// In hi, this message translates to:
  /// **'स्थल'**
  String get nodesLabel;

  /// No description provided for @changeOrigin.
  ///
  /// In hi, this message translates to:
  /// **'प्रारंभ स्थल बदलें'**
  String get changeOrigin;

  /// No description provided for @clearRoute.
  ///
  /// In hi, this message translates to:
  /// **'मार्ग बंद करें'**
  String get clearRoute;

  /// No description provided for @sharePending.
  ///
  /// In hi, this message translates to:
  /// **'स्थान साझा करना शुरू हो रहा है…'**
  String get sharePending;

  /// No description provided for @caseLocal.
  ///
  /// In hi, this message translates to:
  /// **'केस के आँकड़े कर्मचारी के उपकरण पर उपलब्ध हैं।'**
  String get caseLocal;

  /// No description provided for @appTitle.
  ///
  /// In hi, this message translates to:
  /// **'Kumbh Help 2027'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In hi, this message translates to:
  /// **'हरिद्वार कुंभ · खोया-पाया केंद्र · डेमो'**
  String get appSubtitle;

  /// No description provided for @sampleData.
  ///
  /// In hi, this message translates to:
  /// **'नमूना डेटा'**
  String get sampleData;

  /// No description provided for @footerNote.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया रिकॉर्ड और डेमो SMS इसी उपकरण पर रहते हैं। मार्ग बताने के लिए सेवा आपके शुरुआती स्थान का उपयोग करती है। लाइव स्थान साझा करने पर अधिकृत कर्मचारी आपका स्थान देख सकते हैं।'**
  String get footerNote;

  /// No description provided for @resetDemo.
  ///
  /// In hi, this message translates to:
  /// **'डेमो डेटा फिर से शुरू करें'**
  String get resetDemo;

  /// No description provided for @resetConfirm.
  ///
  /// In hi, this message translates to:
  /// **'सारी नई एंट्री और फ़ोटो मिट जाएँगी और नमूना डेटा वापस आ जाएगा।'**
  String get resetConfirm;

  /// No description provided for @resetDone.
  ///
  /// In hi, this message translates to:
  /// **'डेमो डेटा फिर से शुरू'**
  String get resetDone;

  /// No description provided for @cancel.
  ///
  /// In hi, this message translates to:
  /// **'रद्द करें'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In hi, this message translates to:
  /// **'बंद करें'**
  String get close;

  /// No description provided for @saveFailed.
  ///
  /// In hi, this message translates to:
  /// **'दर्ज नहीं हो पाया, फिर कोशिश करें।'**
  String get saveFailed;

  /// No description provided for @showNumber.
  ///
  /// In hi, this message translates to:
  /// **'नंबर दिखाएँ'**
  String get showNumber;

  /// No description provided for @hideNumber.
  ///
  /// In hi, this message translates to:
  /// **'नंबर छिपाएँ'**
  String get hideNumber;

  /// No description provided for @roleLabel.
  ///
  /// In hi, this message translates to:
  /// **'उपयोगकर्ता'**
  String get roleLabel;

  /// No description provided for @roleStaff.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र कर्मचारी'**
  String get roleStaff;

  /// No description provided for @rolePublic.
  ///
  /// In hi, this message translates to:
  /// **'यात्री'**
  String get rolePublic;

  /// No description provided for @roleStaffHint.
  ///
  /// In hi, this message translates to:
  /// **'मिला सामान या व्यक्ति दर्ज करें, मिलान देखें, सत्यापन करके सौंपें'**
  String get roleStaffHint;

  /// No description provided for @rolePublicHint.
  ///
  /// In hi, this message translates to:
  /// **'मिला सामान देखें, खोया दर्ज करें, अपनी रिपोर्ट देखें'**
  String get rolePublicHint;

  /// No description provided for @yourKendraLabel.
  ///
  /// In hi, this message translates to:
  /// **'आपका केंद्र'**
  String get yourKendraLabel;

  /// No description provided for @yourKendra.
  ///
  /// In hi, this message translates to:
  /// **'आपका केंद्र: {name}'**
  String yourKendra(String name);

  /// No description provided for @kendraChanged.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र बदला: {name}'**
  String kendraChanged(String name);

  /// No description provided for @kendraWeb.
  ///
  /// In hi, this message translates to:
  /// **'ऑनलाइन / ऐप'**
  String get kendraWeb;

  /// No description provided for @kendraFull.
  ///
  /// In hi, this message translates to:
  /// **'{name} ({id})'**
  String kendraFull(String name, String id);

  /// No description provided for @tabDash.
  ///
  /// In hi, this message translates to:
  /// **'डैशबोर्ड'**
  String get tabDash;

  /// No description provided for @tabFound.
  ///
  /// In hi, this message translates to:
  /// **'मिला: दर्ज करें'**
  String get tabFound;

  /// No description provided for @tabLost.
  ///
  /// In hi, this message translates to:
  /// **'खोया: रिपोर्ट'**
  String get tabLost;

  /// No description provided for @tabMatch.
  ///
  /// In hi, this message translates to:
  /// **'मिलान'**
  String get tabMatch;

  /// No description provided for @tabVerify.
  ///
  /// In hi, this message translates to:
  /// **'सत्यापन व सौंपना'**
  String get tabVerify;

  /// No description provided for @tabRecs.
  ///
  /// In hi, this message translates to:
  /// **'रजिस्टर'**
  String get tabRecs;

  /// No description provided for @tabBand.
  ///
  /// In hi, this message translates to:
  /// **'बच्चों का QR बैंड'**
  String get tabBand;

  /// No description provided for @tabPSearch.
  ///
  /// In hi, this message translates to:
  /// **'मिला सामान देखें'**
  String get tabPSearch;

  /// No description provided for @tabPReport.
  ///
  /// In hi, this message translates to:
  /// **'खोया दर्ज करें'**
  String get tabPReport;

  /// No description provided for @tabPTrack.
  ///
  /// In hi, this message translates to:
  /// **'अपनी रिपोर्ट देखें'**
  String get tabPTrack;

  /// No description provided for @tabPKendra.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र कहाँ हैं'**
  String get tabPKendra;

  /// No description provided for @catName.
  ///
  /// In hi, this message translates to:
  /// **'{cat, select, bag{बैग / अटैची} purse{पर्स / बटुआ} mobile{मोबाइल} docs{कागज़ात / ID} jewel{गहने} keys{चाबी} clothes{कपड़े / जूते} other{अन्य}}'**
  String catName(String cat);

  /// No description provided for @colorName.
  ///
  /// In hi, this message translates to:
  /// **'{color, select, red{लाल} blue{नीला} green{हरा} black{काला} white{सफ़ेद} yellow{पीला / सुनहरा} brown{भूरा} grey{ग्रे / चाँदी} pink{गुलाबी} orange{नारंगी} multi{कई रंग} other{}}'**
  String colorName(String color);

  /// No description provided for @personLabel.
  ///
  /// In hi, this message translates to:
  /// **'{group, select, boy{बालक} girl{बालिका} oldMan{बुज़ुर्ग पुरुष} oldWoman{बुज़ुर्ग महिला} woman{महिला} other{पुरुष}}'**
  String personLabel(String group);

  /// No description provided for @titlePersonAge.
  ///
  /// In hi, this message translates to:
  /// **'{label}, लगभग {age} वर्ष'**
  String titlePersonAge(String label, int age);

  /// No description provided for @idTypeName.
  ///
  /// In hi, this message translates to:
  /// **'{type, select, aadhaar{आधार} voter{वोटर ID} driving{ड्राइविंग लाइसेंस} ration{राशन कार्ड} other{अन्य सरकारी ID}}'**
  String idTypeName(String type);

  /// No description provided for @statusStoredItem.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र पर जमा'**
  String get statusStoredItem;

  /// No description provided for @statusStoredPerson.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र पर सुरक्षित'**
  String get statusStoredPerson;

  /// No description provided for @statusReturnedItem.
  ///
  /// In hi, this message translates to:
  /// **'सौंपा गया'**
  String get statusReturnedItem;

  /// No description provided for @statusReturnedPerson.
  ///
  /// In hi, this message translates to:
  /// **'परिवार से मिलाया'**
  String get statusReturnedPerson;

  /// No description provided for @statusThana.
  ///
  /// In hi, this message translates to:
  /// **'थाने/मालखाने भेजा'**
  String get statusThana;

  /// No description provided for @statusOpen.
  ///
  /// In hi, this message translates to:
  /// **'खोज जारी'**
  String get statusOpen;

  /// No description provided for @statusClosed.
  ///
  /// In hi, this message translates to:
  /// **'मिल गया'**
  String get statusClosed;

  /// No description provided for @recName.
  ///
  /// In hi, this message translates to:
  /// **'नाम: {name}'**
  String recName(String name);

  /// No description provided for @recClothes.
  ///
  /// In hi, this message translates to:
  /// **'कपड़े: {clothes}'**
  String recClothes(String clothes);

  /// No description provided for @recLastSeen.
  ///
  /// In hi, this message translates to:
  /// **'आख़िरी बार देखा: {place} · {time}'**
  String recLastSeen(String place, String time);

  /// No description provided for @recFoundAt.
  ///
  /// In hi, this message translates to:
  /// **'मिला: {place} · {time}'**
  String recFoundAt(String place, String time);

  /// No description provided for @recKendra.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र: {kendra}'**
  String recKendra(String kendra);

  /// No description provided for @recRack.
  ///
  /// In hi, this message translates to:
  /// **'रैक {rack}'**
  String recRack(String rack);

  /// No description provided for @recRegisteredAt.
  ///
  /// In hi, this message translates to:
  /// **'दर्ज: {kendra}'**
  String recRegisteredAt(String kendra);

  /// No description provided for @recReportBy.
  ///
  /// In hi, this message translates to:
  /// **'रिपोर्ट: {name} · {mobile}'**
  String recReportBy(String name, String mobile);

  /// No description provided for @recDepositedBy.
  ///
  /// In hi, this message translates to:
  /// **'जमा किया: {name}'**
  String recDepositedBy(String name);

  /// No description provided for @agoMinutes.
  ///
  /// In hi, this message translates to:
  /// **'{n} मिनट पहले'**
  String agoMinutes(int n);

  /// No description provided for @agoHours.
  ///
  /// In hi, this message translates to:
  /// **'{n} घंटे पहले'**
  String agoHours(int n);

  /// No description provided for @agoDays.
  ///
  /// In hi, this message translates to:
  /// **'{n} दिन पहले'**
  String agoDays(int n);

  /// No description provided for @waitingSince.
  ///
  /// In hi, this message translates to:
  /// **'{ago} से'**
  String waitingSince(String ago);

  /// No description provided for @whyToken.
  ///
  /// In hi, this message translates to:
  /// **'QR बैंड टोकन एक'**
  String get whyToken;

  /// No description provided for @whyCategory.
  ///
  /// In hi, this message translates to:
  /// **'श्रेणी एक'**
  String get whyCategory;

  /// No description provided for @whyColor.
  ///
  /// In hi, this message translates to:
  /// **'रंग मिला'**
  String get whyColor;

  /// No description provided for @whyAge.
  ///
  /// In hi, this message translates to:
  /// **'उम्र मिलती'**
  String get whyAge;

  /// No description provided for @whyWords.
  ///
  /// In hi, this message translates to:
  /// **'शब्द: {words}'**
  String whyWords(String words);

  /// No description provided for @whyTime.
  ///
  /// In hi, this message translates to:
  /// **'समय ठीक'**
  String get whyTime;

  /// No description provided for @whyPlace.
  ///
  /// In hi, this message translates to:
  /// **'पास की जगह'**
  String get whyPlace;

  /// No description provided for @scoreLine.
  ///
  /// In hi, this message translates to:
  /// **'{score}% · {why}'**
  String scoreLine(int score, String why);

  /// No description provided for @flowFound.
  ///
  /// In hi, this message translates to:
  /// **'मिला'**
  String get flowFound;

  /// No description provided for @flowTagged.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र पर दर्ज + टैग'**
  String get flowTagged;

  /// No description provided for @flowMatched.
  ///
  /// In hi, this message translates to:
  /// **'अपने आप मिलान'**
  String get flowMatched;

  /// No description provided for @flowVerified.
  ///
  /// In hi, this message translates to:
  /// **'OTP + पहचान + ID'**
  String get flowVerified;

  /// No description provided for @flowReturned.
  ///
  /// In hi, this message translates to:
  /// **'सौंपा, रसीद'**
  String get flowReturned;

  /// No description provided for @statWaiting.
  ///
  /// In hi, this message translates to:
  /// **'प्रतीक्षारत लोग'**
  String get statWaiting;

  /// No description provided for @statItems.
  ///
  /// In hi, this message translates to:
  /// **'जमा सामान'**
  String get statItems;

  /// No description provided for @statOpen.
  ///
  /// In hi, this message translates to:
  /// **'खुली रिपोर्ट'**
  String get statOpen;

  /// No description provided for @statMatches.
  ///
  /// In hi, this message translates to:
  /// **'संभावित मिलान'**
  String get statMatches;

  /// No description provided for @statReturned.
  ///
  /// In hi, this message translates to:
  /// **'24 घंटे में सौंपे'**
  String get statReturned;

  /// No description provided for @dashWaitingTitle.
  ///
  /// In hi, this message translates to:
  /// **'केंद्रों पर इंतज़ार कर रहे लोग'**
  String get dashWaitingTitle;

  /// No description provided for @dashWaitingEmpty.
  ///
  /// In hi, this message translates to:
  /// **'अभी कोई नहीं।'**
  String get dashWaitingEmpty;

  /// No description provided for @dashMatchesTitle.
  ///
  /// In hi, this message translates to:
  /// **'नए संभावित मिलान'**
  String get dashMatchesTitle;

  /// No description provided for @dashMatchesEmpty.
  ///
  /// In hi, this message translates to:
  /// **'कोई नया मिलान नहीं।'**
  String get dashMatchesEmpty;

  /// No description provided for @dashPerKendraTitle.
  ///
  /// In hi, this message translates to:
  /// **'हर केंद्र पर जमा (सामान + लोग)'**
  String get dashPerKendraTitle;

  /// No description provided for @dashPerKendraNote.
  ///
  /// In hi, this message translates to:
  /// **'सभी {count} केंद्र एक ही रजिस्टर देखते हैं, इसलिए हरिद्वार में खोई चीज़ ऋषिकेश के केंद्र पर भी दिख जाती है।'**
  String dashPerKendraNote(int count);

  /// No description provided for @verifyShort.
  ///
  /// In hi, this message translates to:
  /// **'सत्यापन'**
  String get verifyShort;

  /// No description provided for @subItem.
  ///
  /// In hi, this message translates to:
  /// **'सामान'**
  String get subItem;

  /// No description provided for @subPersonFound.
  ///
  /// In hi, this message translates to:
  /// **'व्यक्ति / बच्चा मिला'**
  String get subPersonFound;

  /// No description provided for @subPersonLost.
  ///
  /// In hi, this message translates to:
  /// **'व्यक्ति / बच्चा खोया'**
  String get subPersonLost;

  /// No description provided for @fCat.
  ///
  /// In hi, this message translates to:
  /// **'सामान का प्रकार'**
  String get fCat;

  /// No description provided for @fColor.
  ///
  /// In hi, this message translates to:
  /// **'रंग'**
  String get fColor;

  /// No description provided for @fColorPick.
  ///
  /// In hi, this message translates to:
  /// **'— रंग चुनें —'**
  String get fColorPick;

  /// No description provided for @fBrand.
  ///
  /// In hi, this message translates to:
  /// **'कंपनी / निशान'**
  String get fBrand;

  /// No description provided for @fBrandHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे VIP, Redmi, टूटा हैंडल'**
  String get fBrandHint;

  /// No description provided for @fPnameFound.
  ///
  /// In hi, this message translates to:
  /// **'नाम (अगर बता पाए)'**
  String get fPnameFound;

  /// No description provided for @fPnameLost.
  ///
  /// In hi, this message translates to:
  /// **'खोए व्यक्ति का नाम'**
  String get fPnameLost;

  /// No description provided for @fAge.
  ///
  /// In hi, this message translates to:
  /// **'उम्र (लगभग)'**
  String get fAge;

  /// No description provided for @fGender.
  ///
  /// In hi, this message translates to:
  /// **'लिंग'**
  String get fGender;

  /// No description provided for @fGenderPick.
  ///
  /// In hi, this message translates to:
  /// **'— चुनें —'**
  String get fGenderPick;

  /// No description provided for @fGenderM.
  ///
  /// In hi, this message translates to:
  /// **'पुरुष / बालक'**
  String get fGenderM;

  /// No description provided for @fGenderF.
  ///
  /// In hi, this message translates to:
  /// **'महिला / बालिका'**
  String get fGenderF;

  /// No description provided for @fClothes.
  ///
  /// In hi, this message translates to:
  /// **'कपड़े'**
  String get fClothes;

  /// No description provided for @fClothesHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे लाल स्वेटर, नीली पैंट'**
  String get fClothesHint;

  /// No description provided for @fToken.
  ///
  /// In hi, this message translates to:
  /// **'QR बैंड टोकन (अगर हाथ पर बैंड है)'**
  String get fToken;

  /// No description provided for @fTokenHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे 7Q4-XK9'**
  String get fTokenHint;

  /// No description provided for @check.
  ///
  /// In hi, this message translates to:
  /// **'जाँचें'**
  String get check;

  /// No description provided for @fDescFound.
  ///
  /// In hi, this message translates to:
  /// **'सामान्य विवरण (यात्रियों को दिखेगा)'**
  String get fDescFound;

  /// No description provided for @fDescFoundHint.
  ///
  /// In hi, this message translates to:
  /// **'ऐसा विवरण जो सबको दिखाया जा सके'**
  String get fDescFoundHint;

  /// No description provided for @fDescLost.
  ///
  /// In hi, this message translates to:
  /// **'विवरण'**
  String get fDescLost;

  /// No description provided for @fDescLostHint.
  ///
  /// In hi, this message translates to:
  /// **'जितना याद हो, लिखें'**
  String get fDescLostHint;

  /// No description provided for @fSecret.
  ///
  /// In hi, this message translates to:
  /// **'गुप्त पहचान: सिर्फ़ कर्मचारी देखेंगे'**
  String get fSecret;

  /// No description provided for @fSecretHint.
  ///
  /// In hi, this message translates to:
  /// **'अंदर क्या है, नकद कितना, कोई ख़ास निशान। दावेदार से यही पूछा जाएगा।'**
  String get fSecretHint;

  /// No description provided for @fPlaceFound.
  ///
  /// In hi, this message translates to:
  /// **'कहाँ मिला'**
  String get fPlaceFound;

  /// No description provided for @fPlaceLost.
  ///
  /// In hi, this message translates to:
  /// **'आख़िरी बार कहाँ देखा'**
  String get fPlaceLost;

  /// No description provided for @fTimeFound.
  ///
  /// In hi, this message translates to:
  /// **'कब मिला'**
  String get fTimeFound;

  /// No description provided for @fTimeLost.
  ///
  /// In hi, this message translates to:
  /// **'कब खोया'**
  String get fTimeLost;

  /// No description provided for @fNameFound.
  ///
  /// In hi, this message translates to:
  /// **'जमा करने वाले का नाम'**
  String get fNameFound;

  /// No description provided for @fNameLost.
  ///
  /// In hi, this message translates to:
  /// **'आपका नाम'**
  String get fNameLost;

  /// No description provided for @fMobileFound.
  ///
  /// In hi, this message translates to:
  /// **'उनका मोबाइल (वैकल्पिक)'**
  String get fMobileFound;

  /// No description provided for @fMobileLost.
  ///
  /// In hi, this message translates to:
  /// **'आपका मोबाइल (OTP इसी पर आएगा)'**
  String get fMobileLost;

  /// No description provided for @fPhoto.
  ///
  /// In hi, this message translates to:
  /// **'फ़ोटो (वैकल्पिक)'**
  String get fPhoto;

  /// No description provided for @fPhotoDocsNote.
  ///
  /// In hi, this message translates to:
  /// **'कागज़ात की फ़ोटो में पूरा ID नंबर न आए।'**
  String get fPhotoDocsNote;

  /// No description provided for @photoCamera.
  ///
  /// In hi, this message translates to:
  /// **'कैमरा'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In hi, this message translates to:
  /// **'गैलरी'**
  String get photoGallery;

  /// No description provided for @photoRemove.
  ///
  /// In hi, this message translates to:
  /// **'फ़ोटो हटाएँ'**
  String get photoRemove;

  /// No description provided for @photoFailed.
  ///
  /// In hi, this message translates to:
  /// **'यह फ़ोटो नहीं खुली'**
  String get photoFailed;

  /// No description provided for @submitFound.
  ///
  /// In hi, this message translates to:
  /// **'दर्ज करें और टैग बनाएँ'**
  String get submitFound;

  /// No description provided for @submitLost.
  ///
  /// In hi, this message translates to:
  /// **'रिपोर्ट दर्ज करें'**
  String get submitLost;

  /// No description provided for @errRequired.
  ///
  /// In hi, this message translates to:
  /// **'यह ज़रूरी है'**
  String get errRequired;

  /// No description provided for @errMobile.
  ///
  /// In hi, this message translates to:
  /// **'10 अंक का नंबर'**
  String get errMobile;

  /// No description provided for @errAge.
  ///
  /// In hi, this message translates to:
  /// **'1 से {max} के बीच'**
  String errAge(int max);

  /// No description provided for @savedToast.
  ///
  /// In hi, this message translates to:
  /// **'{id} दर्ज हो गया'**
  String savedToast(String id);

  /// No description provided for @foundTitle.
  ///
  /// In hi, this message translates to:
  /// **'जो मिला, उसे दर्ज करें'**
  String get foundTitle;

  /// No description provided for @foundIntro.
  ///
  /// In hi, this message translates to:
  /// **'कोई भी व्यक्ति सामान या बिछड़ा बच्चा केंद्र पर लाए तो यहाँ दर्ज करें। सामान पर टैग लगता है और रैक नंबर मिलता है।'**
  String get foundIntro;

  /// No description provided for @foundSaved.
  ///
  /// In hi, this message translates to:
  /// **'दर्ज हो गया'**
  String get foundSaved;

  /// No description provided for @foundPutOnRack.
  ///
  /// In hi, this message translates to:
  /// **'रैक {rack} पर रखें'**
  String foundPutOnRack(String rack);

  /// No description provided for @foundTagNote.
  ///
  /// In hi, this message translates to:
  /// **'यह टैग प्रिंट करके सामान पर लगाएँ। QR स्कैन करने पर रजिस्टर का रिकॉर्ड खुलेगा।'**
  String get foundTagNote;

  /// No description provided for @foundMatched.
  ///
  /// In hi, this message translates to:
  /// **'{count} खोया रिपोर्ट से मिलान मिला, और उन्हें SMS चला गया।'**
  String foundMatched(int count);

  /// No description provided for @seeMatches.
  ///
  /// In hi, this message translates to:
  /// **'मिलान देखें'**
  String get seeMatches;

  /// No description provided for @nextEntry.
  ///
  /// In hi, this message translates to:
  /// **'अगली एंट्री'**
  String get nextEntry;

  /// No description provided for @lostTitleStaff.
  ///
  /// In hi, this message translates to:
  /// **'खोया रिपोर्ट दर्ज करें'**
  String get lostTitleStaff;

  /// No description provided for @lostTitlePublic.
  ///
  /// In hi, this message translates to:
  /// **'आपका कुछ खो गया?'**
  String get lostTitlePublic;

  /// No description provided for @lostIntro.
  ///
  /// In hi, this message translates to:
  /// **'सामान हो या परिवार का कोई सदस्य, यहाँ लिखें। मोबाइल नंबर ज़रूरी है, क्योंकि मिलान होने पर SMS और सौंपते समय OTP इसी पर आएगा।'**
  String get lostIntro;

  /// No description provided for @lostSaved.
  ///
  /// In hi, this message translates to:
  /// **'रिपोर्ट दर्ज: {id}'**
  String lostSaved(String id);

  /// No description provided for @lostSmsSent.
  ///
  /// In hi, this message translates to:
  /// **'{name} को SMS में रिपोर्ट नंबर भेज दिया गया है।'**
  String lostSmsSent(String name);

  /// No description provided for @lostHasMatches.
  ///
  /// In hi, this message translates to:
  /// **'{count} संभावित मिलान अभी केंद्रों पर हैं'**
  String lostHasMatches(int count);

  /// No description provided for @lostNoMatches.
  ///
  /// In hi, this message translates to:
  /// **'अभी कोई मिलान नहीं है। नया सामान या व्यक्ति दर्ज होते ही अपने आप मिलान होगा और SMS जाएगा।'**
  String get lostNoMatches;

  /// No description provided for @newReport.
  ///
  /// In hi, this message translates to:
  /// **'नई रिपोर्ट'**
  String get newReport;

  /// No description provided for @paTitle.
  ///
  /// In hi, this message translates to:
  /// **'उद्घोषणा (PA) का पाठ'**
  String get paTitle;

  /// No description provided for @paCopy.
  ///
  /// In hi, this message translates to:
  /// **'पाठ कॉपी करें'**
  String get paCopy;

  /// No description provided for @paShare.
  ///
  /// In hi, this message translates to:
  /// **'भेजें'**
  String get paShare;

  /// No description provided for @copied.
  ///
  /// In hi, this message translates to:
  /// **'कॉपी हो गया'**
  String get copied;

  /// No description provided for @paWearing.
  ///
  /// In hi, this message translates to:
  /// **', {clothes} पहने,'**
  String paWearing(String clothes);

  /// No description provided for @paNamed.
  ///
  /// In hi, this message translates to:
  /// **'{name} नाम '**
  String paNamed(String name);

  /// No description provided for @paPerson.
  ///
  /// In hi, this message translates to:
  /// **'{group, select, boy{बालक} girl{बालिका} oldMan{बुज़ुर्ग पुरुष} oldWoman{बुज़ुर्ग महिला} woman{महिला} other{पुरुष}}'**
  String paPerson(String group);

  /// No description provided for @paFound.
  ///
  /// In hi, this message translates to:
  /// **'ध्यान दें। लगभग {age} वर्ष {gender, select, f{की एक} other{का एक}} {label}{wearing} खोया-पाया केंद्र {kendra} पर सुरक्षित है। इनके परिजन कृपया तुरंत इस केंद्र पर पहुँचें।'**
  String paFound(
    String age,
    String gender,
    String label,
    String wearing,
    String kendra,
  );

  /// No description provided for @paFoundNoAge.
  ///
  /// In hi, this message translates to:
  /// **'ध्यान दें। एक {label}{wearing} खोया-पाया केंद्र {kendra} पर सुरक्षित है। इनके परिजन कृपया तुरंत इस केंद्र पर पहुँचें।'**
  String paFoundNoAge(
    String label,
    String wearing,
    String kendra,
    String gender,
  );

  /// No description provided for @paLost.
  ///
  /// In hi, this message translates to:
  /// **'ध्यान दें। {named}{gender, select, f{की} other{का}} लगभग {age} वर्ष {gender, select, f{की} other{का}} {label}{wearing} {place} के पास अपने परिवार से बिछड़ {gender, select, f{गई} other{गया}} है। जो भी देखे, कृपया नज़दीकी खोया-पाया केंद्र पर पहुँचाएँ।'**
  String paLost(
    String named,
    String gender,
    String age,
    String label,
    String wearing,
    String place,
  );

  /// No description provided for @paLostNoAge.
  ///
  /// In hi, this message translates to:
  /// **'ध्यान दें। {named}एक {label}{wearing} {place} के पास अपने परिवार से बिछड़ {gender, select, f{गई} other{गया}} है। जो भी देखे, कृपया नज़दीकी खोया-पाया केंद्र पर पहुँचाएँ।'**
  String paLostNoAge(
    String label,
    String named,
    String wearing,
    String place,
    String gender,
  );

  /// No description provided for @matchTitle.
  ///
  /// In hi, this message translates to:
  /// **'संभावित मिलान'**
  String get matchTitle;

  /// No description provided for @matchIntro.
  ///
  /// In hi, this message translates to:
  /// **'हर खुली खोया-रिपोर्ट की तुलना हर केंद्र पर जमा चीज़ से होती है: श्रेणी, रंग, उम्र, विवरण के शब्द, समय और जगह की दूरी देखकर। फ़ैसला हमेशा कर्मचारी सत्यापन के बाद करता है।'**
  String get matchIntro;

  /// No description provided for @matchLost.
  ///
  /// In hi, this message translates to:
  /// **'खोया रिपोर्ट'**
  String get matchLost;

  /// No description provided for @matchFound.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र पर मिला'**
  String get matchFound;

  /// No description provided for @matchEmpty.
  ///
  /// In hi, this message translates to:
  /// **'अभी कोई संभावित मिलान नहीं।'**
  String get matchEmpty;

  /// No description provided for @verifyStart.
  ///
  /// In hi, this message translates to:
  /// **'सत्यापन शुरू करें'**
  String get verifyStart;

  /// No description provided for @verifyTitle.
  ///
  /// In hi, this message translates to:
  /// **'सत्यापन व सौंपना'**
  String get verifyTitle;

  /// No description provided for @verifyPickIntro.
  ///
  /// In hi, this message translates to:
  /// **'\"मिलान\" टैब से जोड़ी चुनें, या यहाँ हाथ से चुनें। अगर दावेदार सीधे केंद्र पर आए हैं तो पहले उनकी खोया-रिपोर्ट दर्ज करें।'**
  String get verifyPickIntro;

  /// No description provided for @verifyPickLost.
  ///
  /// In hi, this message translates to:
  /// **'खोया रिपोर्ट (दावेदार)'**
  String get verifyPickLost;

  /// No description provided for @verifyPickFound.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र पर जमा'**
  String get verifyPickFound;

  /// No description provided for @verifyPickNone.
  ///
  /// In hi, this message translates to:
  /// **'इस तरह का कुछ केंद्रों पर जमा नहीं है।'**
  String get verifyPickNone;

  /// No description provided for @verifyNewLost.
  ///
  /// In hi, this message translates to:
  /// **'नई खोया रिपोर्ट'**
  String get verifyNewLost;

  /// No description provided for @verifyPairTitle.
  ///
  /// In hi, this message translates to:
  /// **'सत्यापन: {lost} ↔ {found}'**
  String verifyPairTitle(String lost, String found);

  /// No description provided for @verifyPairIntro.
  ///
  /// In hi, this message translates to:
  /// **'मिलान स्कोर {score}%। सारे क़दम पूरे होने पर ही \"सौंप दें\" बटन खुलेगा।'**
  String verifyPairIntro(int score);

  /// No description provided for @verifyClaimant.
  ///
  /// In hi, this message translates to:
  /// **'दावेदार की रिपोर्ट'**
  String get verifyClaimant;

  /// No description provided for @verifyStored.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र पर जमा'**
  String get verifyStored;

  /// No description provided for @vOtpTitle.
  ///
  /// In hi, this message translates to:
  /// **'मोबाइल OTP'**
  String get vOtpTitle;

  /// No description provided for @vOtpNote.
  ///
  /// In hi, this message translates to:
  /// **'रिपोर्ट वाले नंबर {mobile} पर OTP जाएगा। दावेदार अपने फ़ोन में देखकर बताए।'**
  String vOtpNote(String mobile);

  /// No description provided for @vOtpSend.
  ///
  /// In hi, this message translates to:
  /// **'OTP भेजें'**
  String get vOtpSend;

  /// No description provided for @vOtpResend.
  ///
  /// In hi, this message translates to:
  /// **'OTP फिर भेजें'**
  String get vOtpResend;

  /// No description provided for @vOtpHint.
  ///
  /// In hi, this message translates to:
  /// **'4 अंक'**
  String get vOtpHint;

  /// No description provided for @vOtpSent.
  ///
  /// In hi, this message translates to:
  /// **'OTP भेजा गया — डेमो SMS पैनल देखें'**
  String get vOtpSent;

  /// No description provided for @vSecretTitle.
  ///
  /// In hi, this message translates to:
  /// **'गुप्त पहचान पूछें'**
  String get vSecretTitle;

  /// No description provided for @vSecretNote.
  ///
  /// In hi, this message translates to:
  /// **'दावेदार से पूछें: अंदर क्या है, कोई ख़ास निशान? उसका जवाब इससे मिलाएँ (सिर्फ़ कर्मचारी के लिए):'**
  String get vSecretNote;

  /// No description provided for @vSecretNone.
  ///
  /// In hi, this message translates to:
  /// **'गुप्त विवरण दर्ज नहीं है'**
  String get vSecretNone;

  /// No description provided for @vSecretYes.
  ///
  /// In hi, this message translates to:
  /// **'जवाब मेल खाता है'**
  String get vSecretYes;

  /// No description provided for @vSecretNo.
  ///
  /// In hi, this message translates to:
  /// **'मेल नहीं खाता'**
  String get vSecretNo;

  /// No description provided for @vSecretOk.
  ///
  /// In hi, this message translates to:
  /// **'मेल खाता है।'**
  String get vSecretOk;

  /// No description provided for @vSecretWarn.
  ///
  /// In hi, this message translates to:
  /// **'विवरण मेल नहीं खाता। सामान न सौंपें। ज़रूरत हो तो वरिष्ठ अधिकारी को बुलाएँ।'**
  String get vSecretWarn;

  /// No description provided for @vIdentTitle.
  ///
  /// In hi, this message translates to:
  /// **'पहचान की पुष्टि'**
  String get vIdentTitle;

  /// No description provided for @vIdentNote.
  ///
  /// In hi, this message translates to:
  /// **'कम से कम एक तरीका चुनें:'**
  String get vIdentNote;

  /// No description provided for @vIdentBand.
  ///
  /// In hi, this message translates to:
  /// **'QR बैंड टोकन मिला'**
  String get vIdentBand;

  /// No description provided for @vIdentChild.
  ///
  /// In hi, this message translates to:
  /// **'बच्चे/व्यक्ति ने पहचाना'**
  String get vIdentChild;

  /// No description provided for @vIdentPhoto.
  ///
  /// In hi, this message translates to:
  /// **'परिवार के फ़ोन की फ़ोटो से मिलान'**
  String get vIdentPhoto;

  /// No description provided for @vIdentTokenSame.
  ///
  /// In hi, this message translates to:
  /// **'QR टोकन दोनों रिकॉर्ड में एक है।'**
  String get vIdentTokenSame;

  /// No description provided for @vIdTitle.
  ///
  /// In hi, this message translates to:
  /// **'पहचान पत्र'**
  String get vIdTitle;

  /// No description provided for @vIdNote.
  ///
  /// In hi, this message translates to:
  /// **'पूरा नंबर दर्ज न करें, सिर्फ़ आख़िरी 4 अंक।'**
  String get vIdNote;

  /// No description provided for @vIdPick.
  ///
  /// In hi, this message translates to:
  /// **'— ID —'**
  String get vIdPick;

  /// No description provided for @vIdLast4.
  ///
  /// In hi, this message translates to:
  /// **'आख़िरी 4 अंक'**
  String get vIdLast4;

  /// No description provided for @vOfficerItem.
  ///
  /// In hi, this message translates to:
  /// **'सौंपने वाला अधिकारी'**
  String get vOfficerItem;

  /// No description provided for @vOfficerPerson.
  ///
  /// In hi, this message translates to:
  /// **'पुलिस अधिकारी की मौजूदगी'**
  String get vOfficerPerson;

  /// No description provided for @vOfficerHint.
  ///
  /// In hi, this message translates to:
  /// **'नाम और बैज नंबर'**
  String get vOfficerHint;

  /// No description provided for @vSupervisorNote.
  ///
  /// In hi, this message translates to:
  /// **'कीमती सामान है, इसलिए वरिष्ठ अधिकारी की अनुमति भी चाहिए:'**
  String get vSupervisorNote;

  /// No description provided for @vSupervisorHint.
  ///
  /// In hi, this message translates to:
  /// **'वरिष्ठ अधिकारी का नाम'**
  String get vSupervisorHint;

  /// No description provided for @vPhotoTitle.
  ///
  /// In hi, this message translates to:
  /// **'सौंपते समय फ़ोटो (वैकल्पिक)'**
  String get vPhotoTitle;

  /// No description provided for @vHandItem.
  ///
  /// In hi, this message translates to:
  /// **'सामान सौंप दें'**
  String get vHandItem;

  /// No description provided for @vHandPerson.
  ///
  /// In hi, this message translates to:
  /// **'परिवार को सौंपें'**
  String get vHandPerson;

  /// No description provided for @vDoneItem.
  ///
  /// In hi, this message translates to:
  /// **'सामान सौंप दिया गया'**
  String get vDoneItem;

  /// No description provided for @vDonePerson.
  ///
  /// In hi, this message translates to:
  /// **'परिवार से मिला दिया गया'**
  String get vDonePerson;

  /// No description provided for @vDoneToast.
  ///
  /// In hi, this message translates to:
  /// **'सौंपना दर्ज हो गया'**
  String get vDoneToast;

  /// No description provided for @vReceipt.
  ///
  /// In hi, this message translates to:
  /// **'रसीद {id}'**
  String vReceipt(String id);

  /// No description provided for @vReceiptTo.
  ///
  /// In hi, this message translates to:
  /// **'पाने वाले: {name} · {idType} xxxx{last4}'**
  String vReceiptTo(String name, String idType, String last4);

  /// No description provided for @vReceiptOfficer.
  ///
  /// In hi, this message translates to:
  /// **'अधिकारी: {officer}'**
  String vReceiptOfficer(String officer);

  /// No description provided for @vReceiptSupervisor.
  ///
  /// In hi, this message translates to:
  /// **'अनुमति: {name}'**
  String vReceiptSupervisor(String name);

  /// No description provided for @vDoneNote.
  ///
  /// In hi, this message translates to:
  /// **'रसीद का SMS {mobile} पर गया। रजिस्टर में दोनों रिकॉर्ड बंद हो गए।'**
  String vDoneNote(String mobile);

  /// No description provided for @vDoneWiped.
  ///
  /// In hi, this message translates to:
  /// **'दोनों रिकॉर्ड की फ़ोटो मिटा दी गई।'**
  String get vDoneWiped;

  /// No description provided for @vNext.
  ///
  /// In hi, this message translates to:
  /// **'अगला सत्यापन'**
  String get vNext;

  /// No description provided for @vSeeRegister.
  ///
  /// In hi, this message translates to:
  /// **'रजिस्टर देखें'**
  String get vSeeRegister;

  /// No description provided for @recsTitle.
  ///
  /// In hi, this message translates to:
  /// **'रजिस्टर'**
  String get recsTitle;

  /// No description provided for @recsIntro.
  ///
  /// In hi, this message translates to:
  /// **'सभी केंद्रों की एंट्री एक जगह। सामान {days} दिन तक कोई लेने न आए तो उसे थाने के मालखाने भेजें (यह अवधि सुझाव भर है, नियम पुलिस तय करेगी)।'**
  String recsIntro(int days);

  /// No description provided for @rKind.
  ///
  /// In hi, this message translates to:
  /// **'प्रकार'**
  String get rKind;

  /// No description provided for @rStatus.
  ///
  /// In hi, this message translates to:
  /// **'स्थिति'**
  String get rStatus;

  /// No description provided for @rKendra.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र'**
  String get rKendra;

  /// No description provided for @rSearch.
  ///
  /// In hi, this message translates to:
  /// **'खोजें'**
  String get rSearch;

  /// No description provided for @rSearchHint.
  ///
  /// In hi, this message translates to:
  /// **'ID, नाम, विवरण'**
  String get rSearchHint;

  /// No description provided for @rAll.
  ///
  /// In hi, this message translates to:
  /// **'सभी'**
  String get rAll;

  /// No description provided for @rKindFound.
  ///
  /// In hi, this message translates to:
  /// **'मिला'**
  String get rKindFound;

  /// No description provided for @rKindLost.
  ///
  /// In hi, this message translates to:
  /// **'खोया रिपोर्ट'**
  String get rKindLost;

  /// No description provided for @rStatusOpen.
  ///
  /// In hi, this message translates to:
  /// **'खुली / जमा'**
  String get rStatusOpen;

  /// No description provided for @rStatusDone.
  ///
  /// In hi, this message translates to:
  /// **'बंद / सौंपा'**
  String get rStatusDone;

  /// No description provided for @rStatusThana.
  ///
  /// In hi, this message translates to:
  /// **'थाने भेजा'**
  String get rStatusThana;

  /// No description provided for @rOnline.
  ///
  /// In hi, this message translates to:
  /// **'ऑनलाइन'**
  String get rOnline;

  /// No description provided for @rEmpty.
  ///
  /// In hi, this message translates to:
  /// **'कोई रिकॉर्ड नहीं मिला।'**
  String get rEmpty;

  /// No description provided for @rMore.
  ///
  /// In hi, this message translates to:
  /// **'और दिखाएँ'**
  String get rMore;

  /// No description provided for @rHanded.
  ///
  /// In hi, this message translates to:
  /// **'सौंपा: {to}, {time}'**
  String rHanded(String to, String time);

  /// No description provided for @thanaSend.
  ///
  /// In hi, this message translates to:
  /// **'थाने भेजें'**
  String get thanaSend;

  /// No description provided for @thanaConfirm.
  ///
  /// In hi, this message translates to:
  /// **'क्या रिकॉर्ड {id} को पुलिस मालखाने (थाने) भेजें?'**
  String thanaConfirm(String id);

  /// No description provided for @thanaTo.
  ///
  /// In hi, this message translates to:
  /// **'थाना मालखाना'**
  String get thanaTo;

  /// No description provided for @thanaToast.
  ///
  /// In hi, this message translates to:
  /// **'{id} थाने भेजा गया'**
  String thanaToast(String id);

  /// No description provided for @recordTitle.
  ///
  /// In hi, this message translates to:
  /// **'रिकॉर्ड'**
  String get recordTitle;

  /// No description provided for @recordSecret.
  ///
  /// In hi, this message translates to:
  /// **'गुप्त पहचान (सिर्फ़ कर्मचारी)'**
  String get recordSecret;

  /// No description provided for @recordNotFound.
  ///
  /// In hi, this message translates to:
  /// **'{id} रजिस्टर में नहीं है।'**
  String recordNotFound(String id);

  /// No description provided for @recordCandidates.
  ///
  /// In hi, this message translates to:
  /// **'संभावित मिलान'**
  String get recordCandidates;

  /// No description provided for @bandTitle.
  ///
  /// In hi, this message translates to:
  /// **'बच्चों का QR बैंड'**
  String get bandTitle;

  /// No description provided for @bandIntro.
  ///
  /// In hi, this message translates to:
  /// **'गेट पर एक मिनट में रजिस्ट्रेशन। बैंड में सिर्फ़ टोकन रहता है, नाम या फ़ोन नंबर नहीं। बच्चा मिलने पर वॉलंटियर टोकन स्कैन करता है और परिवार को सीधे SMS चला जाता है।'**
  String get bandIntro;

  /// No description provided for @bandNew.
  ///
  /// In hi, this message translates to:
  /// **'नया रजिस्ट्रेशन'**
  String get bandNew;

  /// No description provided for @bandParent.
  ///
  /// In hi, this message translates to:
  /// **'अभिभावक का नाम'**
  String get bandParent;

  /// No description provided for @bandMobile.
  ///
  /// In hi, this message translates to:
  /// **'मोबाइल'**
  String get bandMobile;

  /// No description provided for @bandChild.
  ///
  /// In hi, this message translates to:
  /// **'बच्चे का नाम'**
  String get bandChild;

  /// No description provided for @bandAge.
  ///
  /// In hi, this message translates to:
  /// **'उम्र'**
  String get bandAge;

  /// No description provided for @bandBoy.
  ///
  /// In hi, this message translates to:
  /// **'बालक'**
  String get bandBoy;

  /// No description provided for @bandGirl.
  ///
  /// In hi, this message translates to:
  /// **'बालिका'**
  String get bandGirl;

  /// No description provided for @bandGate.
  ///
  /// In hi, this message translates to:
  /// **'गेट'**
  String get bandGate;

  /// No description provided for @bandGateDefault.
  ///
  /// In hi, this message translates to:
  /// **'एंट्री गेट 3'**
  String get bandGateDefault;

  /// No description provided for @bandIssue.
  ///
  /// In hi, this message translates to:
  /// **'बैंड जारी करें'**
  String get bandIssue;

  /// No description provided for @bandIssuedToast.
  ///
  /// In hi, this message translates to:
  /// **'बैंड जारी: {token}'**
  String bandIssuedToast(String token);

  /// No description provided for @bandTagLine1.
  ///
  /// In hi, this message translates to:
  /// **'कुंभ खोया-पाया · रजिस्टर्ड बच्चा'**
  String get bandTagLine1;

  /// No description provided for @bandTagLine2.
  ///
  /// In hi, this message translates to:
  /// **'बैंड पर न नाम, न नंबर'**
  String get bandTagLine2;

  /// No description provided for @bandCheckTitle.
  ///
  /// In hi, this message translates to:
  /// **'बैंड स्कैन / टोकन जाँचें'**
  String get bandCheckTitle;

  /// No description provided for @bandCheckNote.
  ///
  /// In hi, this message translates to:
  /// **'फ़ोन कैमरे से QR स्कैन करें, या टोकन लिखें, जैसे 7Q4-XK9।'**
  String get bandCheckNote;

  /// No description provided for @bandToken.
  ///
  /// In hi, this message translates to:
  /// **'टोकन'**
  String get bandToken;

  /// No description provided for @bandIssuedList.
  ///
  /// In hi, this message translates to:
  /// **'जारी बैंड ({count})'**
  String bandIssuedList(int count);

  /// No description provided for @bandChildLine.
  ///
  /// In hi, this message translates to:
  /// **'{child}, {age} वर्ष'**
  String bandChildLine(String child, int age);

  /// No description provided for @bandParentLine.
  ///
  /// In hi, this message translates to:
  /// **'{parent} · {mobile}'**
  String bandParentLine(String parent, String mobile);

  /// No description provided for @bandFound.
  ///
  /// In hi, this message translates to:
  /// **'रजिस्टर्ड बच्चा: {child}, {age} वर्ष'**
  String bandFound(String child, int age);

  /// No description provided for @bandFoundParent.
  ///
  /// In hi, this message translates to:
  /// **'अभिभावक {parent} · {mobile} (नंबर छिपा है)'**
  String bandFoundParent(String parent, String mobile);

  /// No description provided for @bandAlert.
  ///
  /// In hi, this message translates to:
  /// **'परिवार को SMS भेजें'**
  String get bandAlert;

  /// No description provided for @bandAlertToast.
  ///
  /// In hi, this message translates to:
  /// **'परिवार को SMS भेजा गया'**
  String get bandAlertToast;

  /// No description provided for @bandRegister.
  ///
  /// In hi, this message translates to:
  /// **'केंद्र पर दर्ज करें'**
  String get bandRegister;

  /// No description provided for @bandUnknown.
  ///
  /// In hi, this message translates to:
  /// **'यह टोकन रजिस्टर में नहीं है।'**
  String get bandUnknown;

  /// No description provided for @scan.
  ///
  /// In hi, this message translates to:
  /// **'QR स्कैन करें'**
  String get scan;

  /// No description provided for @scanTitle.
  ///
  /// In hi, this message translates to:
  /// **'QR स्कैन'**
  String get scanTitle;

  /// No description provided for @scanHelp.
  ///
  /// In hi, this message translates to:
  /// **'सामान का टैग, बच्चे का बैंड या रसीद का QR कैमरे के सामने रखें।'**
  String get scanHelp;

  /// No description provided for @scanManual.
  ///
  /// In hi, this message translates to:
  /// **'या ID / टोकन लिखें'**
  String get scanManual;

  /// No description provided for @scanOpen.
  ///
  /// In hi, this message translates to:
  /// **'खोलें'**
  String get scanOpen;

  /// No description provided for @scanUnknown.
  ///
  /// In hi, this message translates to:
  /// **'यह QR इस ऐप का नहीं है।'**
  String get scanUnknown;

  /// No description provided for @scanNoCamera.
  ///
  /// In hi, this message translates to:
  /// **'कैमरा नहीं खुला। नीचे ID या टोकन लिखें।'**
  String get scanNoCamera;

  /// No description provided for @psTitle.
  ///
  /// In hi, this message translates to:
  /// **'केंद्रों पर जमा सामान'**
  String get psTitle;

  /// No description provided for @psIntro.
  ///
  /// In hi, this message translates to:
  /// **'यहाँ सिर्फ़ सामान्य विवरण दिखता है। अपना सामान लेने के लिए केंद्र पर जाएँ: वहाँ OTP, पहचान पत्र और सामान की गुप्त पहचान से सत्यापन होगा।'**
  String get psIntro;

  /// No description provided for @psPersonSafe.
  ///
  /// In hi, this message translates to:
  /// **'{who}: {kendra} पर सुरक्षित'**
  String psPersonSafe(String who, String kendra);

  /// No description provided for @psAll.
  ///
  /// In hi, this message translates to:
  /// **'सभी'**
  String get psAll;

  /// No description provided for @psEmpty.
  ///
  /// In hi, this message translates to:
  /// **'इस श्रेणी में कुछ जमा नहीं है।'**
  String get psEmpty;

  /// No description provided for @psNotSeen.
  ///
  /// In hi, this message translates to:
  /// **'आपका सामान नहीं दिखा?'**
  String get psNotSeen;

  /// No description provided for @ptField.
  ///
  /// In hi, this message translates to:
  /// **'रिपोर्ट नंबर या मोबाइल नंबर'**
  String get ptField;

  /// No description provided for @ptHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे KP2-L-0001'**
  String get ptHint;

  /// No description provided for @ptSee.
  ///
  /// In hi, this message translates to:
  /// **'देखें'**
  String get ptSee;

  /// No description provided for @ptNone.
  ///
  /// In hi, this message translates to:
  /// **'इस नंबर से कोई रिपोर्ट नहीं मिली।'**
  String get ptNone;

  /// No description provided for @ptStep1.
  ///
  /// In hi, this message translates to:
  /// **'रिपोर्ट दर्ज'**
  String get ptStep1;

  /// No description provided for @ptStep2.
  ///
  /// In hi, this message translates to:
  /// **'संभावित मिलान मिला'**
  String get ptStep2;

  /// No description provided for @ptStep3.
  ///
  /// In hi, this message translates to:
  /// **'सौंपा गया'**
  String get ptStep3;

  /// No description provided for @ptHasMatch.
  ///
  /// In hi, this message translates to:
  /// **'आपकी चीज़ से मिलता-जुलता कुछ केंद्र पर है। SMS में दिए केंद्र पर पहचान पत्र लेकर जाएँ।'**
  String get ptHasMatch;

  /// No description provided for @pkTitle.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया केंद्र'**
  String get pkTitle;

  /// No description provided for @pkIntro.
  ///
  /// In hi, this message translates to:
  /// **'सभी केंद्र आपस में जुड़े हैं, इसलिए किसी भी केंद्र पर जाकर रिपोर्ट कर सकते हैं। आपात स्थिति में 112 पर कॉल करें।'**
  String get pkIntro;

  /// No description provided for @pkCall.
  ///
  /// In hi, this message translates to:
  /// **'112 पर कॉल करें'**
  String get pkCall;

  /// No description provided for @pkOpen.
  ///
  /// In hi, this message translates to:
  /// **'{id} · 24 घंटे खुला'**
  String pkOpen(String id);

  /// No description provided for @pkCount.
  ///
  /// In hi, this message translates to:
  /// **'{count} चीज़ें / लोग जमा'**
  String pkCount(int count);

  /// No description provided for @pkNote.
  ///
  /// In hi, this message translates to:
  /// **'केंद्रों की जगहें सांकेतिक हैं; असली सूची मेला प्रशासन देगा।'**
  String get pkNote;

  /// No description provided for @languageName.
  ///
  /// In hi, this message translates to:
  /// **'हिन्दी'**
  String get languageName;

  /// No description provided for @chooseLanguage.
  ///
  /// In hi, this message translates to:
  /// **'अपनी भाषा चुनें'**
  String get chooseLanguage;

  /// No description provided for @safeStorage.
  ///
  /// In hi, this message translates to:
  /// **'तिजोरी'**
  String get safeStorage;

  /// No description provided for @smsDemo.
  ///
  /// In hi, this message translates to:
  /// **'SMS (डेमो)'**
  String get smsDemo;

  /// No description provided for @smsEmpty.
  ///
  /// In hi, this message translates to:
  /// **'अभी कोई SMS नहीं भेजा गया।'**
  String get smsEmpty;

  /// No description provided for @smsMeta.
  ///
  /// In hi, this message translates to:
  /// **'{to} को · {time}'**
  String smsMeta(String to, String time);

  /// No description provided for @smsMatch.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया: आपकी रिपोर्ट {lost} से मिलता-जुलता {sub, select, person{व्यक्ति} other{सामान}} {kendra} केंद्र पर है। पहचान पत्र लेकर वहाँ पहुँचें।'**
  String smsMatch(String lost, String sub, String kendra);

  /// No description provided for @smsLostSaved.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया: आपकी रिपोर्ट {lost} दर्ज हो गई। मिलान होते ही SMS आएगा।'**
  String smsLostSaved(String lost);

  /// No description provided for @smsOtp.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया: सौंपने का OTP {otp} है। इसे सिर्फ़ केंद्र पर कर्मचारी को बताएँ।'**
  String smsOtp(String otp);

  /// No description provided for @smsHandover.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया: {sub, select, person{आपके परिजन आपको सौंप दिए गए} other{आपका सामान आपको सौंप दिया गया}}। रसीद {found}, {kendra}, {time}।'**
  String smsHandover(String sub, String found, String kendra, String time);

  /// No description provided for @smsBandAlert.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया: आपका बच्चा {child} मिल गया है और {kendra} केंद्र पर सुरक्षित है। टोकन {token} वाला SMS और पहचान पत्र लेकर आएँ।'**
  String smsBandAlert(String child, String kendra, String token);

  /// No description provided for @smsBandSafe.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया: आपका बच्चा {child} {kendra} केंद्र पर सुरक्षित है। टोकन {token} वाला SMS और पहचान पत्र लेकर आएँ।'**
  String smsBandSafe(String child, String kendra, String token);

  /// No description provided for @smsBandIssued.
  ///
  /// In hi, this message translates to:
  /// **'खोया-पाया: {child} का रजिस्ट्रेशन हो गया। बैंड टोकन {token}। यह SMS संभालकर रखें।'**
  String smsBandIssued(String child, String token);
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'hi':
      return AppL10nHi();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
