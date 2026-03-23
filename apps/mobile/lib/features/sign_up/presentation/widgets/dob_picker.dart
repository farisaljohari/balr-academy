// lib/app/features/sign_up/presentation/widgets/dob_picker.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';

/// Shows a DOB picker bottom sheet and returns the picked date.
/// Returns `null` if the sheet was dismissed.
Future<DateTime?> showDobPicker(
  BuildContext context, {
  DateTime? initialDate,
}) async {
  DateTime selected = initialDate ?? DateTime.now();

  return showModalBottomSheet<DateTime?>(
    context: context,
    backgroundColor: Colors.black,
    isDismissible: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),

    builder: (_) {
      return SizedBox(
        height: 300,
        child: StatefulBuilder(
          builder:
              (context, setState) => Column(
                children: [
                  // header row
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.whiteColor,
                          ),
                          onPressed: () => Navigator.pop(context, null),
                        ),
                        SizedBox(
                          width: 120,
                          height: 40,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context, selected),
                            child: const Text(
                              "Select",
                              style: TextStyle(
                                color: AppColors.whiteColor,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // pickers
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: CupertinoPicker(
                            scrollController: FixedExtentScrollController(
                              initialItem: (DateTime.now().year - selected.year)
                                  .clamp(0, 99),
                            ),
                            backgroundColor: Colors.black,
                            itemExtent: 40,
                            onSelectedItemChanged: (i) {
                              final y = DateTime.now().year - i;
                              setState(
                                () =>
                                    selected = DateTime(
                                      y,
                                      selected.month,
                                      selected.day,
                                    ),
                              );
                            },
                            children: List.generate(100, (i) {
                              final year = DateTime.now().year - i;
                              return Center(
                                child: Text(
                                  "$year",
                                  style: const TextStyle(
                                    color: AppColors.whiteColor,
                                    fontSize: 20,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        Expanded(
                          child: CupertinoPicker(
                            backgroundColor: Colors.black,
                            itemExtent: 40,
                            scrollController: FixedExtentScrollController(
                              initialItem: (selected.month - 1).clamp(0, 11),
                            ),
                            onSelectedItemChanged: (i) {
                              setState(
                                () =>
                                    selected = DateTime(
                                      selected.year,
                                      i + 1,
                                      selected.day,
                                    ),
                              );
                            },
                            children: List.generate(
                              12,
                              (i) => Center(
                                child: Text(
                                  "${i + 1}".padLeft(2, '0'),
                                  style: const TextStyle(
                                    color: AppColors.whiteColor,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: CupertinoPicker(
                            backgroundColor: Colors.black,
                            itemExtent: 40,
                            scrollController: FixedExtentScrollController(
                              initialItem: (selected.day - 1).clamp(0, 30),
                            ),
                            onSelectedItemChanged: (i) {
                              setState(
                                () =>
                                    selected = DateTime(
                                      selected.year,
                                      selected.month,
                                      i + 1,
                                    ),
                              );
                            },
                            children: List.generate(
                              31,
                              (i) => Center(
                                child: Text(
                                  "${i + 1}".padLeft(2, '0'),
                                  style: const TextStyle(
                                    color: AppColors.whiteColor,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        ),
      );
    },
  );
}
