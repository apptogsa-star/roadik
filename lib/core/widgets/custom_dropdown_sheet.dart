import 'package:flutter/material.dart';
import 'custom_dropdown.dart';
import 'custom_dropdown_sheet_state.dart';

class RoadikDropdownSheet<T> extends StatefulWidget {
  final String title;
  final List<RoadikDropdownItem<T>> items;
  final T? selectedValue;
  final bool isSearchable;
  final String? searchHint;
  final double maxHeightRatio;
  final Widget Function(BuildContext, List<RoadikDropdownItem<T>>)?
  contentBuilder;

  const RoadikDropdownSheet({
    super.key,
    required this.title,
    required this.items,
    this.selectedValue,
    required this.isSearchable,
    this.searchHint,
    required this.maxHeightRatio,
    this.contentBuilder,
  });

  @override
  State<RoadikDropdownSheet<T>> createState() => RoadikDropdownSheetState<T>();
}
