import 'package:adhan/adhan.dart';

String calculationMethodAr(CalculationMethod m) {
  switch (m) {
    case CalculationMethod.muslim_world_league:
      return 'رابطة العالم الإسلامي';
    case CalculationMethod.egyptian:
      return 'الهيئة المصرية العامة للمساحة';
    case CalculationMethod.karachi:
      return 'جامعة العلوم الإسلامية كراتشي';
    case CalculationMethod.umm_al_qura:
      return 'أم القرى';
    case CalculationMethod.dubai:
      return 'دبي';
    case CalculationMethod.moon_sighting_committee:
      return 'لجنة رؤية الهلال';
    case CalculationMethod.north_america:
      return 'شمال أمريكا (ISNA)';
    case CalculationMethod.kuwait:
      return 'الكويت';
    case CalculationMethod.qatar:
      return 'قطر';
    case CalculationMethod.singapore:
      return 'سنغافورة';
    case CalculationMethod.turkey:
      return 'تركيا (ديانت)';
    case CalculationMethod.tehran:
      return 'طهران';
    case CalculationMethod.other:
      return 'مخصص';
  }
}

List<CalculationMethod> orderedMethods() => const [
      CalculationMethod.umm_al_qura,
      CalculationMethod.egyptian,
      CalculationMethod.muslim_world_league,
      CalculationMethod.karachi,
      CalculationMethod.dubai,
      CalculationMethod.qatar,
      CalculationMethod.kuwait,
      CalculationMethod.singapore,
      CalculationMethod.north_america,
      CalculationMethod.moon_sighting_committee,
      CalculationMethod.turkey,
      CalculationMethod.tehran,
      CalculationMethod.other,
    ];
