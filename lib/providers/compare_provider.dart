import 'package:flutter/foundation.dart';

import '../models/country.dart';

/// Personal twist: the two countries being compared.
class CompareProvider extends ChangeNotifier {
  Country? first;
  Country? second;

  void setFirst(Country country) {
    first = country;
    notifyListeners();
  }

  void setSecond(Country country) {
    second = country;
    notifyListeners();
  }

  void swap() {
    final temp = first;
    first = second;
    second = temp;
    notifyListeners();
  }
}
