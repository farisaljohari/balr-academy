import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/countries.dart';
import 'package:balr_mobile_app/core/widgets/country_picker_sheet.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/signup_widgets.dart';
import 'package:flutter/material.dart';

class PersonalInfoStep extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController dobController;
  final FocusNode nameFocus;
  final FocusNode dobFocus;
  final Function(TextEditingController) onDatePickerPressed;
  final String? selectedGender;
  final ValueChanged<String> onGenderChanged;
  final String? selectedCountry;
  final ValueChanged<String> onCountryChanged;

  const PersonalInfoStep({
    super.key,
    required this.nameController,
    required this.dobController,
    required this.nameFocus,
    required this.dobFocus,
    required this.onDatePickerPressed,
    required this.selectedGender,
    required this.onGenderChanged,
    required this.selectedCountry,
    required this.onCountryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width - 48,
          ),
          child: buildModernInputField(
            context: context,
            label: "Full Name",
            hintText: "Enter your full name",
            focusNode: nameFocus,
            controller: nameController,
            keyboardType: TextInputType.name,
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width - 48,
          ),
          child: GestureDetector(
            onTap: () => onDatePickerPressed(dobController),
            child: buildModernInputField(
              context: context,
              label: "Date of Birth",
              hintText: "Select your birth date",
              focusNode: dobFocus,
              controller: dobController,
              readOnly: true,
              keyboardType: TextInputType.none,
              onTap: () => onDatePickerPressed(dobController),
            ),
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width - 48,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Gender",
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _GenderOption(
                      label: "Male",
                      icon: Icons.male,
                      isSelected: selectedGender == 'MALE',
                      onTap: () => onGenderChanged('MALE'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _GenderOption(
                      label: "Female",
                      icon: Icons.female,
                      isSelected: selectedGender == 'FEMALE',
                      onTap: () => onGenderChanged('FEMALE'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width - 48,
          ),
          child: _CountrySelector(
            selectedCode: selectedCountry,
            onTap: () async {
              final picked = await showCountryPicker(
                context,
                selectedCode: selectedCountry,
              );
              if (picked != null) {
                onCountryChanged(picked.code);
              }
            },
          ),
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.goldGradientVertical : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.goldMiddle
                : Colors.white.withValues(alpha: 0.1),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.textColor : Colors.white54,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.textColor : Colors.white70,
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountrySelector extends StatelessWidget {
  final String? selectedCode;
  final VoidCallback onTap;

  const _CountrySelector({
    required this.selectedCode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final flag = countryFlagFromCode(selectedCode);
    final name = countryNameFromCode(selectedCode);
    final hasSelection = selectedCode != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Country",
          style: TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: hasSelection
                  ? AppColors.goldMiddle.withValues(alpha: 0.06)
                  : Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasSelection
                    ? AppColors.goldMiddle.withValues(alpha: 0.4)
                    : Colors.white.withValues(alpha: 0.1),
                width: hasSelection ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                if (hasSelection) ...[
                  Text(
                    flag ?? '',
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name ?? '',
                      style: const TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ] else ...[
                  Icon(
                    Icons.public,
                    color: Colors.white.withValues(alpha: 0.38),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Select your country',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.38),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
                Icon(
                  Icons.keyboard_arrow_down,
                  color: hasSelection
                      ? AppColors.goldMiddle
                      : Colors.white.withValues(alpha: 0.3),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
