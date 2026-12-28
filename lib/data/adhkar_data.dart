import '../models/dhikr.dart';

const List<DhikrItem> adhkarCollection = [
  // أذكار الصباح
  DhikrItem(
    id: 'm1',
    category: DhikrCategory.morning,
    text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَـهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ.',
    targetCount: 1,
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'm2',
    category: DhikrCategory.morning,
    text: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ.',
    targetCount: 1,
    reference: 'سنن الترمذي',
  ),
  DhikrItem(
    id: 'm3',
    category: DhikrCategory.morning,
    text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    targetCount: 1,
    virtue: 'سيد الاستغفار: من قالها موقناً بها حين يصبح فمات من يومه دخل الجنة.',
    reference: 'صحيح البخاري',
  ),
  DhikrItem(
    id: 'm4',
    category: DhikrCategory.morning,
    text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
    targetCount: 3,
    virtue: 'لم يضره شيء.',
    reference: 'سنن أبي داود والترمذي',
  ),
  DhikrItem(
    id: 'm5',
    category: DhikrCategory.morning,
    text: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
    targetCount: 3,
    virtue: 'كان حقاً على الله أن يرضيه يوم القيامة.',
    reference: 'سنن أبي داود',
  ),
  DhikrItem(
    id: 'm6',
    category: DhikrCategory.morning,
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
    targetCount: 100,
    virtue: 'حُطّت خطاياه وإن كانت مثل زبد البحر.',
    reference: 'متفق عليه',
  ),
  DhikrItem(
    id: 'm7',
    category: DhikrCategory.morning,
    text: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
    targetCount: 1,
    reference: 'السنن الكبرى للنسائي',
  ),

  // أذكار المساء
  DhikrItem(
    id: 'e1',
    category: DhikrCategory.evening,
    text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَـهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا.',
    targetCount: 1,
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'e2',
    category: DhikrCategory.evening,
    text: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ.',
    targetCount: 1,
    reference: 'سنن الترمذي',
  ),
  DhikrItem(
    id: 'e3',
    category: DhikrCategory.evening,
    text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
    targetCount: 3,
    virtue: 'لم تضره حُمة تلك الليلة.',
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'e4',
    category: DhikrCategory.evening,
    text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
    targetCount: 3,
    reference: 'سنن أبي داود والترمذي',
  ),
  DhikrItem(
    id: 'e5',
    category: DhikrCategory.evening,
    text: 'حَسْبِيَ اللَّهُ لَا إِلَـهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
    targetCount: 7,
    virtue: 'كفاه الله ما أهمه.',
    reference: 'سنن أبي داود',
  ),
  DhikrItem(
    id: 'e6',
    category: DhikrCategory.evening,
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي.',
    targetCount: 1,
    reference: 'سنن أبي داود وابن ماجه',
  ),

  // بعد الصلاة
  DhikrItem(
    id: 'p1',
    category: DhikrCategory.afterPrayer,
    text: 'أَسْتَغْفِرُ اللَّهَ.',
    targetCount: 3,
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'p2',
    category: DhikrCategory.afterPrayer,
    text: 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
    targetCount: 1,
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'p3',
    category: DhikrCategory.afterPrayer,
    text: 'سُبْحَانَ اللَّهِ.',
    targetCount: 33,
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'p4',
    category: DhikrCategory.afterPrayer,
    text: 'الْحَمْدُ لِلَّهِ.',
    targetCount: 33,
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'p5',
    category: DhikrCategory.afterPrayer,
    text: 'اللَّهُ أَكْبَرُ.',
    targetCount: 33,
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'p6',
    category: DhikrCategory.afterPrayer,
    text: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    targetCount: 1,
    virtue: 'تمام المائة: غفرت خطاياه وإن كانت مثل زبد البحر.',
    reference: 'صحيح مسلم',
  ),

  // أذكار النوم
  DhikrItem(
    id: 's1',
    category: DhikrCategory.sleep,
    text: 'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.',
    targetCount: 1,
    reference: 'متفق عليه',
  ),
  DhikrItem(
    id: 's2',
    category: DhikrCategory.sleep,
    text: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
    targetCount: 3,
    reference: 'سنن أبي داود',
  ),
  DhikrItem(
    id: 's3',
    category: DhikrCategory.sleep,
    text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
    targetCount: 1,
    reference: 'صحيح البخاري',
  ),
  DhikrItem(
    id: 's4',
    category: DhikrCategory.sleep,
    text: 'سُبْحَانَ اللَّهِ (33)، الْحَمْدُ لِلَّهِ (33)، اللَّهُ أَكْبَرُ (34).',
    targetCount: 1,
    reference: 'متفق عليه',
  ),

  // أذكار متنوعة
  DhikrItem(
    id: 'g1',
    category: DhikrCategory.general,
    text: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.',
    targetCount: 10,
    virtue: 'كنز من كنوز الجنة.',
    reference: 'متفق عليه',
  ),
  DhikrItem(
    id: 'g2',
    category: DhikrCategory.general,
    text: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.',
    targetCount: 10,
    virtue: 'من صلى عليّ صلاة صلى الله عليه بها عشراً.',
    reference: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'g3',
    category: DhikrCategory.general,
    text: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ.',
    targetCount: 100,
    reference: 'صحيح البخاري',
  ),
];

const List<TasbihPreset> tasbihPresets = [
  TasbihPreset(id: 'subhan', phrase: 'سبحان الله', target: 33),
  TasbihPreset(id: 'hamd', phrase: 'الحمد لله', target: 33),
  TasbihPreset(id: 'akbar', phrase: 'الله أكبر', target: 34),
  TasbihPreset(id: 'istighfar', phrase: 'أستغفر الله العظيم', target: 100),
  TasbihPreset(id: 'salawat', phrase: 'اللهم صلِّ وسلم على نبينا محمد', target: 100),
  TasbihPreset(id: 'hawqala', phrase: 'لا حول ولا قوة إلا بالله', target: 33),
  TasbihPreset(id: 'tahlil', phrase: 'لا إله إلا الله وحده لا شريك له', target: 100),
];
