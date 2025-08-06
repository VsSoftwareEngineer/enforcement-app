// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:eo_apk_mbk_v2/helpers/shared_preferences.dart';
import 'package:eo_apk_mbk_v2/routes/route_manager.dart';
import 'package:eo_apk_mbk_v2/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'dart:io';

import 'package:eo_apk_mbk_v2/helpers/constant.dart';
import 'package:eo_apk_mbk_v2/helpers/theme.dart';
import 'package:eo_apk_mbk_v2/models/models.dart';
import 'package:eo_apk_mbk_v2/widgets/custom_dialog.dart';
import 'package:eo_apk_mbk_v2/widgets/loading_dialog.dart';
import 'package:eo_apk_mbk_v2/src/localization/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_scale_tap/flutter_scale_tap.dart';

class PendingDuplicateScreen extends StatefulWidget {
  final List<List<Map<String, String?>>> dataSets;
  final List<UserModel> userModel;
  final List<OfficerUnitModel> unitModel;
  final String handHeldId;
  final List<VehicleTypeModel> vehicleTypeModel;
  final List<VehicleBrandModel> vehicleMakesModel;
  final List<VehicleModelsModel> vehicleModelsModel;
  final List<VehicleColorModel> vehicleColorModel;
  final List<OffenceActModel> offenceActModel;
  final List<OffenceSectionModel> offenceSectionModel;
  final List<OffenceAreaModel> offenceAreaModel;
  final List<OffenceLocationModel> offenceLocationModel;
  final bool isLoading;
  final Map<String, dynamic> printerMAC;
  const PendingDuplicateScreen({
    super.key,
    required this.dataSets,
    required this.unitModel,
    required this.userModel,
    required this.handHeldId,
    required this.offenceActModel,
    required this.offenceAreaModel,
    required this.offenceLocationModel,
    required this.offenceSectionModel,
    required this.vehicleColorModel,
    required this.vehicleMakesModel,
    required this.vehicleModelsModel,
    required this.vehicleTypeModel,
    required this.isLoading,
    required this.printerMAC,
  });

  @override
  State<PendingDuplicateScreen> createState() => _PendingDuplicateScreenState();
}

class _PendingDuplicateScreenState extends State<PendingDuplicateScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _uploadCapturedImages({required String noticeNo}) async {
    final paths =
        await SharedPreferencesHelper.getCapturedImagePathsPending(noticeNo);

    final validPaths = paths.where((path) => path.isNotEmpty).toList();

    List<File> compressedImagesForPahangGo = [];

    for (String? path in validPaths) {
      try {
        final file = File(path!);
        if (!await file.exists()) {
          debugPrint('❌ File not found: $path');
          continue;
        }

        final Uint8List? compressedBytes =
            await FlutterImageCompress.compressWithFile(
          file.path,
          quality: 40,
          minWidth: 720,
          minHeight: 720,
        );

        if (compressedBytes == null) {
          debugPrint('❌ Failed to compress image at $path');
          continue;
        }

        final fileName = path.split('/').last;
        final base64String = base64Encode(compressedBytes);

        final compressedSizeMB = compressedBytes.lengthInBytes / 1024 / 1024;
        final base64SizeMB = base64String.length / 1024 / 1024;

        debugPrint(
            '📦 Compressed size for $fileName: ${compressedSizeMB.toStringAsFixed(2)} MB');
        debugPrint(
            '🧬 Base64 size for $fileName: ${base64SizeMB.toStringAsFixed(2)} MB');

        if (compressedSizeMB > 37.5 || base64SizeMB > 50) {
          debugPrint('⚠️ Skipping $fileName — exceeds limits');
          continue;
        }
      } catch (e) {
        debugPrint('❌ Upload failed: $e');
        CustomDialog.show(
          context,
          isDissmissable: false,
          dialogType: DialogType.danger,
          icon: Icons.cloud_off,
          title: "Ralat Internet",
          description: '❌ Upload failed: $e',
          btnOkText: "OK",
          btnOkOnPress: () => Navigator.pop(context),
        );
      }
    }

