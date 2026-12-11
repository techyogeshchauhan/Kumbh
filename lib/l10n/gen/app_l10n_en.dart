// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get accountYatriLogin => 'Yatri sign-in';

  @override
  String get accountStaffLogin => 'Staff sign-in';

  @override
  String get accountRegister => 'Create a Yatri account';

  @override
  String get accountYatriEntry => 'Yatri sign-in / registration';

  @override
  String get accountTitle => 'My account';

  @override
  String get accountEmail => 'Email address';

  @override
  String get accountName => 'Full name';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountShowPassword => 'Show password';

  @override
  String get accountHidePassword => 'Hide password';

  @override
  String get accountNewPassword => 'New password';

  @override
  String get accountPasswordLength => 'Use at least 15 characters.';

  @override
  String get accountForgot => 'Forgot password?';

  @override
  String get accountSend => 'Send email code';

  @override
  String get accountResendCode => 'Resend email code';

  @override
  String get accountSendCodeFirst => 'Send a code to this email address first.';

  @override
  String get accountRequestNewCode => 'Request a new email code and try again.';

  @override
  String get accountCode => 'Six-digit code';

  @override
  String get accountVerify => 'Verify code';

  @override
  String get accountCodeSent =>
      'If the address is eligible, a code will arrive by email.';

  @override
  String get accountPhoto => 'Take a photo';

  @override
  String get accountRetake => 'Retake photo';

  @override
  String get accountPhotoRequired => 'Take a camera photo to continue.';

  @override
  String get accountPhotoError =>
      'Camera unavailable. Check permissions and try again.';

  @override
  String get accountSubmit => 'Continue';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountDone => 'Saved. Sign in to continue.';

  @override
  String get accountError =>
      'Could not complete the request. Check the details and try again.';

  @override
  String get accountUnavailable =>
      'Account service is unavailable. Try again when you are online.';

  @override
  String get accountThrottle => 'Too many attempts. Wait and try again.';

  @override
  String get accountSetup =>
      'Add this key to your authenticator app, then enter its current code.';

  @override
  String get accountCentral => 'Central Staff account';

  @override
  String get accountShift => 'Start on-duty sharing';

  @override
  String get accountShiftExplain =>
      'Authorised staff can see your live location while sharing is on. You can stop sharing at any time.';

  @override
  String get accountWorkspace => 'Open kendra workspace';

  @override
  String get accountAndroid => 'Live sharing is available in the Android app.';

  @override
  String get accountProfilePhotoNotice =>
      'Your registration photo is visible to authorised Super Admins. Sign-in photos are discarded after validation.';

  @override
  String get centreOverview => 'Centre overview';

  @override
  String get workspaceSettings => 'Settings';

  @override
  String get settingsRole => 'Role';

  @override
  String get saveSettings => 'Save';

  @override
  String get navigation => 'Navigation';

  @override
  String get handoverProcess => 'Handover process';

  @override
  String get accessLog => 'Operator activity';

  @override
  String get operatorName => 'Operator name';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get signOutControl => 'Sign out';

  @override
  String get loginFailed =>
      'Sign-in failed. Check your credentials and connection.';

  @override
  String get liveMap => 'Live map';

  @override
  String get liveSessions => 'Live sessions';

  @override
  String get staleSessions => 'Last seen';

  @override
  String get openCentres => 'Verified open kendras';

  @override
  String get waitingFix => 'Waiting for GPS';

  @override
  String get feedTime => 'Last feed update';

  @override
  String get disconnected => 'Disconnected · reconnecting';

  @override
  String get manageCentres => 'Manage kendras';

  @override
  String get newCentre => 'Add kendra';

  @override
  String get entrance => 'Entrance';

  @override
  String get openCentre => 'Open';

  @override
  String get closedCentre => 'Closed';

  @override
  String get illustrative => 'Sample entrance';

  @override
  String get verifiedEntrance => 'Verified entrance';

  @override
  String get sectorLabel => 'Sector';

  @override
  String get landmarkLabel => 'Approach landmark';

  @override
  String get hoursLabel => 'Opening hours';

  @override
  String get publishCentre => 'Publish entrance';

  @override
  String get reviewCentre => 'Preview entrance';

  @override
  String get invalidFields => 'Check the ID, both names and coordinates.';

  @override
  String get mapView => 'Map';

  @override
  String get listView => 'List';

  @override
  String get cachedDirectory => 'Offline directory · status may have changed';

  @override
  String get sampleDirectory => 'Illustrative kendra directory';

  @override
  String get liveUnverifiedDirectory =>
      'Kendra directory · entrances pending verification';

  @override
  String get nearestWalk => 'Nearest open kendra on foot';

  @override
  String get walkingDirections => 'Walking directions';

  @override
  String get myLocation => 'Use my location';

  @override
  String get manualOrigin => 'Start at a landmark';

  @override
  String get gpsUnavailable =>
      'Location unavailable. Check permission and GPS or choose a landmark.';

  @override
  String get weakGps =>
      'Location is approximate. Wait for a better fix or select a landmark.';

  @override
  String get noRoute =>
      'No current walking route. Check the entrance landmark or choose another starting point.';

  @override
  String walkingStep(int metres, String path, String destination) {
    return 'Walk $metres m along $path toward $destination.';
  }

  @override
  String routeStart(String landmark) {
    return 'Start at $landmark.';
  }

  @override
  String get arrivedAt => 'At the kendra entrance';

  @override
  String get shareLocation => 'Share live location';

  @override
  String get shareExplain =>
      'Share this phone’s location with authorised staff for 30 minutes? You can stop at any time. Directions work without sharing.';

  @override
  String get stopLocation => 'Stop sharing';

  @override
  String get assistanceCode => 'Assistance code';

  @override
  String get untilTime => 'Sharing ends at';

  @override
  String get delayedLocation => 'Updates delayed';

  @override
  String get sharingEnded => 'Sharing has ended';

  @override
  String get sharingFailed =>
      'Sharing could not start. Check the connection and notification permission.';

  @override
  String get searchCode => 'Find assistance code';

  @override
  String get allSessions => 'All sessions';

  @override
  String get noVisible => 'No sessions in this view';

  @override
  String get followSession => 'Follow';

  @override
  String get releaseSession => 'Stop following';

  @override
  String get refreshMap => 'Refresh directory';

  @override
  String get accuracyLabel => 'Reported accuracy';

  @override
  String get metreUnit => 'm';

  @override
  String get minuteUnit => 'min';

  @override
  String get pickedCentre => 'Selected kendra';

  @override
  String get noCentres => 'No kendras match';

  @override
  String get closeMap => 'Close';

  @override
  String get kmUnit => 'km';

  @override
  String get airDistance => 'Approx. direct distance';

  @override
  String get weakFeed => 'Location service unavailable';

  @override
  String get editCentre => 'Edit entrance';

  @override
  String get signedOperator => 'Operator';

  @override
  String get mapScope => 'Map area';

  @override
  String get allSectors => 'All sectors';

  @override
  String get allKendras => 'All kendras';

  @override
  String get feedStatus => 'Feed status';

  @override
  String get lastFix => 'Last GPS fix';

  @override
  String get verifiedOnly =>
      'Walking directions require an open, verified entrance.';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String get kendraIdLabel => 'Kendra ID';

  @override
  String get viewNetwork => 'Published walking network';

  @override
  String get nodesLabel => 'landmarks';

  @override
  String get changeOrigin => 'Change starting point';

  @override
  String get clearRoute => 'End directions';

  @override
  String get sharePending => 'Starting sharing…';

  @override
  String get caseLocal => 'Case totals are available on the staff device.';

  @override
  String get appTitle => 'Kumbh Help 2027';

  @override
  String get appSubtitle => 'Haridwar Kumbh · Lost and found · Demo';

  @override
  String get sampleData => 'Sample data';

  @override
  String get footerNote =>
      'Lost-and-found records and demo SMS stay on this device. The route service uses your starting point for directions. Authorised staff can see your location when you turn on live sharing.';

  @override
  String get resetDemo => 'Reset demo data';

  @override
  String get resetConfirm =>
      'This will remove new entries and photos and restore the sample data.';

  @override
  String get resetDone => 'Demo data restored';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get saveFailed => 'Could not save. Please try again.';

  @override
  String get showNumber => 'Show number';

  @override
  String get hideNumber => 'Hide number';

  @override
  String get roleLabel => 'User';

  @override
  String get roleStaff => 'Centre staff';

  @override
  String get rolePublic => 'Pilgrim';

  @override
  String get roleStaffHint =>
      'Register found people or items, review matches and verify claims.';

  @override
  String get rolePublicHint =>
      'Browse found items, report a loss or track a report.';

  @override
  String get yourKendraLabel => 'Your centre';

  @override
  String yourKendra(String name) {
    return 'Your centre: $name';
  }

  @override
  String kendraChanged(String name) {
    return 'Centre changed to $name';
  }

  @override
  String get kendraWeb => 'Online / app';

  @override
  String kendraFull(String name, String id) {
    return '$name ($id)';
  }

  @override
  String get tabDash => 'Dashboard';

  @override
  String get tabFound => 'Register a find';

  @override
  String get tabLost => 'Report a loss';

  @override
  String get tabMatch => 'Matches';

  @override
  String get tabVerify => 'Verify & hand over';

  @override
  String get tabRecs => 'Register';

  @override
  String get tabBand => 'Child wristbands';

  @override
  String get tabPSearch => 'Browse finds';

  @override
  String get tabPReport => 'Report a loss';

  @override
  String get tabPTrack => 'Track a report';

  @override
  String get tabPKendra => 'Find a centre';

  @override
  String catName(String cat) {
    String _temp0 = intl.Intl.selectLogic(cat, {
      'bag': 'Bag / suitcase',
      'purse': 'Purse / wallet',
      'mobile': 'Mobile phone',
      'docs': 'Documents / ID',
      'jewel': 'Jewellery',
      'keys': 'Keys',
      'clothes': 'Clothes / shoes',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String colorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Red',
      'blue': 'Blue',
      'green': 'Green',
      'black': 'Black',
      'white': 'White',
      'yellow': 'Yellow / gold',
      'brown': 'Brown',
      'grey': 'Grey / silver',
      'pink': 'Pink',
      'orange': 'Orange',
      'multi': 'Multicoloured',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String personLabel(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'boy': 'Boy',
      'girl': 'Girl',
      'oldMan': 'Older man',
      'oldWoman': 'Older woman',
      'woman': 'Woman',
      'other': 'Man',
    });
    return '$_temp0';
  }

  @override
  String titlePersonAge(String label, int age) {
    return '$label, about $age years old';
  }

  @override
  String idTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'aadhaar': 'Aadhaar',
      'voter': 'Voter ID',
      'driving': 'Driving licence',
      'ration': 'Ration card',
      'other': 'Other government ID',
    });
    return '$_temp0';
  }

  @override
  String get statusStoredItem => 'Stored at centre';

  @override
  String get statusStoredPerson => 'Safe at centre';

  @override
  String get statusReturnedItem => 'Returned';

  @override
  String get statusReturnedPerson => 'Reunited with family';

  @override
  String get statusThana => 'Sent to police';

  @override
  String get statusOpen => 'Search open';

  @override
  String get statusClosed => 'Found';

  @override
  String recName(String name) {
    return 'Name: $name';
  }

  @override
  String recClothes(String clothes) {
    return 'Clothing: $clothes';
  }

  @override
  String recLastSeen(String place, String time) {
    return 'Last seen at $place · $time';
  }

  @override
  String recFoundAt(String place, String time) {
    return 'Found at $place · $time';
  }

  @override
  String recKendra(String kendra) {
    return 'Centre: $kendra';
  }

  @override
  String recRack(String rack) {
    return 'Storage: $rack';
  }

  @override
  String recRegisteredAt(String kendra) {
    return 'Registered at $kendra';
  }

  @override
  String recReportBy(String name, String mobile) {
    return 'Reported by $name · $mobile';
  }

  @override
  String recDepositedBy(String name) {
    return 'Brought in by $name';
  }

  @override
  String agoMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String waitingSince(String ago) {
    return 'Arrived $ago';
  }

  @override
  String get whyToken => 'Same wristband token';

  @override
  String get whyCategory => 'Same category';

  @override
  String get whyColor => 'Matching colour';

  @override
  String get whyAge => 'Similar age';

  @override
  String whyWords(String words) {
    return 'Shared words: $words';
  }

  @override
  String get whyTime => 'Times are consistent';

  @override
  String get whyPlace => 'Nearby locations';

  @override
  String scoreLine(int score, String why) {
    return '$score% · $why';
  }

  @override
  String get flowFound => 'Found';

  @override
  String get flowTagged => 'Register & tag';

  @override
  String get flowMatched => 'Match';

  @override
  String get flowVerified => 'Check OTP & ID';

  @override
  String get flowReturned => 'Hand over & issue receipt';

  @override
  String get statWaiting => 'People waiting';

  @override
  String get statItems => 'Stored items';

  @override
  String get statOpen => 'Open reports';

  @override
  String get statMatches => 'Possible matches';

  @override
  String get statReturned => 'Returned · 24h';

  @override
  String get dashWaitingTitle => 'People waiting at centres';

  @override
  String get dashWaitingEmpty => 'Nobody is waiting.';

  @override
  String get dashMatchesTitle => 'New possible matches';

  @override
  String get dashMatchesEmpty => 'No new matches.';

  @override
  String get dashPerKendraTitle => 'People and items at each centre';

  @override
  String dashPerKendraNote(int count) {
    return 'All $count centres share one register, so a loss reported in Haridwar can also be seen in Rishikesh.';
  }

  @override
  String get verifyShort => 'Verify';

  @override
  String get subItem => 'Item';

  @override
  String get subPersonFound => 'Found person / child';

  @override
  String get subPersonLost => 'Missing person / child';

  @override
  String get fCat => 'Item category';

  @override
  String get fColor => 'Colour';

  @override
  String get fColorPick => 'Choose a colour';

  @override
  String get fBrand => 'Brand / identifying mark';

  @override
  String get fBrandHint => 'For example, VIP, Redmi or a broken handle';

  @override
  String get fPnameFound => 'Name, if known';

  @override
  String get fPnameLost => 'Missing person’s name';

  @override
  String get fAge => 'Approximate age';

  @override
  String get fGender => 'Gender';

  @override
  String get fGenderPick => '— Choose —';

  @override
  String get fGenderM => 'Man / boy';

  @override
  String get fGenderF => 'Woman / girl';

  @override
  String get fClothes => 'Clothing';

  @override
  String get fClothesHint => 'For example, a red sweater and blue trousers';

  @override
  String get fToken => 'QR wristband token, if worn';

  @override
  String get fTokenHint => 'For example, 7Q4-XK9';

  @override
  String get check => 'Check';

  @override
  String get fDescFound => 'Public description';

  @override
  String get fDescFoundHint => 'Describe what pilgrims may see';

  @override
  String get fDescLost => 'Description';

  @override
  String get fDescLostHint => 'Write what you remember';

  @override
  String get fSecret => 'Private identification details (staff only)';

  @override
  String get fSecretHint =>
      'List the contents, cash amount or a distinctive mark to ask the claimant about.';

  @override
  String get fPlaceFound => 'Where was it found?';

  @override
  String get fPlaceLost => 'Where was it last seen?';

  @override
  String get fTimeFound => 'When was it found?';

  @override
  String get fTimeLost => 'When was it lost?';

  @override
  String get fNameFound => 'Name of the person who brought it in';

  @override
  String get fNameLost => 'Your name';

  @override
  String get fMobileFound => 'Their mobile number (optional)';

  @override
  String get fMobileLost => 'Your mobile number for the OTP';

  @override
  String get fPhoto => 'Photo (optional)';

  @override
  String get fPhotoDocsNote => 'Keep full ID numbers out of document photos.';

  @override
  String get photoCamera => 'Camera';

  @override
  String get photoGallery => 'Gallery';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoFailed => 'Could not open this photo';

  @override
  String get submitFound => 'Register and create tag';

  @override
  String get submitLost => 'Submit report';

  @override
  String get errRequired => 'Required';

  @override
  String get errMobile => 'Enter a 10-digit number';

  @override
  String errAge(int max) {
    return 'Enter an age from 1 to $max';
  }

  @override
  String savedToast(String id) {
    return 'Registered as $id';
  }

  @override
  String get foundTitle => 'Register a find';

  @override
  String get foundIntro =>
      'Record a person or item brought to the centre. For an item, attach its tag and use the assigned storage location.';

  @override
  String get foundSaved => 'Find registered';

  @override
  String foundPutOnRack(String rack) {
    return 'Store in $rack';
  }

  @override
  String get foundTagNote =>
      'Print this tag and attach it to the item. Scan the QR code to open its record.';

  @override
  String foundMatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lost reports matched. The reporters were sent an SMS.',
      one: 'One lost report matched. The reporter was sent an SMS.',
    );
    return '$_temp0';
  }

  @override
  String get seeMatches => 'View matches';

  @override
  String get nextEntry => 'Next entry';

  @override
  String get lostTitleStaff => 'File a lost report';

  @override
  String get lostTitlePublic => 'What have you lost?';

  @override
  String get lostIntro =>
      'Report a missing person or item. Use a mobile number where you can receive match alerts and the handover OTP.';

  @override
  String lostSaved(String id) {
    return 'Report filed: $id';
  }

  @override
  String lostSmsSent(String name) {
    return 'The report number was sent to $name by SMS.';
  }

  @override
  String lostHasMatches(int count) {
    return 'Possible matches at centres: $count';
  }

  @override
  String get lostNoMatches =>
      'No match yet. New entries are checked automatically. You will receive an SMS if a likely match is found.';

  @override
  String get newReport => 'New report';

  @override
  String get paTitle => 'Public address announcement';

  @override
  String get paCopy => 'Copy text';

  @override
  String get paShare => 'Share';

  @override
  String get copied => 'Copied';

  @override
  String paWearing(String clothes) {
    return ', wearing $clothes';
  }

  @override
  String paNamed(String name) {
    return ' named $name';
  }

  @override
  String paPerson(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'boy': 'A boy',
      'girl': 'A girl',
      'oldMan': 'An older man',
      'oldWoman': 'An older woman',
      'woman': 'A woman',
      'other': 'A man',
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
      'f': 'Her family',
      'other': 'His family',
    });
    return 'Attention please. $label, about $age years old$wearing, is safe at $kendra. $_temp0 is asked to come to the centre.';
  }

  @override
  String paFoundNoAge(
    String label,
    String wearing,
    String kendra,
    String gender,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'Her family',
      'other': 'His family',
    });
    return 'Attention please. $label$wearing, is safe at $kendra. $_temp0 is asked to come to the centre.';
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
    String _temp0 = intl.Intl.selectLogic(gender, {'f': 'her', 'other': 'him'});
    String _temp1 = intl.Intl.selectLogic(gender, {'f': 'her', 'other': 'him'});
    return 'Attention please. $label$named, about $age years old$wearing, has been separated from family near $place. If you see $_temp0, please bring $_temp1 to the nearest lost and found centre.';
  }

  @override
  String paLostNoAge(
    String label,
    String named,
    String wearing,
    String place,
    String gender,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {'f': 'her', 'other': 'him'});
    String _temp1 = intl.Intl.selectLogic(gender, {'f': 'her', 'other': 'him'});
    return 'Attention please. $label$named$wearing, has been separated from family near $place. If you see $_temp0, please bring $_temp1 to the nearest lost and found centre.';
  }

  @override
  String get matchTitle => 'Possible matches';

  @override
  String get matchIntro =>
      'Open reports are compared with finds at every centre using category, colour, age, description, time and location. Staff verify each claim before handing anything over.';

  @override
  String get matchLost => 'Lost report';

  @override
  String get matchFound => 'Found at centre';

  @override
  String get matchEmpty => 'No possible matches yet.';

  @override
  String get verifyStart => 'Start verification';

  @override
  String get verifyTitle => 'Verify & hand over';

  @override
  String get verifyPickIntro =>
      'Select a pair from Matches or choose the records below. If the claimant arrived without a lost report, file one first.';

  @override
  String get verifyPickLost => 'Lost report (claimant)';

  @override
  String get verifyPickFound => 'Found record';

  @override
  String get verifyPickNone =>
      'No finds of this type are currently at the centres.';

  @override
  String get verifyNewLost => 'New lost report';

  @override
  String verifyPairTitle(String lost, String found) {
    return 'Verify $lost ↔ $found';
  }

  @override
  String verifyPairIntro(int score) {
    return 'Match score: $score%. Complete all required checks to enable handover.';
  }

  @override
  String get verifyClaimant => 'Claimant’s report';

  @override
  String get verifyStored => 'Held at centre';

  @override
  String get vOtpTitle => 'Mobile OTP';

  @override
  String vOtpNote(String mobile) {
    return 'The code goes to $mobile, the number on the lost report. Ask the claimant to read it from their phone.';
  }

  @override
  String get vOtpSend => 'Send OTP';

  @override
  String get vOtpResend => 'Resend OTP';

  @override
  String get vOtpHint => '4 digits';

  @override
  String get vOtpSent => 'OTP sent — see the demo SMS panel.';

  @override
  String get vSecretTitle => 'Check private details';

  @override
  String get vSecretNote =>
      'Ask about the contents or a distinctive mark. Compare the answer with these staff-only details.';

  @override
  String get vSecretNone => 'No private details recorded';

  @override
  String get vSecretYes => 'Answer matches';

  @override
  String get vSecretNo => 'Answer does not match';

  @override
  String get vSecretOk => 'Answer confirmed.';

  @override
  String get vSecretWarn =>
      'The details do not match. Keep the item at the centre and ask a senior officer if needed.';

  @override
  String get vIdentTitle => 'Confirm identity';

  @override
  String get vIdentNote => 'Choose at least one way to confirm identity.';

  @override
  String get vIdentBand => 'Wristband token matched';

  @override
  String get vIdentChild => 'Person recognised the guardian';

  @override
  String get vIdentPhoto => 'Photo on family’s phone matched';

  @override
  String get vIdentTokenSame => 'Both records have the same wristband token.';

  @override
  String get vIdTitle => 'Identity document';

  @override
  String get vIdNote => 'Enter only the last four digits of the ID.';

  @override
  String get vIdPick => 'Choose an ID';

  @override
  String get vIdLast4 => 'Last 4 digits';

  @override
  String get vOfficerItem => 'Officer handing over the item';

  @override
  String get vOfficerPerson => 'Police officer present';

  @override
  String get vOfficerHint => 'Name and badge number';

  @override
  String get vSupervisorNote =>
      'A senior officer must also approve this valuable item.';

  @override
  String get vSupervisorHint => 'Senior officer’s name';

  @override
  String get vPhotoTitle => 'Handover photo (optional)';

  @override
  String get vHandItem => 'Hand over item';

  @override
  String get vHandPerson => 'Reunite with family';

  @override
  String get vDoneItem => 'Item returned';

  @override
  String get vDonePerson => 'Family reunited';

  @override
  String get vDoneToast => 'Handover recorded';

  @override
  String vReceipt(String id) {
    return 'Receipt $id';
  }

  @override
  String vReceiptTo(String name, String idType, String last4) {
    return 'Received by $name · $idType xxxx$last4';
  }

  @override
  String vReceiptOfficer(String officer) {
    return 'Officer: $officer';
  }

  @override
  String vReceiptSupervisor(String name) {
    return 'Approved by $name';
  }

  @override
  String vDoneNote(String mobile) {
    return 'The receipt was sent to $mobile. Both records are now closed.';
  }

  @override
  String get vDoneWiped => 'Photos from both records have been removed.';

  @override
  String get vNext => 'Next verification';

  @override
  String get vSeeRegister => 'Open register';

  @override
  String get recsTitle => 'Register';

  @override
  String recsIntro(int days) {
    return 'Entries from all centres appear here. Items unclaimed after $days days may be sent to police storage. The police set the final retention period.';
  }

  @override
  String get rKind => 'Type';

  @override
  String get rStatus => 'Status';

  @override
  String get rKendra => 'Centre';

  @override
  String get rSearch => 'Search';

  @override
  String get rSearchHint => 'ID, name or description';

  @override
  String get rAll => 'All';

  @override
  String get rKindFound => 'Found';

  @override
  String get rKindLost => 'Lost report';

  @override
  String get rStatusOpen => 'Open / in storage';

  @override
  String get rStatusDone => 'Closed / returned';

  @override
  String get rStatusThana => 'Sent to police';

  @override
  String get rOnline => 'Online';

  @override
  String get rEmpty => 'No records found.';

  @override
  String get rMore => 'Show more';

  @override
  String rHanded(String to, String time) {
    return 'Handed to $to · $time';
  }

  @override
  String get thanaSend => 'Send to police';

  @override
  String thanaConfirm(String id) {
    return 'Send record $id to the police property room?';
  }

  @override
  String get thanaTo => 'Police property room';

  @override
  String thanaToast(String id) {
    return '$id sent to police';
  }

  @override
  String get recordTitle => 'Record';

  @override
  String get recordSecret => 'Private identification details (staff only)';

  @override
  String recordNotFound(String id) {
    return 'Record $id was not found.';
  }

  @override
  String get recordCandidates => 'Possible matches';

  @override
  String get bandTitle => 'Children’s QR wristbands';

  @override
  String get bandIntro =>
      'Register at the gate. The band carries only a token. If the child is found, a volunteer can scan it and alert the family by SMS.';

  @override
  String get bandNew => 'Register a child';

  @override
  String get bandParent => 'Parent or guardian’s name';

  @override
  String get bandMobile => 'Mobile number';

  @override
  String get bandChild => 'Child’s name';

  @override
  String get bandAge => 'Age';

  @override
  String get bandBoy => 'Boy';

  @override
  String get bandGirl => 'Girl';

  @override
  String get bandGate => 'Gate';

  @override
  String get bandGateDefault => 'Entry Gate 3';

  @override
  String get bandIssue => 'Issue wristband';

  @override
  String bandIssuedToast(String token) {
    return 'Wristband issued: $token';
  }

  @override
  String get bandTagLine1 => 'Kumbh lost and found · Registered child';

  @override
  String get bandTagLine2 => 'Token only · No name or phone number';

  @override
  String get bandCheckTitle => 'Scan a band or check a token';

  @override
  String get bandCheckNote =>
      'Scan the QR code with your phone or enter a token such as 7Q4-XK9.';

  @override
  String get bandToken => 'Token';

  @override
  String bandIssuedList(int count) {
    return 'Issued wristbands ($count)';
  }

  @override
  String bandChildLine(String child, int age) {
    return '$child, age $age';
  }

  @override
  String bandParentLine(String parent, String mobile) {
    return '$parent · $mobile';
  }

  @override
  String bandFound(String child, int age) {
    return 'Registered child: $child, age $age';
  }

  @override
  String bandFoundParent(String parent, String mobile) {
    return 'Guardian: $parent · $mobile (masked)';
  }

  @override
  String get bandAlert => 'Alert family by SMS';

  @override
  String get bandAlertToast => 'Family alerted by SMS';

  @override
  String get bandRegister => 'Register at centre';

  @override
  String get bandUnknown => 'This token is not in the register.';

  @override
  String get scan => 'Scan QR';

  @override
  String get scanTitle => 'QR scanner';

  @override
  String get scanHelp =>
      'Point the camera at an item tag, wristband or receipt.';

  @override
  String get scanManual => 'Or enter an ID or token';

  @override
  String get scanOpen => 'Open';

  @override
  String get scanUnknown => 'Unrecognised QR code';

  @override
  String get scanNoCamera => 'Camera unavailable. Enter the ID or token below.';

  @override
  String get psTitle => 'Found items at centres';

  @override
  String get psIntro =>
      'Browse public descriptions here. To claim an item, visit its centre with your ID. Staff will check the OTP and ask about private identifying details.';

  @override
  String psPersonSafe(String who, String kendra) {
    return '$who · Safe at $kendra';
  }

  @override
  String get psAll => 'All';

  @override
  String get psEmpty => 'No items in this category.';

  @override
  String get psNotSeen => 'Can’t find your item?';

  @override
  String get ptField => 'Report number or mobile number';

  @override
  String get ptHint => 'For example, KP2-L-0001';

  @override
  String get ptSee => 'View';

  @override
  String get ptNone => 'No report found for this number.';

  @override
  String get ptStep1 => 'Report filed';

  @override
  String get ptStep2 => 'Possible match found';

  @override
  String get ptStep3 => 'Handed over';

  @override
  String get ptHasMatch =>
      'A centre has a possible match. Take your ID to the centre named in the SMS.';

  @override
  String get pkTitle => 'Lost and found centres';

  @override
  String get pkIntro =>
      'You can file a report at any centre. In an emergency, call 112.';

  @override
  String get pkCall => 'Call 112';

  @override
  String pkOpen(String id) {
    return '$id · Open 24 hours';
  }

  @override
  String pkCount(int count) {
    return 'People and items at centre: $count';
  }

  @override
  String get pkNote =>
      'Locations are illustrative. The mela administration will publish the official list.';

  @override
  String get languageName => 'English';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get safeStorage => 'Safe';

  @override
  String get smsDemo => 'SMS (demo)';

  @override
  String get smsEmpty => 'No messages sent yet.';

  @override
  String smsMeta(String to, String time) {
    return 'To $to · $time';
  }

  @override
  String smsMatch(String lost, String sub, String kendra) {
    String _temp0 = intl.Intl.selectLogic(sub, {
      'person': 'A person',
      'other': 'An item',
    });
    return 'Kumbh lost and found: $_temp0 matching report $lost is at $kendra. Please bring your ID.';
  }

  @override
  String smsLostSaved(String lost) {
    return 'Kumbh lost and found: Report $lost has been filed. We will send an SMS if we find a likely match.';
  }

  @override
  String smsOtp(String otp) {
    return 'Kumbh lost and found: Your handover OTP is $otp. Share it only with staff at the centre.';
  }

  @override
  String smsHandover(String sub, String found, String kendra, String time) {
    String _temp0 = intl.Intl.selectLogic(sub, {
      'person': 'Your family member has been reunited with you',
      'other': 'Your item has been returned',
    });
    return 'Kumbh lost and found: $_temp0. Receipt $found · $kendra · $time.';
  }

  @override
  String smsBandAlert(String child, String kendra, String token) {
    return 'Kumbh lost and found: Your child $child has been found and is safe at $kendra. Bring your ID and the message containing token $token.';
  }

  @override
  String smsBandSafe(String child, String kendra, String token) {
    return 'Kumbh lost and found: Your child $child is safe at $kendra. Bring your ID and the message containing token $token.';
  }

  @override
  String smsBandIssued(String child, String token) {
    return 'Kumbh lost and found: $child is registered. Wristband token: $token. Keep this message.';
  }
}
