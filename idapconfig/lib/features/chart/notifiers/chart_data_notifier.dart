import 'package:flutter/foundation.dart';
import 'package:idap_configuration_app/model/ide_feature.dart';

class ChartDataNotifier extends ChangeNotifier {
  Map<String, List<IdeFeature>> _featureMap  = {};

  Map<String, List<IdeFeature>> get data => _featureMap;

  void updateData(Map<String, List<IdeFeature>> newData) {
    _featureMap = newData;
    notifyListeners(); // Notify listeners of the change
  }
}