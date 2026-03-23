import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/countries.dart';
import 'package:balr_mobile_app/core/widgets/country_picker_sheet.dart';
import 'package:balr_mobile_app/features/profile/data/models/profile_model.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/dob_picker.dart';
import 'package:flutter/material.dart';

class ProfileInfoSectionWidget extends StatefulWidget {
  final ProfileModel profile;
  final bool isEditMode;
  final bool isSaving;
  final VoidCallback onToggleEdit;
  final Function(Map<String, dynamic>) onSave;

  const ProfileInfoSectionWidget({
    super.key,
    required this.profile,
    required this.isEditMode,
    required this.isSaving,
    required this.onToggleEdit,
    required this.onSave,
  });

  @override
  State<ProfileInfoSectionWidget> createState() =>
      _ProfileInfoSectionWidgetState();
}

class _ProfileInfoSectionWidgetState extends State<ProfileInfoSectionWidget>
    with SingleTickerProviderStateMixin {
  late TextEditingController _nameController;
  late TextEditingController _dobController;
  String? _selectedPosition;
  String? _selectedGender;
  String? _selectedCountry;
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _dobFocus = FocusNode();

  static const List<String> positions = [
    'ST', 'LW', 'CAM', 'RW', 'CM', 'DM', 'LB', 'CB1', 'CB2', 'RB', 'GK',
  ];

  static const Map<String, String> positionNames = {
    'ST': 'Striker',
    'LW': 'Left Wing',
    'CAM': 'Attacking Mid',
    'RW': 'Right Wing',
    'CM': 'Central Mid',
    'DM': 'Defensive Mid',
    'LB': 'Left Back',
    'CB1': 'Center Back',
    'CB2': 'Center Back',
    'RB': 'Right Back',
    'GK': 'Goalkeeper',
  };

  static const List<String> genders = ['MALE', 'FEMALE'];

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.profile.fullName ?? '');
    _dobController =
        TextEditingController(text: widget.profile.dateOfBirth ?? '');
    _selectedPosition = widget.profile.position;
    _selectedGender = widget.profile.gender;
    _selectedCountry = widget.profile.country;
    _nameFocus.addListener(() => setState(() {}));
    _dobFocus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant ProfileInfoSectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isEditMode && !oldWidget.isEditMode) {
      _nameController.text = widget.profile.fullName ?? '';
      _dobController.text = widget.profile.dateOfBirth ?? '';
      _selectedPosition = widget.profile.position;
      _selectedGender = widget.profile.gender;
      _selectedCountry = widget.profile.country;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _nameFocus.dispose();
    _dobFocus.dispose();
    super.dispose();
  }

  void _handleSave() {
    final fields = <String, dynamic>{};
    if (_nameController.text != (widget.profile.fullName ?? '')) {
      fields['fullName'] = _nameController.text;
    }
    if (_dobController.text != (widget.profile.dateOfBirth ?? '')) {
      fields['dateOfBirth'] = _dobController.text;
    }
    if (_selectedPosition != widget.profile.position) {
      fields['position'] = _selectedPosition;
    }
    if (_selectedGender != widget.profile.gender) {
      fields['gender'] = _selectedGender;
    }
    if (_selectedCountry != widget.profile.country) {
      fields['country'] = _selectedCountry;
    }
    if (fields.isNotEmpty) {
      widget.onSave(fields);
    } else {
      widget.onToggleEdit();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PERSONAL INFO',
                style: TextStyle(
                  color: AppColors.goldMiddle,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              GestureDetector(
                onTap: widget.onToggleEdit,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.isEditMode
                        ? AppColors.whiteColor.withValues(alpha: 0.08)
                        : AppColors.goldMiddle.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.isEditMode
                          ? AppColors.whiteColor.withValues(alpha: 0.15)
                          : AppColors.goldMiddle.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.isEditMode ? Icons.close : Icons.edit_outlined,
                        size: 14,
                        color: widget.isEditMode
                            ? AppColors.whiteColor.withValues(alpha: 0.7)
                            : AppColors.goldMiddle,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.isEditMode ? 'Cancel' : 'Edit',
                        style: TextStyle(
                          color: widget.isEditMode
                              ? AppColors.whiteColor.withValues(alpha: 0.7)
                              : AppColors.goldMiddle,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Content card
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: widget.isEditMode
              ? _buildEditContent()
              : _buildViewContent(),
        ),
      ],
    );
  }

  Widget _buildViewContent() {
    return Container(
      key: const ValueKey('view'),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.whiteColor.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildViewItem(
            icon: Icons.person_outline,
            label: 'Full Name',
            value: widget.profile.fullName ?? '—',
            isFirst: true,
          ),
          _buildViewItem(
            icon: Icons.cake_outlined,
            label: 'Date of Birth',
            value: _formatDob(widget.profile.dateOfBirth),
          ),
          _buildViewItem(
            icon: Icons.sports_soccer,
            label: 'Position',
            value: widget.profile.position != null
                ? '${widget.profile.position!} • ${positionNames[widget.profile.position!] ?? ''}'
                : '—',
          ),
          _buildViewItem(
            icon: widget.profile.gender?.toUpperCase() == 'FEMALE'
                ? Icons.person_2_outlined
                : Icons.person_outline,
            label: 'Gender',
            value: widget.profile.gender != null
                ? widget.profile.gender![0] +
                    widget.profile.gender!.substring(1).toLowerCase()
                : '—',
          ),
          _buildCountryViewItem(
            code: widget.profile.country,
            isLast: true,
          ),
        ],
      ),
    );
  }

  String _formatDob(String? dob) {
    if (dob == null || dob.isEmpty) return '—';
    try {
      final date = DateTime.parse(dob);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month]} ${date.day}, ${date.year}';
    } catch (_) {
      return dob;
    }
  }

  Widget _buildViewItem({
    required IconData icon,
    required String label,
    required String value,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
              16, isFirst ? 16 : 12, 16, isLast ? 16 : 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.goldMiddle.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.goldMiddle, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: AppColors.whiteColor.withValues(alpha: 0.45),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: const TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 68),
            child: Divider(
              color: AppColors.whiteColor.withValues(alpha: 0.06),
              height: 1,
            ),
          ),
      ],
    );
  }

  Widget _buildCountryViewItem({
    required String? code,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final flag = countryFlagFromCode(code);
    final name = countryNameFromCode(code);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
              16, isFirst ? 16 : 12, 16, isLast ? 16 : 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.goldMiddle.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: flag != null
                      ? Text(flag, style: const TextStyle(fontSize: 20))
                      : const Icon(Icons.public, color: AppColors.goldMiddle, size: 18),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Country',
                      style: TextStyle(
                        color: AppColors.whiteColor.withValues(alpha: 0.45),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name ?? '—',
                      style: const TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 68),
            child: Divider(
              color: AppColors.whiteColor.withValues(alpha: 0.06),
              height: 1,
            ),
          ),
      ],
    );
  }

  Widget _buildEditContent() {
    return Container(
      key: const ValueKey('edit'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.goldMiddle.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildEditField(
            controller: _nameController,
            focusNode: _nameFocus,
            label: 'Full Name',
            hint: 'Enter your full name',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 14),
          _buildEditField(
            controller: _dobController,
            focusNode: _dobFocus,
            label: 'Date of Birth',
            hint: 'Select date',
            icon: Icons.cake_outlined,
            readOnly: true,
            onTap: () async {
              DateTime? initial;
              if (_dobController.text.isNotEmpty) {
                try {
                  initial = DateTime.parse(_dobController.text);
                } catch (_) {}
              }
              final picked =
                  await showDobPicker(context, initialDate: initial);
              if (picked != null) {
                _dobController.text =
                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
              }
            },
            suffixIcon: const Icon(Icons.calendar_today,
                color: AppColors.goldMiddle, size: 16),
          ),
          const SizedBox(height: 14),
          _buildDropdown(
            label: 'Position',
            icon: Icons.sports_soccer,
            value: _selectedPosition,
            items: positions,
            displayMapper: (v) => '$v • ${positionNames[v] ?? ''}',
            onChanged: (v) => setState(() => _selectedPosition = v),
          ),
          const SizedBox(height: 14),
          _buildDropdown(
            label: 'Gender',
            icon: Icons.wc_outlined,
            value: _selectedGender,
            items: genders,
            displayMapper: (v) => v[0] + v.substring(1).toLowerCase(),
            onChanged: (v) => setState(() => _selectedGender = v),
          ),
          const SizedBox(height: 14),
          _buildCountryPicker(),
          const SizedBox(height: 24),

          // Save button
          widget.isSaving
              ? const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
                  ),
                )
              : SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradientVertical,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldMiddle.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, color: AppColors.textColor, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'SAVE CHANGES',
                            style: TextStyle(
                              color: AppColors.textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildEditField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required IconData icon,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    final isFocused = focusNode.hasFocus;
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(color: AppColors.whiteColor, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: isFocused
              ? AppColors.goldMiddle
              : AppColors.whiteColor.withValues(alpha: 0.5),
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        hintText: hint,
        hintStyle:
            TextStyle(color: AppColors.whiteColor.withValues(alpha: 0.25)),
        prefixIcon: Icon(
          icon,
          color: isFocused
              ? AppColors.goldMiddle
              : AppColors.whiteColor.withValues(alpha: 0.4),
          size: 18,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.whiteColor.withValues(alpha: 0.05),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.whiteColor.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.goldMiddle.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      cursorColor: AppColors.goldMiddle,
    );
  }

  Widget _buildCountryPicker() {
    final flag = countryFlagFromCode(_selectedCountry);
    final name = countryNameFromCode(_selectedCountry);
    final hasSelection = _selectedCountry != null;

    return GestureDetector(
      onTap: () async {
        final picked = await showCountryPicker(
          context,
          selectedCode: _selectedCountry,
        );
        if (picked != null) {
          setState(() => _selectedCountry = picked.code);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.whiteColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.whiteColor.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            if (hasSelection && flag != null)
              Text(flag, style: const TextStyle(fontSize: 20))
            else
              Icon(
                Icons.public,
                color: AppColors.whiteColor.withValues(alpha: 0.4),
                size: 18,
              ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hasSelection ? name ?? '' : 'Select Country',
                style: TextStyle(
                  color: hasSelection
                      ? AppColors.whiteColor
                      : AppColors.whiteColor.withValues(alpha: 0.25),
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.goldMiddle,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String Function(String)? displayMapper,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.whiteColor.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon,
              color: AppColors.whiteColor.withValues(alpha: 0.4), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                hint: Text(
                  'Select $label',
                  style: TextStyle(
                    color: AppColors.whiteColor.withValues(alpha: 0.25),
                    fontSize: 15,
                  ),
                ),
                dropdownColor: const Color(0xFF1A1A1A),
                icon: const Icon(Icons.keyboard_arrow_down,
                    color: AppColors.goldMiddle, size: 20),
                isExpanded: true,
                style:
                    const TextStyle(color: AppColors.whiteColor, fontSize: 15),
                items: items.map((item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      displayMapper != null ? displayMapper(item) : item,
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