    // ✅ Upload to PahangGo only if there are valid images
    if (compressedImagesForPahangGo.isNotEmpty) {
      try {} catch (e) {
        debugPrint('❌ PahangGo upload error: $e');
      }
    } else {
      debugPrint('⚠️ No valid images to upload to PahangGo');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: widget.isLoading
          ? const LoadingDialog()
          : Column(
              children: [
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        "${AppLocalizations.of(context)!.pending} ${AppLocalizations.of(context)!.duplicateCopy}",
                        style: textStyleNormal(fontStyle: FontStyle.italic),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                widget.dataSets.isEmpty
                    ? SizedBox.shrink()
                    : Column(
                        children: [
                          spaceVertical(height: 10.0),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: TextField(
                              controller: _searchController,
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                label: Text(
                                    AppLocalizations.of(context)!.searching),
                                prefixIcon: const Icon(Icons.search,
                                    color: accentCanvasColor),
                                hintText:
                                    '${AppLocalizations.of(context)!.enter} ${AppLocalizations.of(context)!.noticeNo}',
                                hintStyle:
                                    const TextStyle(color: Colors.black26),
                                border: OutlineInputBorder(
                                  borderSide: const BorderSide(color: kBlack),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: const BorderSide(color: kBlack),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                spaceVertical(height: 10.0),
                widget.dataSets.isEmpty
                    ? SizedBox.shrink()
                    : Column(
                        children: [
                          spaceVertical(height: 10.0),
                          PrimaryButton(
                            buttonWidth: 0.9,
                            borderRadius: 10.0,
                            color: accentCanvasColor,
                            onPressed: () async {
                              try {
                                final connectivityResult =
                                    await Connectivity().checkConnectivity();
                                final hasInternet = connectivityResult !=
                                    ConnectivityResult.none;

                                if (!hasInternet) {
                                  CustomDialog.show(
                                    context,
                                    dialogType: DialogType.danger,
                                    isDissmissable: false,
                                    icon: Icons.cloud_off,
                                    title: "Tiada Internet",
                                    description:
                                        "Sila sambungkan ke internet untuk meneruskan.",
                                    btnOkText: "OK",
                                    btnOkOnPress: () => Navigator.pop(context),
                                  );
                                  return;
                                }

                                // ✅ Continue your current logic...
                                final noticePending =
                                    await SharedPreferencesHelper
                                        .getAllOfficerCompoundPendingModels();

                                final noticesWithoutImage = noticePending
                                    .where((notice) =>
                                        notice.imageName5?.isEmpty ?? true)
                                    .toList();

                                if (noticesWithoutImage.isNotEmpty) {
                                  final missingNoticeNos = noticesWithoutImage
                                      .map((e) => e.noticeNo)
                                      .join(',\n');

                                  CustomDialog.show(
                                    context,
                                    dialogType: DialogType.danger,
                                    isDissmissable: false,
                                    icon: Icons.error_rounded,
                                    title:
                                        AppLocalizations.of(context)!.warning,
                                    description:
                                        '${AppLocalizations.of(context)!.warningImage1}:\n$missingNoticeNos\n\n${AppLocalizations.of(context)!.warningImage2}',
                                    btnCancelText:
                                        AppLocalizations.of(context)!.cancel,
                                    btnCancelOnPress: () =>
                                        Navigator.pop(context),
                                    btnOkText: AppLocalizations.of(context)!.ok,
                                    btnOkOnPress: () async {
                                      try {
                                        Navigator.pop(context);
                                        LoadingDialog.show(context);

                                        for (var notice in noticePending) {
                                          await _uploadCompound(
                                              notice, context);
                                        }

                                        LoadingDialog.hide(context);

                                        CustomDialog.show(
                                          context,
                                          dialogType: DialogType.info,
                                          icon: Icons.done,
                                          isDissmissable: false,
                                          title: AppLocalizations.of(context)!
                                              .successUploaded,
                                          description:
                                              AppLocalizations.of(context)!
                                                  .successPushServer,
                                          btnOkText:
                                              AppLocalizations.of(context)!.ok,
                                          btnOkOnPress: () =>
                                              Navigator.pushNamedAndRemoveUntil(
                                            context,
                                            RouteManager.homeScreen,
                                            (route) => false,
                                            arguments: {
                                              'userModel': widget.userModel,
                                              'unitModel': widget.unitModel,
                                              'handHeldId': widget.handHeldId,
                                              'vehicleTypeModel':
                                                  widget.vehicleTypeModel,
                                              'vehicleMakesModel':
                                                  widget.vehicleMakesModel,
                                              'vehicleModelsModel':
                                                  widget.vehicleModelsModel,
                                              'vehicleColorModel':
                                                  widget.vehicleColorModel,
                                              'offenceActModel':
                                                  widget.offenceActModel,
                                              'offenceSectionModel':
                                                  widget.offenceSectionModel,
                                              'offenceAreaModel':
                                                  widget.offenceAreaModel,
                                              'offenceLocationModel':
                                                  widget.offenceLocationModel,
                                            },
                                          ),
                                        );
                                      } catch (e) {
                                        CustomDialog.show(
                                          context,
                                          dialogType: DialogType.danger,
                                          isDissmissable: false,
                                          icon: Icons.cloud_off,
                                          title: "Ralat Internet",
                                          description:
                                              'Please check your internet connection.',
                                          btnOkText: "OK",
                                          btnOkOnPress: () =>
                                              Navigator.pop(context),
                                        );
                                      }
                                    },
                                  );
                                } else {
                                  // If all notices have imageName5
                                  LoadingDialog.show(context);

                                  for (var notice in noticePending) {
                                    await _uploadCompound(notice, context);
                                  }

                                  LoadingDialog.hide(context);

                                  CustomDialog.show(
                                    context,
                                    dialogType: DialogType.info,
                                    isDissmissable: false,
                                    icon: Icons.done,
                                    title: AppLocalizations.of(context)!
                                        .successUploaded,
                                    description: AppLocalizations.of(context)!
                                        .successPushServer,
                                    btnOkText: AppLocalizations.of(context)!.ok,
                                    btnOkOnPress: () =>
                                        Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      RouteManager.homeScreen,
                                      (route) => false,
                                      arguments: {
                                        'userModel': widget.userModel,
                                        'unitModel': widget.unitModel,
                                        'handHeldId': widget.handHeldId,
                                        'vehicleTypeModel':
                                            widget.vehicleTypeModel,
                                        'vehicleMakesModel':
                                            widget.vehicleMakesModel,
                                        'vehicleModelsModel':
                                            widget.vehicleModelsModel,
                                        'vehicleColorModel':
                                            widget.vehicleColorModel,
                                        'offenceActModel':
                                            widget.offenceActModel,
                                        'offenceSectionModel':
                                            widget.offenceSectionModel,
                                        'offenceAreaModel':
                                            widget.offenceAreaModel,
                                        'offenceLocationModel':
                                            widget.offenceLocationModel,
                                      },
                                    ),
                                  );
                                }
                              } catch (e) {
                                CustomDialog.show(
                                  context,
                                  dialogType: DialogType.danger,
                                  isDissmissable: false,
                                  icon: Icons.cloud_off,
                                  title: "Ralat Sistem",
                                  description:
                                      'Sila cuba lagi atau hubungi pentadbir.',
                                  btnOkText: "OK",
                                  btnOkOnPress: () => Navigator.pop(context),
                                );
                              }
                            },
                            label: Text(
                              AppLocalizations.of(context)!.resubmit,
                              style:
                                  textStyleNormal(color: kWhite, fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                spaceVertical(height: 10.0),
                Expanded(
                  child: widget.dataSets.isEmpty
                      ? Center(
                          child: Text(
                            AppLocalizations.of(context)!.noNewNotice,
                            style: textStyleNormal(
                              fontSize: 14,
                              color: kGrey,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: widget.dataSets.length,
                          itemBuilder: (context, index) {
                            final compoundEntry = widget.dataSets[index];

                            String getValue(String label) {
                              return compoundEntry.firstWhere(
                                    (e) => e['label'] == label,
                                    orElse: () => {'value': ''},
                                  )['value'] ??
                                  '';
                            }

                            final noticeNo =
                                getValue('Notice No').toLowerCase();
                            if (_searchText.isNotEmpty &&
                                !noticeNo.contains(_searchText)) {
                              return const SizedBox.shrink();
                            }

                            return ScaleTap(
                              onPressed: () {
                                CustomDialog.show(
                                  context,
                                  title: AppLocalizations.of(context)!
                                      .duplicateCopy,
                                  isDissmissable: false,
                                  description: getValue('Notice No'),
                                  center: Column(
                                    children: [
                                      _cardDuplicateCopy(
                                        vehicleNo: getValue('Vehicle No'),
                                        roadTaxNo: getValue('Road Tax No'),
                                        brandModel: getValue('Make/Model'),
                                        bodyType: getValue('Vehicle Type'),
                                        color: getValue('Color'),
                                        dateTime: formatOffenceDate(
                                            getValue('Offence Date')),
                                        sectionCode: getSectionDescription(
                                            getValue('Section Code')),
                                        actDescription:
                                            getActDescriptionFromSection(
                                                getValue('Section Code')),
                                        zone: getValue('Area'),
                                        location: getValue('Location'),
                                        locationDetails: getValue('Details'),
                                        notes: getValue('Notes'),
                                      ),
                                      PrimaryButton(
                                        buttonWidth: 0.9,
                                        borderRadius: 10.0,
                                        color: accentCanvasColor,
                                        label: Text(
                                          AppLocalizations.of(context)!
                                              .captureImageAfterCompound,
                                          style: textStyleNormal(
                                              color: kWhite, fontSize: 10),
                                        ),
                                        onPressed: () async {},
                                      ),
                                      spaceVertical(height: 10.0),
                                    ],
                                  ),
                                  btnOkText:
                                      AppLocalizations.of(context)!.print,
                                  btnOkOnPress: () async {},
                                  btnCancelText:
                                      AppLocalizations.of(context)!.close,
                                  btnCancelOnPress: () {
                                    Navigator.pop(context);
                                  },
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: _sectionBoxDecoration(),
                                child: Column(
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.noticeNo,
                                      style: textStyleNormal(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: accentCanvasColor,
                                      ),
                                    ),
                                    Text(
                                      getValue('Notice No'),
                                      style: textStyleNormal(
                                        fontStyle: FontStyle.italic,
                                        fontSize: 12,
                                        color: kBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Future<void> _uploadCompound(
      OfficerCompoundModel notice, BuildContext context) async {
    try {
      await _uploadCapturedImages(noticeNo: notice.noticeNo!);
    } catch (e) {
      CustomDialog.show(
        context,
        dialogType: DialogType.danger,
        isDissmissable: false,
        icon: Icons.cloud_off,
        title: "Ralat Internet",
        description: 'Error: $e',
        btnOkText: "OK",
        btnOkOnPress: () => Navigator.pop(context),
      );
    }
  }

  BoxDecoration _sectionBoxDecoration() {
    return BoxDecoration(
      color: kWhite,
      border: Border.all(color: accentCanvasColor),
      borderRadius: const BorderRadius.all(Radius.circular(10)),
    );
  }

  String getSectionDescription(String? sectionId) {
    final section = widget.offenceSectionModel.firstWhere(
      (s) => s.id.toString() == sectionId,
      orElse: () => OffenceSectionModel(id: '', description: ''),
    );
    return section.description ?? '';
  }

  String getActDescriptionFromSection(String? sectionId) {
    final section = widget.offenceSectionModel.firstWhere(
      (s) => s.id.toString() == sectionId,
      orElse: () => OffenceSectionModel(id: '', description: '', actId: ''),
    );

    final act = widget.offenceActModel.firstWhere(
      (a) => a.id == section.actId,
      orElse: () => OffenceActModel(id: '', description: ''),
    );

    return act.description ?? '';
  }

  Widget _twoColumnRow(
    String label1,
    String label2,
    String value1,
    String value2,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label1,
                style: textStyleNormal(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: kBlack,
                ),
              ),
            ),
            Expanded(
              child: Text(
                label2,
                style: textStyleNormal(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: kBlack,
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                value1,
                style: textStyleNormal(
                    color: accentCanvasColor, fontStyle: FontStyle.italic),
              ),
            ),
            Expanded(
              child: Text(
                value2,
                style: textStyleNormal(
                    color: accentCanvasColor, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _oneColumn(
    String label1,
    String value1,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label1,
          style: textStyleNormal(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: kBlack,
          ),
        ),
        Text(
          value1,
          style: textStyleNormal(
              color: accentCanvasColor, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Widget _cardDuplicateCopy({
    required String vehicleNo,
    required String roadTaxNo,
    required String brandModel,
    required String bodyType,
    required String color,
    required String dateTime,
    required String sectionCode,
    required String actDescription,
    required String zone,
    required String location,
    required String locationDetails,
    required String notes,
  }) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _twoColumnRow(
            AppLocalizations.of(context)!.vehicleNumber,
            AppLocalizations.of(context)!.taxRoadNumber,
            vehicleNo,
            roadTaxNo,
          ),
          spaceVertical(height: 10.0),
          _oneColumn(
            '${AppLocalizations.of(context)!.brands} / ${AppLocalizations.of(context)!.model}',
            brandModel,
          ),
          spaceVertical(height: 10.0),
          _twoColumnRow(
            AppLocalizations.of(context)!.bodyType,
            AppLocalizations.of(context)!.color,
            bodyType,
            color,
          ),
          spaceVertical(height: 10.0),
          _oneColumn(
            AppLocalizations.of(context)!.dateAndTime,
            dateTime,
          ),
          spaceVertical(height: 10.0),
          Text(
            AppLocalizations.of(context)!.images,
            style: textStyleNormal(
              color: accentCanvasColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Add image preview here if needed
          spaceVertical(height: 10.0),
          _oneColumn(
            AppLocalizations.of(context)!.legalProvisions,
            actDescription,
          ),
          spaceVertical(height: 10.0),
          _oneColumn(
            AppLocalizations.of(context)!.sectionOrOrderOrMethod,
            sectionCode,
          ),
          spaceVertical(height: 10.0),
          _oneColumn(
            AppLocalizations.of(context)!.zone,
            zone,
          ),
          spaceVertical(height: 10.0),
          _oneColumn(
            AppLocalizations.of(context)!.placement,
            location,
          ),
          spaceVertical(height: 10.0),
          _oneColumn(
            AppLocalizations.of(context)!.locationDetail,
            locationDetails,
          ),
          spaceVertical(height: 10.0),
          _oneColumn(
            AppLocalizations.of(context)!.notes,
            notes,
          ),
        ],
      ),
    );
  }
}
