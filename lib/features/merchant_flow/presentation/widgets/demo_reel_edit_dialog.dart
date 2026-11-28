import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';

class DemoReelEditValues {
  const DemoReelEditValues({
    required this.title,
    required this.caption,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehicleYear,
    required this.mileage,
    required this.generation,
    required this.price,
  });

  final String title;
  final String caption;
  final String? vehicleBrand;
  final String? vehicleModel;
  final String? vehicleYear;
  final String? mileage;
  final String? generation;
  final String? price;
}

class DemoReelEditDialog extends StatefulWidget {
  const DemoReelEditDialog({
    super.key,
    required this.reel,
    required this.hasVehicleDetails,
  });

  final DemoReel reel;
  final bool hasVehicleDetails;

  @override
  State<DemoReelEditDialog> createState() => _DemoReelEditDialogState();
}

class _DemoReelEditDialogState extends State<DemoReelEditDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _captionController;
  late final TextEditingController _vehicleBrandController;
  late final TextEditingController _vehicleModelController;
  late final TextEditingController _vehicleYearController;
  late final TextEditingController _mileageController;
  late final TextEditingController _generationController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    final reel = widget.reel;
    _titleController = TextEditingController(text: reel.title);
    _captionController = TextEditingController(text: reel.caption);
    _vehicleBrandController = TextEditingController(text: reel.vehicleBrand);
    _vehicleModelController = TextEditingController(text: reel.vehicleModel);
    _vehicleYearController = TextEditingController(text: reel.vehicleYear);
    _mileageController = TextEditingController(text: reel.mileage);
    _generationController = TextEditingController(text: reel.generation);
    _priceController = TextEditingController(text: reel.price);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _captionController.dispose();
    _vehicleBrandController.dispose();
    _vehicleModelController.dispose();
    _vehicleYearController.dispose();
    _mileageController.dispose();
    _generationController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    Key? key,
    bool numeric = false,
  }) => Padding(
    padding: EdgeInsets.only(top: 8.h),
    child: TextField(
      key: key,
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(labelText: label.tr(context)),
    ),
  );

  void _save() {
    Navigator.pop(
      context,
      DemoReelEditValues(
        title: _titleController.text,
        caption: _captionController.text,
        vehicleBrand: widget.hasVehicleDetails
            ? _vehicleBrandController.text
            : null,
        vehicleModel: widget.hasVehicleDetails
            ? _vehicleModelController.text
            : null,
        vehicleYear: widget.hasVehicleDetails
            ? _vehicleYearController.text
            : null,
        mileage: widget.hasVehicleDetails ? _mileageController.text : null,
        generation: widget.hasVehicleDetails
            ? _generationController.text
            : null,
        price: widget.hasVehicleDetails ? _priceController.text : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;
    return AlertDialog(
      backgroundColor: const Color(0xFF14171E),
      title: Text(
        AppStringsCatalog02.editReel.tr(context),
        style: const TextStyle(color: Colors.white),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(_titleController, AppStringsCatalog01.name),
              _field(_captionController, AppStringsCatalog02.description),
              if (widget.hasVehicleDetails) ...[
                SizedBox(height: 10.h),
                _field(
                  _vehicleBrandController,
                  AppStringsCatalog02.brand,
                  key: const ValueKey('edit-reel-vehicle-brand'),
                ),
                _field(
                  _vehicleModelController,
                  AppStringsCatalog02.model,
                  key: const ValueKey('edit-reel-vehicle-model'),
                ),
                _field(
                  _vehicleYearController,
                  AppStringsCatalog02.year,
                  key: const ValueKey('edit-reel-vehicle-year'),
                  numeric: true,
                ),
                _field(
                  _mileageController,
                  AppStringsCatalog02.mileage,
                  key: const ValueKey('edit-reel-mileage'),
                ),
                _field(
                  _generationController,
                  AppStringsCatalog03.selectGeneration,
                  key: const ValueKey('edit-reel-generation'),
                ),
                if (reel.topic == AppStringsCatalog02.usedCars)
                  _field(
                    _priceController,
                    AppStringsCatalog01.price,
                    key: const ValueKey('edit-reel-price'),
                    numeric: true,
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStringsCatalog02.cancel.tr(context)),
        ),
        TextButton(
          onPressed: _save,
          child: Text(AppStringsCatalog05.saveBtnLabel.tr(context)),
        ),
      ],
    );
  }
}
