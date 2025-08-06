import 'package:eo_apk_mbk_v2/helpers/constant.dart';
import 'package:eo_apk_mbk_v2/helpers/shared_preferences.dart';
import 'package:eo_apk_mbk_v2/models/models.dart';
import 'package:eo_apk_mbk_v2/screen/screen.dart';
import 'package:eo_apk_mbk_v2/widgets/loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:eo_apk_mbk_v2/src/localization/app_localizations.dart';

class DuplicateCopyParkingScreen extends StatefulWidget {
  const DuplicateCopyParkingScreen({super.key});

  @override
  State<DuplicateCopyParkingScreen> createState() =>
      _DuplicateCopyParkingScreenState();
}

class _DuplicateCopyParkingScreenState
    extends State<DuplicateCopyParkingScreen> {
  bool _isInitialized = false;
  List<UserModel> userModel = [];
  List<OfficerUnitModel> unitModel = [];
  late String handHeldId;
  List<VehicleTypeModel> vehicleTypeModel = [];
  List<VehicleBrandModel> vehicleMakesModel = [];
  List<VehicleModelsModel> vehicleModelsModel = [];
  List<VehicleColorModel> vehicleColorModel = [];
  List<OffenceActModel> offenceActModel = [];
  List<OffenceSectionModel> offenceSectionModel = [];
  List<OffenceAreaModel> offenceAreaModel = [];
  List<OffenceLocationModel> offenceLocationModel = [];
  Map<String, dynamic>? printerMAC;

  @override
  void initState() {
    super.initState();
    _getFromSharedPreference();
  }

  Future<void> _getFromSharedPreference() async {
    final mac = await SharedPreferencesHelper.getPrinterMAC();
    setState(() {
      printerMAC = mac;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final arguments =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (arguments != null) {
        userModel = arguments['userModel'] as List<UserModel>;
        unitModel = arguments['unitModel'] as List<OfficerUnitModel>;
        handHeldId = arguments['handHeldId'] as String;
        vehicleTypeModel =
            arguments['vehicleTypeModel'] as List<VehicleTypeModel>;
        vehicleMakesModel =
            arguments['vehicleMakesModel'] as List<VehicleBrandModel>;
        vehicleModelsModel =
            arguments['vehicleModelsModel'] as List<VehicleModelsModel>;
        vehicleColorModel =
            arguments['vehicleColorModel'] as List<VehicleColorModel>;
        offenceActModel = arguments['offenceActModel'] as List<OffenceActModel>;
        offenceSectionModel =
            arguments['offenceSectionModel'] as List<OffenceSectionModel>;
        offenceAreaModel =
            arguments['offenceAreaModel'] as List<OffenceAreaModel>;
        offenceLocationModel =
            arguments['offenceLocationModel'] as List<OffenceLocationModel>;
      }
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (printerMAC == null) {
      return const LoadingDialog();
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: HeaderLayout(
          hideActionButton: true,
          bottomSize: hasBottomAppBarSize,
          title: AppLocalizations.of(context)!.duplicateCopy,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          showTabBar: true,
          tabItems: [
            Tab(
              text: AppLocalizations.of(context)!.duplicateCopy,
            ),
            Tab(
              text: AppLocalizations.of(context)!.pending,
            ),
          ],
        ),
        body: TabBarView(
          children: [],
        ),
      ),
    );
  }
}
