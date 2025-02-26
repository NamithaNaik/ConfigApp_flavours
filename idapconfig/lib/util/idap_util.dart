import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'package:yaml/yaml.dart';
import 'package:path/path.dart' as path;

class IdapUtil {
  static List<Plant> getPlantsForUser(User user) {
    return user.scopeSelector.subOrganizations
        .expand((subOrg) => subOrg.plants)
        .where((plant) =>
            plant.permissions != null && plant.permissions!.isNotEmpty)
        .toList();
  }

  static List<Plant> getPlantsForConfiguration(User user) {

   // return []; //to test summary dashboard

    return user.scopeSelector.subOrganizations
        .expand((subOrg) => subOrg.plants)
        .where((plant) =>
            plant.permissions != null && plant.permissions!.isNotEmpty &&  plant.permissions! == "configuration")
        .toList();
  }

  static String yamlToJson(String yamlString) {
    var yamlMap = loadYaml(yamlString);
    var jsonMap = json.decode(json.encode(yamlMap));
    return json.encode(jsonMap);
  }


  static String formatMonitoringLocationLabel(String monitoringLocationLabel, int currentCount, int maxLength) {
    String label = monitoringLocationLabel;
    int maxLabelLength = maxLength - (currentCount + 1).toString().length - 3; // 3 accounts for " - "
    if (label.length > maxLabelLength) {
      label = label.substring(0, maxLabelLength); // Truncate label to fit within dynamic length
    }
    label = "$label - ${currentCount + 1}";

    return label;
  }

  static Future<File?> compressFile(File file, int maxBytes) async{
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(tempDir.path, "compressed_${path.basename(file.path)}");
      int quality = 90;
      int step = 1;

      File? compressedFile = file;

      while (compressedFile != null && await compressedFile.length() > maxBytes) {
        final XFile? compressedXFile = await FlutterImageCompress.compressAndGetFile(
          file.absolute.path,
          targetPath,
          quality: quality,
          minWidth: 800,
          minHeight: 800,
        );

        compressedFile = compressedXFile != null ? File(compressedXFile.path) : null;

        quality -= step;
        if (quality <= 10) {
          break;
        }
      }

      return compressedFile;
  }

}
