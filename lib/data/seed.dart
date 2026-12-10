import '../app/language.dart';
import '../domain/ids.dart';
import '../domain/models.dart';
import '../domain/phone.dart';

class SeedData {
  const SeedData(this.recs, this.bands);

  final List<Rec> recs;
  final List<Band> bands;
}

/// Sample data from the prototype's `seed()`, also in English. All names and
/// numbers are made up, and times are relative to [now].
SeedData buildSeed(DateTime now, List<int> phoneKey, Language language) {
  String t(String hi, String en) => language == Language.en ? en : hi;
  DateTime ago(double hours) =>
      now.subtract(Duration(minutes: (hours * 60).round()));
  Phone? phone(String n) => n.isEmpty ? null : Phone.parse(n, phoneKey);

  Rec item(
    String id, {
    required ItemCat cat,
    required ItemColor color,
    required String desc,
    required String place,
    required String kendra,
    required double hours,
    String name = '',
    String mobile = '',
    String? secret,
    String? rack,
  }) {
    final found = id.contains('-F-');
    return Rec(
      id: id,
      kind: found ? RecKind.found : RecKind.lost,
      sub: RecSub.item,
      status: found ? RecStatus.stored : RecStatus.open,
      time: ago(hours),
      created: ago(hours),
      place: place,
      kendra: kendra,
      desc: desc,
      secret: secret,
      cat: cat,
      color: color,
      name: name,
      mobile: phone(mobile),
      rack: rack,
    );
  }

  Rec person(
    String id, {
    required int age,
    required Gender gender,
    required String clothes,
    required String desc,
    required String place,
    required String kendra,
    required double hours,
    required String name,
    required String mobile,
    String? pname,
    String? token,
    RecStatus? status,
    String? matchId,
    Handover? hand,
  }) {
    final found = id.contains('-F-');
    return Rec(
      id: id,
      kind: found ? RecKind.found : RecKind.lost,
      sub: RecSub.person,
      status: status ?? (found ? RecStatus.stored : RecStatus.open),
      time: ago(hours),
      created: ago(hours),
      place: place,
      kendra: kendra,
      desc: desc,
      age: age,
      gender: gender,
      clothes: clothes,
      pname: pname,
      token: token,
      name: name,
      mobile: phone(mobile),
      matchId: matchId,
      hand: hand,
    );
  }

  return SeedData(
    [
      item(
        'KP1-F-0001',
        cat: ItemCat.bag,
        color: ItemColor.red,
        desc: t(
          'लाल ट्रॉली अटैची, VIP कंपनी, एक हैंडल टूटा',
          'Red trolley suitcase, VIP brand, one broken handle',
        ),
        secret: t(
          'अंदर साड़ियाँ, पूजा की थाली और एक नीली डायरी',
          'Contains saris, a puja plate and a blue diary',
        ),
        place: 'KP-1',
        kendra: 'KP-1',
        hours: 3,
        name: t('राजेश (प्रसाद की दुकान)', 'Rajesh (prasad shop)'),
        mobile: '9837011212',
        rack: 'R-2',
      ),
      item(
        'KP1-F-0002',
        cat: ItemCat.purse,
        color: ItemColor.black,
        desc: t('काले चमड़े का जेंट्स पर्स', 'Men’s purse in black leather'),
        secret: t(
          '₹2,340 नकद, बस का टिकट, बच्चे की पासपोर्ट फ़ोटो',
          '₹2,340 cash, a bus ticket, a child’s passport photo',
        ),
        place: 'KP-1',
        kendra: 'KP-1',
        hours: 5,
        name: t('होमगार्ड सुरेश', 'Home Guard Suresh'),
        mobile: '9758800431',
        rack: safeRack,
      ),
      item(
        'KP2-F-0001',
        cat: ItemCat.mobile,
        color: ItemColor.blue,
        desc: t(
          'नीले कवर वाला Redmi फ़ोन, स्क्रीन पर दरार',
          'Redmi phone in a blue cover, cracked screen',
        ),
        secret: t(
          'लॉक स्क्रीन पर शिवजी की फ़ोटो, Jio सिम',
          'Lord Shiva on the lock screen, Jio SIM',
        ),
        place: 'KP-2',
        kendra: 'KP-2',
        hours: 2,
        name: t('टिकट काउंटर स्टाफ़', 'Ticket counter staff'),
        mobile: '9927000118',
        rack: safeRack,
      ),
      item(
        'KP4-F-0001',
        cat: ItemCat.docs,
        color: ItemColor.white,
        desc: t('प्लास्टिक फ़ोल्डर में कागज़ात', 'Papers in a plastic folder'),
        secret: t(
          'राशन कार्ड और दिल्ली–हरिद्वार ट्रेन टिकट',
          'Ration card and a Delhi–Haridwar train ticket',
        ),
        place: 'KP-4',
        kendra: 'KP-4',
        hours: 26,
        rack: 'R-3',
      ),
      item(
        'KP3-F-0001',
        cat: ItemCat.bag,
        color: ItemColor.green,
        desc: t('हरा पिट्ठू बैग (बैकपैक)', 'Green backpack'),
        secret: t(
          'पानी की बोतल, दवाइयाँ, फ़ोन चार्जर',
          'Water bottle, medicines, phone charger',
        ),
        place: 'KP-3',
        kendra: 'KP-3',
        hours: 9 * 24,
        name: t('बस कंडक्टर', 'Bus conductor'),
        mobile: '9690011223',
        rack: 'R-6',
      ),
      item(
        'KP7-F-0001',
        cat: ItemCat.keys,
        color: ItemColor.grey,
        desc: t(
          'चाबी का गुच्छा, 3 चाबियाँ, Hero बाइक की चाबी',
          'Bunch of 3 keys, one for a Hero motorbike',
        ),
        secret: t(
          'छल्ले में गणेश जी का लॉकेट',
          'Lord Ganesha locket on the ring',
        ),
        place: 'KP-7',
        kendra: 'KP-7',
        hours: 6,
        name: t('पार्किंग अटेंडेंट', 'Parking attendant'),
        mobile: '9568800990',
        rack: 'R-1',
      ),
      item(
        'KP9-F-0001',
        cat: ItemCat.jewel,
        color: ItemColor.yellow,
        desc: t('एक सुनहरी बाली (कान की)', 'One golden earring'),
        secret: t('बाली में लाल नग, पेंच वाली', 'Red stone, screw back'),
        place: 'KP-9',
        kendra: 'KP-9',
        hours: 4,
        name: t('घाट सफ़ाई कर्मी', 'Ghat cleaning staff'),
        mobile: '9411100223',
        rack: safeRack,
      ),
      person(
        'KP1-F-0003',
        age: 6,
        gender: Gender.m,
        pname: t('छोटू (बच्चा यही बता रहा है)', 'Chhotu (as the child says)'),
        clothes: t('लाल स्वेटर, नीली पैंट', 'red sweater, blue trousers'),
        desc: t(
          'गाँव बिजनौर बता रहा है, रो रहा था',
          'Says his village is Bijnor, was crying',
        ),
        place: 'KP-1',
        kendra: 'KP-1',
        hours: 0.7,
        name: t('वॉलंटियर रमेश', 'Volunteer Ramesh'),
        mobile: '9897012345',
      ),
      person(
        'KP4-F-0002',
        age: 72,
        gender: Gender.f,
        clothes: t('हरी साड़ी, सफ़ेद शॉल', 'green sari, white shawl'),
        desc: t(
          'केवल भोजपुरी बोलती हैं, सीढ़ियों पर बैठी थीं',
          'Speaks only Bhojpuri, was sitting on the steps',
        ),
        place: 'KP-4',
        kendra: 'KP-4',
        hours: 0.4,
        name: t('पुलिस बीट 4', 'Police Beat 4'),
        mobile: '9411000412',
      ),
      person(
        'KP2-F-0002',
        age: 8,
        gender: Gender.f,
        pname: t('प्रिया', 'Priya'),
        clothes: t('पीली फ़्रॉक', 'yellow frock'),
        desc: t('हाथ पर QR बैंड था', 'Was wearing a QR wristband'),
        place: 'KP-2',
        kendra: 'KP-2',
        hours: 5,
        name: t('RPF सिपाही', 'RPF constable'),
        mobile: '9412000999',
        token: 'M3T-8RQ',
        status: RecStatus.returned,
        matchId: 'KP2-L-0002',
        hand: Handover(
          to: t('कमला देवी', 'Kamla Devi'),
          mobile: phone('9412200457'),
          idType: IdType.aadhaar,
          idLast4: '4417',
          officer: t('SI नेगी, बैज 2231', 'SI Negi, badge 2231'),
          at: ago(4.5),
        ),
      ),
      item(
        'KP2-L-0001',
        cat: ItemCat.bag,
        color: ItemColor.red,
        desc: t(
          'लाल अटैची VIP की, हैंडल टूटा हुआ है',
          'Red VIP suitcase, the handle is broken',
        ),
        place: 'KP-1',
        kendra: 'KP-2',
        hours: 4,
        name: t('सुनीता देवी', 'Sunita Devi'),
        mobile: '9876500021',
      ),
      item(
        'KP1-L-0001',
        cat: ItemCat.mobile,
        color: ItemColor.blue,
        desc: t('Redmi फ़ोन, नीला कवर', 'Redmi phone, blue cover'),
        place: 'KP-2',
        kendra: 'KP-1',
        hours: 3,
        name: t('रमेश कुमार', 'Ramesh Kumar'),
        mobile: '9548812345',
      ),
      person(
        'KP6-L-0001',
        age: 6,
        gender: Gender.m,
        pname: t('अंकित (घर में छोटू)', 'Ankit (Chhotu at home)'),
        clothes: t('लाल स्वेटर, नीली पैंट', 'red sweater, blue trousers'),
        desc: t('बेटा, बिजनौर से आए हैं', 'Our son, we came from Bijnor'),
        place: 'KP-1',
        kendra: 'KP-6',
        hours: 1,
        name: t('महेंद्र सिंह', 'Mahendra Singh'),
        mobile: '9719900456',
      ),
      // The prototype has 2 hours here. That puts the black purse exactly 3 h
      // before the loss, one step inside the time rule, and the pair shows up
      // at 58 although it is meant to be the "no match" example.
      item(
        'KP8-L-0001',
        cat: ItemCat.purse,
        color: ItemColor.brown,
        desc: t('भूरा लेडीज़ पर्स', 'Brown ladies’ purse'),
        place: 'KP-8',
        kendra: 'KP-8',
        hours: 1.5,
        name: t('गीता शर्मा', 'Geeta Sharma'),
        mobile: '9634400782',
      ),
      item(
        'KP9-L-0001',
        cat: ItemCat.jewel,
        color: ItemColor.yellow,
        desc: t('सोने की बाली, लाल नग वाली', 'Gold earring with a red stone'),
        place: 'KP-9',
        kendra: 'KP-9',
        hours: 5,
        name: t('अनीता रावत', 'Anita Rawat'),
        mobile: '9897766554',
      ),
      person(
        'KP2-L-0002',
        age: 8,
        gender: Gender.f,
        pname: t('प्रिया', 'Priya'),
        clothes: t('पीली फ़्रॉक', 'yellow frock'),
        desc: t('स्टेशन पर बिछड़ गई', 'Got separated at the station'),
        place: 'KP-2',
        kendra: 'KP-2',
        hours: 5.3,
        name: t('कमला देवी', 'Kamla Devi'),
        mobile: '9412200457',
        token: 'M3T-8RQ',
        status: RecStatus.closed,
        matchId: 'KP2-F-0002',
      ),
    ],
    [
      Band(
        token: '7Q4-XK9',
        child: t('आरव', 'Aarav'),
        age: 6,
        gender: Gender.m,
        parent: t('सुनीता देवी', 'Sunita Devi'),
        mobile: phone('9876500021')!,
        gate: t('एंट्री गेट 3', 'Entry Gate 3'),
        at: ago(6),
      ),
      Band(
        token: 'M3T-8RQ',
        child: t('प्रिया', 'Priya'),
        age: 8,
        gender: Gender.f,
        parent: t('कमला देवी', 'Kamla Devi'),
        mobile: phone('9412200457')!,
        gate: t('हरिद्वार जंक्शन', 'Haridwar Junction'),
        at: ago(9),
      ),
    ],
  );
}
