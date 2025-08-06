import 'package:eo_apk_mbk_v2/models/models.dart';

Future<OffenceDataModel> fetchOffenceAreasList({
  void Function(String, double)? onProgress,
}) async {
  onProgress?.call("Detecting device info...", 0.15);

  onProgress?.call("Registering handheld...", 0.25);

  return OffenceDataModel(
    users: [],
    units: [],
    vehicleMakesModel: [],
    vehicleModelsModel: [],
    vehicleTypeModel: [],
    vehicleColorModel: [],
    offenceActModel: [],
    offenceSectionModel: [],
    offenceAreaModel: [],
    offenceLocationModel: [],
  );
}
