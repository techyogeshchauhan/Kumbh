// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppL10nHi extends AppL10n {
  AppL10nHi([String locale = 'hi']) : super(locale);

  @override
  String get accountYatriLogin => 'यात्री साइन इन';

  @override
  String get accountStaffLogin => 'स्टाफ साइन इन';

  @override
  String get accountRegister => 'यात्री खाता बनाएँ';

  @override
  String get accountYatriEntry => 'यात्री साइन इन / पंजीकरण';

  @override
  String get accountTitle => 'मेरा खाता';

  @override
  String get accountEmail => 'ईमेल पता';

  @override
  String get accountName => 'पूरा नाम';

  @override
  String get accountPassword => 'पासवर्ड';

  @override
  String get accountShowPassword => 'पासवर्ड दिखाएँ';

  @override
  String get accountHidePassword => 'पासवर्ड छिपाएँ';

  @override
  String get accountNewPassword => 'नया पासवर्ड';

  @override
  String get accountPasswordLength => 'कम से कम 15 अक्षर रखें।';

  @override
  String get accountForgot => 'पासवर्ड भूल गए?';

  @override
  String get accountSend => 'ईमेल कोड भेजें';

  @override
  String get accountResendCode => 'ईमेल कोड फिर भेजें';

  @override
  String get accountSendCodeFirst => 'पहले इस ईमेल पते पर कोड भेजें।';

  @override
  String get accountRequestNewCode => 'नया ईमेल कोड मँगाएँ और फिर प्रयास करें।';

  @override
  String get accountCode => 'छह अंकों का कोड';

  @override
  String get accountVerify => 'कोड सत्यापित करें';

  @override
  String get accountCodeSent => 'पात्र ईमेल पते पर कोड भेजा जाएगा।';

  @override
  String get accountPhoto => 'फोटो लें';

  @override
  String get accountRetake => 'फोटो फिर लें';

  @override
  String get accountPhotoRequired => 'जारी रखने के लिए कैमरे से फोटो लें।';

  @override
  String get accountPhotoError =>
      'कैमरा उपलब्ध नहीं है। अनुमति जाँचें और फिर प्रयास करें।';

  @override
  String get accountSubmit => 'जारी रखें';

  @override
  String get accountSignOut => 'साइन आउट';

  @override
  String get accountDone => 'सहेजा गया। जारी रखने के लिए साइन इन करें।';

  @override
  String get accountError =>
      'अनुरोध पूरा नहीं हुआ। विवरण जाँचें और फिर प्रयास करें।';

  @override
  String get accountUnavailable =>
      'खाता सेवा उपलब्ध नहीं है। ऑनलाइन होने पर फिर प्रयास करें।';

  @override
  String get accountThrottle =>
      'बहुत अधिक प्रयास हुए। कुछ देर बाद प्रयास करें।';

  @override
  String get accountSetup =>
      'यह कुंजी अपने ऑथेंटिकेटर ऐप में जोड़ें और उसका मौजूदा कोड भरें।';

  @override
  String get accountCentral => 'केंद्रीय स्टाफ खाता';

  @override
  String get accountShift => 'ड्यूटी का स्थान साझा करें';

  @override
  String get accountShiftExplain =>
      'साझा करना चालू होने पर अधिकृत कर्मचारी आपका लाइव स्थान देख सकते हैं। आप किसी भी समय साझा करना रोक सकते हैं।';

  @override
  String get accountWorkspace => 'केंद्र कार्यक्षेत्र खोलें';

  @override
  String get accountAndroid =>
      'लाइव स्थान साझा करना एंड्रॉइड ऐप में उपलब्ध है।';

  @override
  String get accountProfilePhotoNotice =>
      'आपकी पंजीकरण फोटो अधिकृत सुपर एडमिन देख सकते हैं। साइन इन की फोटो जाँच के बाद हटा दी जाती है।';

  @override
  String get centreOverview => 'केंद्र की स्थिति';

  @override
  String get workspaceSettings => 'सेटिंग्स';

  @override
  String get settingsRole => 'भूमिका';

  @override
  String get saveSettings => 'सहेजें';

  @override
  String get navigation => 'नेविगेशन';

  @override
  String get handoverProcess => 'सौंपने की प्रक्रिया';

  @override
  String get accessLog => 'ऑपरेटर गतिविधि';

  @override
  String get operatorName => 'ऑपरेटर का नाम';

  @override
  String get passphrase => 'पासफ़्रेज़';

  @override
  String get signOutControl => 'साइन आउट करें';

  @override
  String get loginFailed =>
      'प्रवेश विफल। अपना नाम, पासफ़्रेज़ और नेटवर्क जाँचें।';

  @override
  String get liveMap => 'लाइव मानचित्र';

  @override
  String get liveSessions => 'लाइव सत्र';

  @override
  String get staleSessions => 'अंतिम बार देखा गया';

  @override
  String get openCentres => 'सत्यापित खुले केंद्र';

  @override
  String get waitingFix => 'जीपीएस की प्रतीक्षा';

  @override
  String get feedTime => 'अंतिम अपडेट';

  @override
  String get disconnected => 'संपर्क टूटा · फिर जुड़ रहा है';

  @override
  String get manageCentres => 'केंद्र प्रबंधन';

  @override
  String get newCentre => 'केंद्र जोड़ें';

  @override
  String get entrance => 'प्रवेश द्वार';

  @override
  String get openCentre => 'खुला';

  @override
  String get closedCentre => 'बंद';

  @override
  String get illustrative => 'सांकेतिक प्रवेश';

  @override
  String get verifiedEntrance => 'सत्यापित प्रवेश';

  @override
  String get sectorLabel => 'सेक्टर';

  @override
  String get landmarkLabel => 'प्रवेश का संकेत';

  @override
  String get hoursLabel => 'खुलने का समय';

  @override
  String get publishCentre => 'प्रवेश प्रकाशित करें';

  @override
  String get reviewCentre => 'प्रवेश की समीक्षा';

  @override
  String get invalidFields => 'आईडी, दोनों नाम और निर्देशांक जाँचें।';

  @override
  String get mapView => 'नक्शा';

  @override
  String get listView => 'सूची';

  @override
  String get cachedDirectory => 'ऑफ़लाइन सूची · स्थिति बदल सकती है';

  @override
  String get sampleDirectory => 'सांकेतिक केंद्र सूची';

  @override
  String get liveUnverifiedDirectory =>
      'केंद्र सूची · प्रवेश का सत्यापन बाकी है';

  @override
  String get nearestWalk => 'पैदल निकटतम खुला केंद्र';

  @override
  String get walkingDirections => 'पैदल मार्ग';

  @override
  String get myLocation => 'मेरा स्थान लें';

  @override
  String get manualOrigin => 'किसी स्थल से शुरू करें';

  @override
  String get gpsUnavailable =>
      'स्थान उपलब्ध नहीं है। अनुमति और जीपीएस जाँचें या कोई स्थल चुनें।';

  @override
  String get weakGps =>
      'स्थान अनुमानित है। बेहतर संकेत की प्रतीक्षा करें या कोई स्थल चुनें।';

  @override
  String get noRoute =>
      'वर्तमान पैदल मार्ग उपलब्ध नहीं है। प्रवेश का संकेत देखें या कोई दूसरा प्रारंभ स्थल चुनें।';

  @override
  String walkingStep(int metres, String path, String destination) {
    return '$path से $destination की ओर $metres मीटर चलें।';
  }

  @override
  String routeStart(String landmark) {
    return '$landmark से चलना शुरू करें।';
  }

  @override
  String get arrivedAt => 'केंद्र के प्रवेश पर';

  @override
  String get shareLocation => 'लाइव स्थान साझा करें';

  @override
  String get shareExplain =>
      'क्या इस फ़ोन का स्थान 30 मिनट के लिए अधिकृत कर्मचारियों से साझा करें? आप कभी भी बंद कर सकते हैं। मार्ग के लिए साझा करना ज़रूरी नहीं है।';

  @override
  String get stopLocation => 'स्थान साझा करना बंद करें';

  @override
  String get assistanceCode => 'सहायता कोड';

  @override
  String get untilTime => 'साझा करने का अंतिम समय';

  @override
  String get delayedLocation => 'अपडेट में देरी';

  @override
  String get sharingEnded => 'साझा करना समाप्त';

  @override
  String get sharingFailed =>
      'साझा करना शुरू नहीं हुआ। नेटवर्क और सूचना अनुमति जाँचें।';

  @override
  String get searchCode => 'सहायता कोड खोजें';

  @override
  String get allSessions => 'सभी सत्र';

  @override
  String get noVisible => 'इस दृश्य में कोई सत्र नहीं';

  @override
  String get followSession => 'अनुसरण करें';

  @override
  String get releaseSession => 'अनुसरण बंद करें';

  @override
  String get refreshMap => 'सूची ताज़ा करें';

  @override
  String get accuracyLabel => 'अनुमानित सटीकता';

  @override
  String get metreUnit => 'मी';

  @override
  String get minuteUnit => 'मिनट';

  @override
  String get pickedCentre => 'चुना हुआ केंद्र';

  @override
  String get noCentres => 'कोई केंद्र नहीं मिला';

  @override
  String get closeMap => 'बंद करें';

  @override
  String get kmUnit => 'किमी';

  @override
  String get airDistance => 'अनुमानित सीधी दूरी';

  @override
  String get weakFeed => 'स्थान सेवा उपलब्ध नहीं है';

  @override
  String get editCentre => 'प्रवेश संपादित करें';

  @override
  String get signedOperator => 'ऑपरेटर';

  @override
  String get mapScope => 'मानचित्र क्षेत्र';

  @override
  String get allSectors => 'सभी सेक्टर';

  @override
  String get allKendras => 'सभी केंद्र';

  @override
  String get feedStatus => 'फ़ीड की स्थिति';

  @override
  String get lastFix => 'अंतिम जीपीएस स्थान';

  @override
  String get verifiedOnly =>
      'पैदल मार्ग के लिए सत्यापित खुला प्रवेश आवश्यक है।';

  @override
  String get latitudeLabel => 'अक्षांश';

  @override
  String get longitudeLabel => 'देशांतर';

  @override
  String get kendraIdLabel => 'केंद्र आईडी';

  @override
  String get viewNetwork => 'प्रकाशित पैदल मार्ग';

  @override
  String get nodesLabel => 'स्थल';

  @override
  String get changeOrigin => 'प्रारंभ स्थल बदलें';

  @override
  String get clearRoute => 'मार्ग बंद करें';

  @override
  String get sharePending => 'स्थान साझा करना शुरू हो रहा है…';

  @override
  String get caseLocal => 'केस के आँकड़े कर्मचारी के उपकरण पर उपलब्ध हैं।';

  @override
  String get appTitle => 'Kumbh Help 2027';

  @override
  String get appSubtitle => 'हरिद्वार कुंभ · खोया-पाया केंद्र · डेमो';

  @override
  String get sampleData => 'नमूना डेटा';

  @override
  String get footerNote =>
      'खोया-पाया रिकॉर्ड और डेमो SMS इसी उपकरण पर रहते हैं। मार्ग बताने के लिए सेवा आपके शुरुआती स्थान का उपयोग करती है। लाइव स्थान साझा करने पर अधिकृत कर्मचारी आपका स्थान देख सकते हैं।';

  @override
  String get resetDemo => 'डेमो डेटा फिर से शुरू करें';

  @override
  String get resetConfirm =>
      'सारी नई एंट्री और फ़ोटो मिट जाएँगी और नमूना डेटा वापस आ जाएगा।';

  @override
  String get resetDone => 'डेमो डेटा फिर से शुरू';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get close => 'बंद करें';

  @override
  String get saveFailed => 'दर्ज नहीं हो पाया, फिर कोशिश करें।';

  @override
  String get showNumber => 'नंबर दिखाएँ';

  @override
  String get hideNumber => 'नंबर छिपाएँ';

  @override
  String get roleLabel => 'उपयोगकर्ता';

  @override
  String get roleStaff => 'केंद्र कर्मचारी';

  @override
  String get rolePublic => 'यात्री';

  @override
  String get roleStaffHint =>
      'मिला सामान या व्यक्ति दर्ज करें, मिलान देखें, सत्यापन करके सौंपें';

  @override
  String get rolePublicHint =>
      'मिला सामान देखें, खोया दर्ज करें, अपनी रिपोर्ट देखें';

  @override
  String get yourKendraLabel => 'आपका केंद्र';

  @override
  String yourKendra(String name) {
    return 'आपका केंद्र: $name';
  }

  @override
  String kendraChanged(String name) {
    return 'केंद्र बदला: $name';
  }

  @override
  String get kendraWeb => 'ऑनलाइन / ऐप';

  @override
  String kendraFull(String name, String id) {
    return '$name ($id)';
  }

  @override
  String get tabDash => 'डैशबोर्ड';

  @override
  String get tabFound => 'मिला: दर्ज करें';

  @override
  String get tabLost => 'खोया: रिपोर्ट';

  @override
  String get tabMatch => 'मिलान';

  @override
  String get tabVerify => 'सत्यापन व सौंपना';

  @override
  String get tabRecs => 'रजिस्टर';

  @override
  String get tabBand => 'बच्चों का QR बैंड';

  @override
  String get tabPSearch => 'मिला सामान देखें';

  @override
  String get tabPReport => 'खोया दर्ज करें';

  @override
  String get tabPTrack => 'अपनी रिपोर्ट देखें';

  @override
  String get tabPKendra => 'केंद्र कहाँ हैं';

  @override
  String catName(String cat) {
    String _temp0 = intl.Intl.selectLogic(cat, {
      'bag': 'बैग / अटैची',
      'purse': 'पर्स / बटुआ',
      'mobile': 'मोबाइल',
      'docs': 'कागज़ात / ID',
      'jewel': 'गहने',
      'keys': 'चाबी',
      'clothes': 'कपड़े / जूते',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String colorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'लाल',
      'blue': 'नीला',
      'green': 'हरा',
      'black': 'काला',
      'white': 'सफ़ेद',
      'yellow': 'पीला / सुनहरा',
      'brown': 'भूरा',
      'grey': 'ग्रे / चाँदी',
      'pink': 'गुलाबी',
      'orange': 'नारंगी',
      'multi': 'कई रंग',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String personLabel(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'boy': 'बालक',
      'girl': 'बालिका',
      'oldMan': 'बुज़ुर्ग पुरुष',
      'oldWoman': 'बुज़ुर्ग महिला',
      'woman': 'महिला',
      'other': 'पुरुष',
    });
    return '$_temp0';
  }

  @override
  String titlePersonAge(String label, int age) {
    return '$label, लगभग $age वर्ष';
  }

  @override
  String idTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'aadhaar': 'आधार',
      'voter': 'वोटर ID',
      'driving': 'ड्राइविंग लाइसेंस',
      'ration': 'राशन कार्ड',
      'other': 'अन्य सरकारी ID',
    });
    return '$_temp0';
  }

  @override
  String get statusStoredItem => 'केंद्र पर जमा';

  @override
  String get statusStoredPerson => 'केंद्र पर सुरक्षित';

  @override
  String get statusReturnedItem => 'सौंपा गया';

  @override
  String get statusReturnedPerson => 'परिवार से मिलाया';

  @override
  String get statusThana => 'थाने/मालखाने भेजा';

  @override
  String get statusOpen => 'खोज जारी';

  @override
  String get statusClosed => 'मिल गया';

  @override
  String recName(String name) {
    return 'नाम: $name';
  }

  @override
  String recClothes(String clothes) {
    return 'कपड़े: $clothes';
  }

  @override
  String recLastSeen(String place, String time) {
    return 'आख़िरी बार देखा: $place · $time';
  }

  @override
  String recFoundAt(String place, String time) {
    return 'मिला: $place · $time';
  }

  @override
  String recKendra(String kendra) {
    return 'केंद्र: $kendra';
  }

  @override
  String recRack(String rack) {
    return 'रैक $rack';
  }

  @override
  String recRegisteredAt(String kendra) {
    return 'दर्ज: $kendra';
  }

  @override
  String recReportBy(String name, String mobile) {
    return 'रिपोर्ट: $name · $mobile';
  }

  @override
  String recDepositedBy(String name) {
    return 'जमा किया: $name';
  }

  @override
  String agoMinutes(int n) {
    return '$n मिनट पहले';
  }

  @override
  String agoHours(int n) {
    return '$n घंटे पहले';
  }

  @override
  String agoDays(int n) {
    return '$n दिन पहले';
  }

  @override
  String waitingSince(String ago) {
    return '$ago से';
  }

  @override
  String get whyToken => 'QR बैंड टोकन एक';

  @override
  String get whyCategory => 'श्रेणी एक';

  @override
  String get whyColor => 'रंग मिला';

  @override
  String get whyAge => 'उम्र मिलती';

  @override
  String whyWords(String words) {
    return 'शब्द: $words';
  }

  @override
  String get whyTime => 'समय ठीक';

  @override
  String get whyPlace => 'पास की जगह';

  @override
  String scoreLine(int score, String why) {
    return '$score% · $why';
  }

  @override
  String get flowFound => 'मिला';

  @override
  String get flowTagged => 'केंद्र पर दर्ज + टैग';

  @override
  String get flowMatched => 'अपने आप मिलान';

  @override
  String get flowVerified => 'OTP + पहचान + ID';

  @override
  String get flowReturned => 'सौंपा, रसीद';

  @override
  String get statWaiting => 'प्रतीक्षारत लोग';

  @override
  String get statItems => 'जमा सामान';

  @override
  String get statOpen => 'खुली रिपोर्ट';

  @override
  String get statMatches => 'संभावित मिलान';

  @override
  String get statReturned => '24 घंटे में सौंपे';

  @override
  String get dashWaitingTitle => 'केंद्रों पर इंतज़ार कर रहे लोग';

  @override
  String get dashWaitingEmpty => 'अभी कोई नहीं।';

  @override
  String get dashMatchesTitle => 'नए संभावित मिलान';

  @override
  String get dashMatchesEmpty => 'कोई नया मिलान नहीं।';

  @override
  String get dashPerKendraTitle => 'हर केंद्र पर जमा (सामान + लोग)';

  @override
  String dashPerKendraNote(int count) {
    return 'सभी $count केंद्र एक ही रजिस्टर देखते हैं, इसलिए हरिद्वार में खोई चीज़ ऋषिकेश के केंद्र पर भी दिख जाती है।';
  }

  @override
  String get verifyShort => 'सत्यापन';

  @override
  String get subItem => 'सामान';

  @override
  String get subPersonFound => 'व्यक्ति / बच्चा मिला';

  @override
  String get subPersonLost => 'व्यक्ति / बच्चा खोया';

  @override
  String get fCat => 'सामान का प्रकार';

  @override
  String get fColor => 'रंग';

  @override
  String get fColorPick => '— रंग चुनें —';

  @override
  String get fBrand => 'कंपनी / निशान';

  @override
  String get fBrandHint => 'जैसे VIP, Redmi, टूटा हैंडल';

  @override
  String get fPnameFound => 'नाम (अगर बता पाए)';

  @override
  String get fPnameLost => 'खोए व्यक्ति का नाम';

  @override
  String get fAge => 'उम्र (लगभग)';

  @override
  String get fGender => 'लिंग';

  @override
  String get fGenderPick => '— चुनें —';

  @override
  String get fGenderM => 'पुरुष / बालक';

  @override
  String get fGenderF => 'महिला / बालिका';

  @override
  String get fClothes => 'कपड़े';

  @override
  String get fClothesHint => 'जैसे लाल स्वेटर, नीली पैंट';

  @override
  String get fToken => 'QR बैंड टोकन (अगर हाथ पर बैंड है)';

  @override
  String get fTokenHint => 'जैसे 7Q4-XK9';

  @override
  String get check => 'जाँचें';

  @override
  String get fDescFound => 'सामान्य विवरण (यात्रियों को दिखेगा)';

  @override
  String get fDescFoundHint => 'ऐसा विवरण जो सबको दिखाया जा सके';

  @override
  String get fDescLost => 'विवरण';

  @override
  String get fDescLostHint => 'जितना याद हो, लिखें';

  @override
  String get fSecret => 'गुप्त पहचान: सिर्फ़ कर्मचारी देखेंगे';

  @override
  String get fSecretHint =>
      'अंदर क्या है, नकद कितना, कोई ख़ास निशान। दावेदार से यही पूछा जाएगा।';

  @override
  String get fPlaceFound => 'कहाँ मिला';

  @override
  String get fPlaceLost => 'आख़िरी बार कहाँ देखा';

  @override
  String get fTimeFound => 'कब मिला';

  @override
  String get fTimeLost => 'कब खोया';

  @override
  String get fNameFound => 'जमा करने वाले का नाम';

  @override
  String get fNameLost => 'आपका नाम';

  @override
  String get fMobileFound => 'उनका मोबाइल (वैकल्पिक)';

  @override
  String get fMobileLost => 'आपका मोबाइल (OTP इसी पर आएगा)';

  @override
  String get fPhoto => 'फ़ोटो (वैकल्पिक)';

  @override
  String get fPhotoDocsNote => 'कागज़ात की फ़ोटो में पूरा ID नंबर न आए।';

  @override
  String get photoCamera => 'कैमरा';

  @override
  String get photoGallery => 'गैलरी';

  @override
  String get photoRemove => 'फ़ोटो हटाएँ';

  @override
  String get photoFailed => 'यह फ़ोटो नहीं खुली';

  @override
  String get submitFound => 'दर्ज करें और टैग बनाएँ';

  @override
  String get submitLost => 'रिपोर्ट दर्ज करें';

  @override
  String get errRequired => 'यह ज़रूरी है';

  @override
  String get errMobile => '10 अंक का नंबर';

  @override
  String errAge(int max) {
    return '1 से $max के बीच';
  }

  @override
  String savedToast(String id) {
    return '$id दर्ज हो गया';
  }

  @override
  String get foundTitle => 'जो मिला, उसे दर्ज करें';

  @override
  String get foundIntro =>
      'कोई भी व्यक्ति सामान या बिछड़ा बच्चा केंद्र पर लाए तो यहाँ दर्ज करें। सामान पर टैग लगता है और रैक नंबर मिलता है।';

  @override
  String get foundSaved => 'दर्ज हो गया';

  @override
  String foundPutOnRack(String rack) {
    return 'रैक $rack पर रखें';
  }

  @override
  String get foundTagNote =>
      'यह टैग प्रिंट करके सामान पर लगाएँ। QR स्कैन करने पर रजिस्टर का रिकॉर्ड खुलेगा।';

  @override
  String foundMatched(int count) {
    return '$count खोया रिपोर्ट से मिलान मिला, और उन्हें SMS चला गया।';
  }

  @override
  String get seeMatches => 'मिलान देखें';

  @override
  String get nextEntry => 'अगली एंट्री';

  @override
  String get lostTitleStaff => 'खोया रिपोर्ट दर्ज करें';

  @override
  String get lostTitlePublic => 'आपका कुछ खो गया?';

  @override
  String get lostIntro =>
      'सामान हो या परिवार का कोई सदस्य, यहाँ लिखें। मोबाइल नंबर ज़रूरी है, क्योंकि मिलान होने पर SMS और सौंपते समय OTP इसी पर आएगा।';

  @override
  String lostSaved(String id) {
    return 'रिपोर्ट दर्ज: $id';
  }

  @override
  String lostSmsSent(String name) {
    return '$name को SMS में रिपोर्ट नंबर भेज दिया गया है।';
  }

  @override
  String lostHasMatches(int count) {
    return '$count संभावित मिलान अभी केंद्रों पर हैं';
  }

  @override
  String get lostNoMatches =>
      'अभी कोई मिलान नहीं है। नया सामान या व्यक्ति दर्ज होते ही अपने आप मिलान होगा और SMS जाएगा।';

  @override
  String get newReport => 'नई रिपोर्ट';

  @override
  String get paTitle => 'उद्घोषणा (PA) का पाठ';

  @override
  String get paCopy => 'पाठ कॉपी करें';

  @override
  String get paShare => 'भेजें';

  @override
  String get copied => 'कॉपी हो गया';

  @override
  String paWearing(String clothes) {
    return ', $clothes पहने,';
  }

  @override
  String paNamed(String name) {
    return '$name नाम ';
  }

  @override
  String paPerson(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'boy': 'बालक',
      'girl': 'बालिका',
      'oldMan': 'बुज़ुर्ग पुरुष',
      'oldWoman': 'बुज़ुर्ग महिला',
      'woman': 'महिला',
      'other': 'पुरुष',
    });
    return '$_temp0';
  }

  @override
  String paFound(
    String age,
    String gender,
    String label,
    String wearing,
    String kendra,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'की एक',
      'other': 'का एक',
    });
    return 'ध्यान दें। लगभग $age वर्ष $_temp0 $label$wearing खोया-पाया केंद्र $kendra पर सुरक्षित है। इनके परिजन कृपया तुरंत इस केंद्र पर पहुँचें।';
  }

  @override
  String paFoundNoAge(
    String label,
    String wearing,
    String kendra,
    String gender,
  ) {
    return 'ध्यान दें। एक $label$wearing खोया-पाया केंद्र $kendra पर सुरक्षित है। इनके परिजन कृपया तुरंत इस केंद्र पर पहुँचें।';
  }

  @override
  String paLost(
    String named,
    String gender,
    String age,
    String label,
    String wearing,
    String place,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {'f': 'की', 'other': 'का'});
    String _temp1 = intl.Intl.selectLogic(gender, {'f': 'की', 'other': 'का'});
    String _temp2 = intl.Intl.selectLogic(gender, {'f': 'गई', 'other': 'गया'});
    return 'ध्यान दें। $named$_temp0 लगभग $age वर्ष $_temp1 $label$wearing $place के पास अपने परिवार से बिछड़ $_temp2 है। जो भी देखे, कृपया नज़दीकी खोया-पाया केंद्र पर पहुँचाएँ।';
  }

  @override
  String paLostNoAge(
    String label,
    String named,
    String wearing,
    String place,
    String gender,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {'f': 'गई', 'other': 'गया'});
    return 'ध्यान दें। $namedएक $label$wearing $place के पास अपने परिवार से बिछड़ $_temp0 है। जो भी देखे, कृपया नज़दीकी खोया-पाया केंद्र पर पहुँचाएँ।';
  }

  @override
  String get matchTitle => 'संभावित मिलान';

  @override
  String get matchIntro =>
      'हर खुली खोया-रिपोर्ट की तुलना हर केंद्र पर जमा चीज़ से होती है: श्रेणी, रंग, उम्र, विवरण के शब्द, समय और जगह की दूरी देखकर। फ़ैसला हमेशा कर्मचारी सत्यापन के बाद करता है।';

  @override
  String get matchLost => 'खोया रिपोर्ट';

  @override
  String get matchFound => 'केंद्र पर मिला';

  @override
  String get matchEmpty => 'अभी कोई संभावित मिलान नहीं।';

  @override
  String get verifyStart => 'सत्यापन शुरू करें';

  @override
  String get verifyTitle => 'सत्यापन व सौंपना';

  @override
  String get verifyPickIntro =>
      '\"मिलान\" टैब से जोड़ी चुनें, या यहाँ हाथ से चुनें। अगर दावेदार सीधे केंद्र पर आए हैं तो पहले उनकी खोया-रिपोर्ट दर्ज करें।';

  @override
  String get verifyPickLost => 'खोया रिपोर्ट (दावेदार)';

  @override
  String get verifyPickFound => 'केंद्र पर जमा';

  @override
  String get verifyPickNone => 'इस तरह का कुछ केंद्रों पर जमा नहीं है।';

  @override
  String get verifyNewLost => 'नई खोया रिपोर्ट';

  @override
  String verifyPairTitle(String lost, String found) {
    return 'सत्यापन: $lost ↔ $found';
  }

  @override
  String verifyPairIntro(int score) {
    return 'मिलान स्कोर $score%। सारे क़दम पूरे होने पर ही \"सौंप दें\" बटन खुलेगा।';
  }

  @override
  String get verifyClaimant => 'दावेदार की रिपोर्ट';

  @override
  String get verifyStored => 'केंद्र पर जमा';

  @override
  String get vOtpTitle => 'मोबाइल OTP';

  @override
  String vOtpNote(String mobile) {
    return 'रिपोर्ट वाले नंबर $mobile पर OTP जाएगा। दावेदार अपने फ़ोन में देखकर बताए।';
  }

  @override
  String get vOtpSend => 'OTP भेजें';

  @override
  String get vOtpResend => 'OTP फिर भेजें';

  @override
  String get vOtpHint => '4 अंक';

  @override
  String get vOtpSent => 'OTP भेजा गया — डेमो SMS पैनल देखें';

  @override
  String get vSecretTitle => 'गुप्त पहचान पूछें';

  @override
  String get vSecretNote =>
      'दावेदार से पूछें: अंदर क्या है, कोई ख़ास निशान? उसका जवाब इससे मिलाएँ (सिर्फ़ कर्मचारी के लिए):';

  @override
  String get vSecretNone => 'गुप्त विवरण दर्ज नहीं है';

  @override
  String get vSecretYes => 'जवाब मेल खाता है';

  @override
  String get vSecretNo => 'मेल नहीं खाता';

  @override
  String get vSecretOk => 'मेल खाता है।';

  @override
  String get vSecretWarn =>
      'विवरण मेल नहीं खाता। सामान न सौंपें। ज़रूरत हो तो वरिष्ठ अधिकारी को बुलाएँ।';

  @override
  String get vIdentTitle => 'पहचान की पुष्टि';

  @override
  String get vIdentNote => 'कम से कम एक तरीका चुनें:';

  @override
  String get vIdentBand => 'QR बैंड टोकन मिला';

  @override
  String get vIdentChild => 'बच्चे/व्यक्ति ने पहचाना';

  @override
  String get vIdentPhoto => 'परिवार के फ़ोन की फ़ोटो से मिलान';

  @override
  String get vIdentTokenSame => 'QR टोकन दोनों रिकॉर्ड में एक है।';

  @override
  String get vIdTitle => 'पहचान पत्र';

  @override
  String get vIdNote => 'पूरा नंबर दर्ज न करें, सिर्फ़ आख़िरी 4 अंक।';

  @override
  String get vIdPick => '— ID —';

  @override
  String get vIdLast4 => 'आख़िरी 4 अंक';

  @override
  String get vOfficerItem => 'सौंपने वाला अधिकारी';

  @override
  String get vOfficerPerson => 'पुलिस अधिकारी की मौजूदगी';

  @override
  String get vOfficerHint => 'नाम और बैज नंबर';

  @override
  String get vSupervisorNote =>
      'कीमती सामान है, इसलिए वरिष्ठ अधिकारी की अनुमति भी चाहिए:';

  @override
  String get vSupervisorHint => 'वरिष्ठ अधिकारी का नाम';

  @override
  String get vPhotoTitle => 'सौंपते समय फ़ोटो (वैकल्पिक)';

  @override
  String get vHandItem => 'सामान सौंप दें';

  @override
  String get vHandPerson => 'परिवार को सौंपें';

  @override
  String get vDoneItem => 'सामान सौंप दिया गया';

  @override
  String get vDonePerson => 'परिवार से मिला दिया गया';

  @override
  String get vDoneToast => 'सौंपना दर्ज हो गया';

  @override
  String vReceipt(String id) {
    return 'रसीद $id';
  }

  @override
  String vReceiptTo(String name, String idType, String last4) {
    return 'पाने वाले: $name · $idType xxxx$last4';
  }

  @override
  String vReceiptOfficer(String officer) {
    return 'अधिकारी: $officer';
  }

  @override
  String vReceiptSupervisor(String name) {
    return 'अनुमति: $name';
  }

  @override
  String vDoneNote(String mobile) {
    return 'रसीद का SMS $mobile पर गया। रजिस्टर में दोनों रिकॉर्ड बंद हो गए।';
  }

  @override
  String get vDoneWiped => 'दोनों रिकॉर्ड की फ़ोटो मिटा दी गई।';

  @override
  String get vNext => 'अगला सत्यापन';

  @override
  String get vSeeRegister => 'रजिस्टर देखें';

  @override
  String get recsTitle => 'रजिस्टर';

  @override
  String recsIntro(int days) {
    return 'सभी केंद्रों की एंट्री एक जगह। सामान $days दिन तक कोई लेने न आए तो उसे थाने के मालखाने भेजें (यह अवधि सुझाव भर है, नियम पुलिस तय करेगी)।';
  }

  @override
  String get rKind => 'प्रकार';

  @override
  String get rStatus => 'स्थिति';

  @override
  String get rKendra => 'केंद्र';

  @override
  String get rSearch => 'खोजें';

  @override
  String get rSearchHint => 'ID, नाम, विवरण';

  @override
  String get rAll => 'सभी';

  @override
  String get rKindFound => 'मिला';

  @override
  String get rKindLost => 'खोया रिपोर्ट';

  @override
  String get rStatusOpen => 'खुली / जमा';

  @override
  String get rStatusDone => 'बंद / सौंपा';

  @override
  String get rStatusThana => 'थाने भेजा';

  @override
  String get rOnline => 'ऑनलाइन';

  @override
  String get rEmpty => 'कोई रिकॉर्ड नहीं मिला।';

  @override
  String get rMore => 'और दिखाएँ';

  @override
  String rHanded(String to, String time) {
    return 'सौंपा: $to, $time';
  }

  @override
  String get thanaSend => 'थाने भेजें';

  @override
  String thanaConfirm(String id) {
    return 'क्या रिकॉर्ड $id को पुलिस मालखाने (थाने) भेजें?';
  }

  @override
  String get thanaTo => 'थाना मालखाना';

  @override
  String thanaToast(String id) {
    return '$id थाने भेजा गया';
  }

  @override
  String get recordTitle => 'रिकॉर्ड';

  @override
  String get recordSecret => 'गुप्त पहचान (सिर्फ़ कर्मचारी)';

  @override
  String recordNotFound(String id) {
    return '$id रजिस्टर में नहीं है।';
  }

  @override
  String get recordCandidates => 'संभावित मिलान';

  @override
  String get bandTitle => 'बच्चों का QR बैंड';

  @override
  String get bandIntro =>
      'गेट पर एक मिनट में रजिस्ट्रेशन। बैंड में सिर्फ़ टोकन रहता है, नाम या फ़ोन नंबर नहीं। बच्चा मिलने पर वॉलंटियर टोकन स्कैन करता है और परिवार को सीधे SMS चला जाता है।';

  @override
  String get bandNew => 'नया रजिस्ट्रेशन';

  @override
  String get bandParent => 'अभिभावक का नाम';

  @override
  String get bandMobile => 'मोबाइल';

  @override
  String get bandChild => 'बच्चे का नाम';

  @override
  String get bandAge => 'उम्र';

  @override
  String get bandBoy => 'बालक';

  @override
  String get bandGirl => 'बालिका';

  @override
  String get bandGate => 'गेट';

  @override
  String get bandGateDefault => 'एंट्री गेट 3';

  @override
  String get bandIssue => 'बैंड जारी करें';

  @override
  String bandIssuedToast(String token) {
    return 'बैंड जारी: $token';
  }

  @override
  String get bandTagLine1 => 'कुंभ खोया-पाया · रजिस्टर्ड बच्चा';

  @override
  String get bandTagLine2 => 'बैंड पर न नाम, न नंबर';

  @override
  String get bandCheckTitle => 'बैंड स्कैन / टोकन जाँचें';

  @override
  String get bandCheckNote =>
      'फ़ोन कैमरे से QR स्कैन करें, या टोकन लिखें, जैसे 7Q4-XK9।';

  @override
  String get bandToken => 'टोकन';

  @override
  String bandIssuedList(int count) {
    return 'जारी बैंड ($count)';
  }

  @override
  String bandChildLine(String child, int age) {
    return '$child, $age वर्ष';
  }

  @override
  String bandParentLine(String parent, String mobile) {
    return '$parent · $mobile';
  }

  @override
  String bandFound(String child, int age) {
    return 'रजिस्टर्ड बच्चा: $child, $age वर्ष';
  }

  @override
  String bandFoundParent(String parent, String mobile) {
    return 'अभिभावक $parent · $mobile (नंबर छिपा है)';
  }

  @override
  String get bandAlert => 'परिवार को SMS भेजें';

  @override
  String get bandAlertToast => 'परिवार को SMS भेजा गया';

  @override
  String get bandRegister => 'केंद्र पर दर्ज करें';

  @override
  String get bandUnknown => 'यह टोकन रजिस्टर में नहीं है।';

  @override
  String get scan => 'QR स्कैन करें';

  @override
  String get scanTitle => 'QR स्कैन';

  @override
  String get scanHelp =>
      'सामान का टैग, बच्चे का बैंड या रसीद का QR कैमरे के सामने रखें।';

  @override
  String get scanManual => 'या ID / टोकन लिखें';

  @override
  String get scanOpen => 'खोलें';

  @override
  String get scanUnknown => 'यह QR इस ऐप का नहीं है।';

  @override
  String get scanNoCamera => 'कैमरा नहीं खुला। नीचे ID या टोकन लिखें।';

  @override
  String get psTitle => 'केंद्रों पर जमा सामान';

  @override
  String get psIntro =>
      'यहाँ सिर्फ़ सामान्य विवरण दिखता है। अपना सामान लेने के लिए केंद्र पर जाएँ: वहाँ OTP, पहचान पत्र और सामान की गुप्त पहचान से सत्यापन होगा।';

  @override
  String psPersonSafe(String who, String kendra) {
    return '$who: $kendra पर सुरक्षित';
  }

  @override
  String get psAll => 'सभी';

  @override
  String get psEmpty => 'इस श्रेणी में कुछ जमा नहीं है।';

  @override
  String get psNotSeen => 'आपका सामान नहीं दिखा?';

  @override
  String get ptField => 'रिपोर्ट नंबर या मोबाइल नंबर';

  @override
  String get ptHint => 'जैसे KP2-L-0001';

  @override
  String get ptSee => 'देखें';

  @override
  String get ptNone => 'इस नंबर से कोई रिपोर्ट नहीं मिली।';

  @override
  String get ptStep1 => 'रिपोर्ट दर्ज';

  @override
  String get ptStep2 => 'संभावित मिलान मिला';

  @override
  String get ptStep3 => 'सौंपा गया';

  @override
  String get ptHasMatch =>
      'आपकी चीज़ से मिलता-जुलता कुछ केंद्र पर है। SMS में दिए केंद्र पर पहचान पत्र लेकर जाएँ।';

  @override
  String get pkTitle => 'खोया-पाया केंद्र';

  @override
  String get pkIntro =>
      'सभी केंद्र आपस में जुड़े हैं, इसलिए किसी भी केंद्र पर जाकर रिपोर्ट कर सकते हैं। आपात स्थिति में 112 पर कॉल करें।';

  @override
  String get pkCall => '112 पर कॉल करें';

  @override
  String pkOpen(String id) {
    return '$id · 24 घंटे खुला';
  }

  @override
  String pkCount(int count) {
    return '$count चीज़ें / लोग जमा';
  }

  @override
  String get pkNote =>
      'केंद्रों की जगहें सांकेतिक हैं; असली सूची मेला प्रशासन देगा।';

  @override
  String get languageName => 'हिन्दी';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get safeStorage => 'तिजोरी';

  @override
  String get smsDemo => 'SMS (डेमो)';

  @override
  String get smsEmpty => 'अभी कोई SMS नहीं भेजा गया।';

  @override
  String smsMeta(String to, String time) {
    return '$to को · $time';
  }

  @override
  String smsMatch(String lost, String sub, String kendra) {
    String _temp0 = intl.Intl.selectLogic(sub, {
      'person': 'व्यक्ति',
      'other': 'सामान',
    });
    return 'खोया-पाया: आपकी रिपोर्ट $lost से मिलता-जुलता $_temp0 $kendra केंद्र पर है। पहचान पत्र लेकर वहाँ पहुँचें।';
  }

  @override
  String smsLostSaved(String lost) {
    return 'खोया-पाया: आपकी रिपोर्ट $lost दर्ज हो गई। मिलान होते ही SMS आएगा।';
  }

  @override
  String smsOtp(String otp) {
    return 'खोया-पाया: सौंपने का OTP $otp है। इसे सिर्फ़ केंद्र पर कर्मचारी को बताएँ।';
  }

  @override
  String smsHandover(String sub, String found, String kendra, String time) {
    String _temp0 = intl.Intl.selectLogic(sub, {
      'person': 'आपके परिजन आपको सौंप दिए गए',
      'other': 'आपका सामान आपको सौंप दिया गया',
    });
    return 'खोया-पाया: $_temp0। रसीद $found, $kendra, $time।';
  }

  @override
  String smsBandAlert(String child, String kendra, String token) {
    return 'खोया-पाया: आपका बच्चा $child मिल गया है और $kendra केंद्र पर सुरक्षित है। टोकन $token वाला SMS और पहचान पत्र लेकर आएँ।';
  }

  @override
  String smsBandSafe(String child, String kendra, String token) {
    return 'खोया-पाया: आपका बच्चा $child $kendra केंद्र पर सुरक्षित है। टोकन $token वाला SMS और पहचान पत्र लेकर आएँ।';
  }

  @override
  String smsBandIssued(String child, String token) {
    return 'खोया-पाया: $child का रजिस्ट्रेशन हो गया। बैंड टोकन $token। यह SMS संभालकर रखें।';
  }
}
