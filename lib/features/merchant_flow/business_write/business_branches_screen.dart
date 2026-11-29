import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'business_write_api.dart';
import '../presentation/widgets/business_branch_overview_card.dart';
import '../presentation/widgets/business_branch_card.dart';
import 'business_write_common_widgets.dart';
import 'business_write_error_widgets.dart';


class BusinessBranchesScreen extends StatefulWidget {
  const BusinessBranchesScreen({super.key, required this.api});
  final BusinessWriteApi api;
  @override
  State<BusinessBranchesScreen> createState() => _BusinessBranchesScreenState();
}

class _BusinessBranchesScreenState extends State<BusinessBranchesScreen> {
  BusinessBranchList? _list;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.api.getBranches();
      if (mounted) setState(() => _list = list);
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit(BusinessBranch? branch) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BranchFormScreen(
          api: widget.api,
          branch: branch,
          cities: _list!.cities,
        ),
      ),
    );
    if (changed == true && mounted) await _load();
  }

  Future<void> _delete(BusinessBranch branch) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStringsCatalog08.deleteBranchConfirm.tr(dialog)),
        content: Text(branch.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStringsCatalog08.cancelAction.tr(dialog)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStringsCatalog08.deleteAction.tr(dialog)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.api.deleteBranch(branch.id);
      if (mounted) await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    }
  }

  @override
  Widget build(BuildContext context) => _buildBranchesScreen(context);
}


extension _BusinessBranchesScreenUi on _BusinessBranchesScreenState {
  Widget _buildBranchesScreen(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.of(context).surface,
      appBar: MainAppbar(
        title: AppStringsCatalog06.businessBranches.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      floatingActionButton: _list == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              onPressed: () => _edit(null),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                AppStringsCatalog08.addBranch.tr(context),
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            ),
      body: _loading && _list == null
          ? _buildBranchesShimmer(isDark)
          : _error != null && _list == null
          ? BusinessError(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                children: [
                  if (_error != null)
                    BusinessError(message: _error!, onRetry: _load),

                  // Header Overview Card
                  BusinessBranchOverviewCard(
                    branchCount: _list?.branches.length ?? 0,
                    isDark: isDark,
                  ),

                  if (_list != null && _list!.branches.isEmpty)
                    Container(
                      padding: EdgeInsets.all(28.r),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141720) : Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF262C3A)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            size: 48.sp,
                            color: isDark ? Colors.white24 : Colors.black26,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            AppStringsCatalog08.noBranches.tr(context),
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Branch Cards
                  if (_list != null)
                    for (final branch in _list!.branches) ...[
                      BusinessBranchCard(
                        branch: branch,
                        isDark: isDark,
                        showDelete: _list!.branches.length > 1,
                        onEdit: () => _edit(branch),
                        onDelete: () => _delete(branch),
                      ),
                    ],
                  SizedBox(height: 60.h),
                ],
              ),
            ),
    );
  }

  Widget _buildBranchesShimmer(bool isDark) {
    final baseColor = isDark
        ? const Color(0xFF141720)
        : const Color(0xFFE4E7EC);
    final highlightColor = isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Container(
            height: 70.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 14.h),
          for (int i = 0; i < 3; i++) ...[
            Container(
              height: 90.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class BranchFormScreen extends StatefulWidget {
  const BranchFormScreen({super.key, 
    required this.api,
    required this.branch,
    required this.cities,
  });
  final BusinessWriteApi api;
  final BusinessBranch? branch;
  final List<BusinessOption> cities;
  @override
  State<BranchFormScreen> createState() => BranchFormScreenState();
}

class BranchFormScreenState extends State<BranchFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _whatsapp;
  late final TextEditingController _country;
  late final TextEditingController _address;
  String? _cityId;
  double? _latitude;
  double? _longitude;
  bool _primary = false;
  bool _working = false;

  void _updateBranchFormState(VoidCallback update) => setState(update);
  String? _error;

  @override
  void initState() {
    super.initState();
    final data = widget.branch?.fields ?? const <String, dynamic>{};
    _name = TextEditingController(text: data['name']?.toString() ?? '');
    _phone = TextEditingController(text: data['phone']?.toString() ?? '');
    _whatsapp = TextEditingController(text: data['whatsapp']?.toString() ?? '');
    _country = TextEditingController(
      text: data['country_iso2']?.toString() ?? 'EG',
    );
    _address = TextEditingController(text: data['address']?.toString() ?? '');
    _cityId = widget.branch?.cityId;
    _primary = widget.branch?.isPrimary ?? false;
    _latitude = double.tryParse(data['latitude']?.toString() ?? '');
    _longitude = double.tryParse(data['longitude']?.toString() ?? '');
  }

  @override
  void dispose() {
    for (final controller in [_name, _phone, _whatsapp, _country, _address]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _geocode() async {
    if (_address.text.trim().isEmpty) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final result = await widget.api.geocode(_address.text, cityId: _cityId);
      if (!mounted) return;
      if (result.latitude == null || result.longitude == null) {
        setState(() => _error = 'No coordinates found for this address.');
      } else {
        setState(() {
          _latitude = result.latitude;
          _longitude = result.longitude;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _save() async {
    if (_working || !_form.currentState!.validate()) return;
    if (_cityId == null) {
      setState(() => _error = 'Choose a city.');
      return;
    }
    setState(() {
      _working = true;
      _error = null;
    });
    final fields = <String, dynamic>{
      'name': _name.text.trim(),
      'city_id': _cityId,
      'phone': _phone.text.trim(),
      'whatsapp': _whatsapp.text.trim(),
      'country_iso2': _country.text.trim().toUpperCase(),
      'address': _address.text.trim(),
      'is_primary': _primary,
      if (_latitude != null) 'latitude': _latitude,
      if (_longitude != null) 'longitude': _longitude,
    };
    try {
      if (widget.branch == null) {
        await widget.api.createBranch(fields);
      } else {
        await widget.api.updateBranch(widget.branch!.id, fields);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) => _buildBranchFormScreen(context);
}


extension _BusinessBranchFormUi on BranchFormScreenState {
  Widget _buildBranchFormScreen(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.of(context).surface,
      appBar: MainAppbar(
        title:
            (widget.branch == null
                    ? AppStringsCatalog08.addBranch
                    : AppStringsCatalog08.editBranch)
                .tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          children: [
            if (_error != null) InlineError(_error!),

            TextFormField(
              controller: _name,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog08.branchName.tr(context),
                icon: Icons.storefront_outlined,
                isDark: isDark,
              ),
              validator: (value) => value?.trim().isEmpty == true
                  ? AppStringsCatalog01.requiredField.tr(context)
                  : null,
            ),
            SizedBox(height: 12.h),

            DropdownButtonFormField<String>(
              initialValue: widget.cities.any((city) => city.id == _cityId)
                  ? _cityId
                  : null,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog01.city.tr(context),
                icon: Icons.location_city_outlined,
                isDark: isDark,
              ),
              items: [
                for (final city in widget.cities)
                  DropdownMenuItem(value: city.id, child: Text(city.name)),
              ],
              onChanged: (value) =>
                  _updateBranchFormState(() => _cityId = value),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog08.phoneLabel.tr(context),
                icon: Icons.phone_outlined,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _whatsapp,
              keyboardType: TextInputType.phone,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog08.whatsappLabel.tr(context),
                icon: Icons.chat_bubble_outline_rounded,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _country,
              textCapitalization: TextCapitalization.characters,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog08.countryIso2.tr(context),
                icon: Icons.flag_outlined,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 12.h),

            TextFormField(
              controller: _address,
              decoration: buildFieldDeco(
                context: context,
                label: AppStringsCatalog08.address.tr(context),
                icon: Icons.pin_drop_outlined,
                isDark: isDark,
              ),
            ),
            SizedBox(height: 8.h),

            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _working ? null : _geocode,
                icon: const Icon(Icons.location_searching),
                label: Text(AppStringsCatalog08.findCoordinates.tr(context)),
              ),
            ),
            if (_latitude != null && _longitude != null)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Text(
                  '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                  style: TextStyle(
                    color: AppColors.roadikYellow,
                    fontSize: 11.5.sp,
                  ),
                ),
              ),

            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141720) : Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF262C3A)
                      : Colors.grey.shade300,
                ),
              ),
              child: SwitchListTile(
                title: Text(
                  AppStringsCatalog08.primaryBranch.tr(context),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'تعيين هذا الموقع كالفرع الرئيسي للنشاط التجاري',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontSize: 11.sp,
                  ),
                ),
                activeTrackColor: AppColors.roadikYellow,
                value: _primary,
                onChanged: (value) =>
                    _updateBranchFormState(() => _primary = value),
              ),
            ),
            SizedBox(height: 20.h),

            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                onPressed: _working ? null : _save,
                child: _working
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.black,
                        ),
                      )
                    : Text(
                        _working
                            ? AppStringsCatalog08.saving.tr(context)
                            : AppStringsCatalog02.saveChanges.tr(context),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
