import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/training_plan.dart';
import '../bloc/plans_bloc.dart';
import '../bloc/plans_event.dart';
import '../bloc/plans_state.dart';

class PlanEditScreen extends StatefulWidget {
  final TrainingPlan currentPlan;

  const PlanEditScreen({super.key, required this.currentPlan});

  @override
  State<PlanEditScreen> createState() => _PlanEditScreenState();
}

class _PlanEditScreenState extends State<PlanEditScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Selections — initialized from current plan
  late int _selectedDuration;
  late int _selectedDaysPerWeek;
  late Set<String> _selectedDays;

  static const _allDurations = [30, 45, 60];
  static const _daysPerWeekOptions = [1, 2, 3, 4];
  static const _weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _weekDayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  late List<int> _durations;

  @override
  void initState() {
    super.initState();
    _selectedDuration = widget.currentPlan.durationDays;
    _selectedDaysPerWeek = widget.currentPlan.daysPerWeek;
    _selectedDays = Set<String>.from(widget.currentPlan.preferredDays);

    // Filter out durations that would end the plan before today
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDate = DateTime(
      widget.currentPlan.startDate.year,
      widget.currentPlan.startDate.month,
      widget.currentPlan.startDate.day,
    );
    final daysElapsed = today.difference(startDate).inDays;
    // Duration must be > daysElapsed so endDate (startDate + duration - 1) >= today
    _durations = _allDurations.where((d) => d > daysElapsed).toList();
    // Fallback: if all options are too short, keep current duration as the only option
    if (_durations.isEmpty) {
      _durations = [widget.currentPlan.durationDays];
    }
  }

  bool get _canProceed {
    switch (_currentStep) {
      case 0:
        return true; // Duration always has a selection
      case 1:
        return true; // Days per week always has a selection
      case 2:
        return _selectedDays.length == _selectedDaysPerWeek;
      default:
        return false;
    }
  }

  bool get _hasChanges {
    return _selectedDuration != widget.currentPlan.durationDays ||
        _selectedDaysPerWeek != widget.currentPlan.daysPerWeek ||
        !_samePreferredDays;
  }

  bool get _samePreferredDays {
    if (_selectedDays.length != widget.currentPlan.preferredDays.length) return false;
    return _selectedDays.containsAll(widget.currentPlan.preferredDays);
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _savePlan();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _savePlan() {
    if (!_hasChanges) {
      Navigator.pop(context);
      return;
    }

    context.read<PlansBloc>().add(EditPlan(
          planId: widget.currentPlan.uuid,
          durationDays: _selectedDuration != widget.currentPlan.durationDays
              ? _selectedDuration
              : null,
          daysPerWeek: _selectedDaysPerWeek != widget.currentPlan.daysPerWeek
              ? _selectedDaysPerWeek
              : null,
          preferredDays: !_samePreferredDays ? _selectedDays.toList() : null,
        ));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlansBloc, PlansState>(
      listener: (context, state) {
        if (state is PlansLoaded) {
          Navigator.pop(context, true);
        } else if (state is PlansError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red[700],
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (_currentStep > 0) {
                _prevStep();
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: const Text(
            'EDIT YOUR PLAN',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        body: Column(
          children: [
            // Progress indicator (3 steps)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Container(
                      height: 3,
                      margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: i <= _currentStep
                            ? AppColors.goldGradientHorizontal
                            : null,
                        color: i > _currentStep
                            ? Colors.white.withValues(alpha: 0.15)
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ),
            // Step content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildDurationStep(),
                  _buildDaysPerWeekStep(),
                  _buildPreferredDaysStep(),
                ],
              ),
            ),
            // Bottom button
            BlocBuilder<PlansBloc, PlansState>(
              builder: (context, state) {
                final isEditing = state is PlansEditing;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: _canProceed && !isEditing
                            ? AppColors.goldGradientHorizontal
                            : null,
                        color: !_canProceed || isEditing
                            ? Colors.white.withValues(alpha: 0.1)
                            : null,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: MaterialButton(
                        onPressed: _canProceed && !isEditing ? _nextStep : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: isEditing
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _currentStep == 2 ? 'Save Changes' : 'Continue',
                                style: TextStyle(
                                  color: _canProceed
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.4),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Step 1: Duration ───

  Widget _buildDurationStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Text(
            'PLAN DURATION',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Change the duration of your training plan',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 32),
          ...List.generate(_durations.length, (i) {
            final duration = _durations[i];
            final isSelected = _selectedDuration == duration;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _OptionCard(
                title: '$duration Days',
                subtitle: '${(duration / 7).ceil()} weeks of training',
                isSelected: isSelected,
                onTap: () => setState(() => _selectedDuration = duration),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Step 2: Days per Week ───

  Widget _buildDaysPerWeekStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Text(
            'DAYS PER WEEK',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'How often would you like to train each week?',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: _daysPerWeekOptions.map((days) {
              final isSelected = _selectedDaysPerWeek == days;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: days < 4 ? 12 : 0,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDaysPerWeek = days;
                        _selectedDays.clear();
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? AppColors.goldGradientHorizontal
                            : null,
                        color: isSelected
                            ? null
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: isSelected
                            ? null
                            : Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                      ),
                      child: Center(
                        child: Text(
                          '$days',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedDaysPerWeek > 0) ...[
            const SizedBox(height: 16),
            Text(
              '$_selectedDaysPerWeek ${_selectedDaysPerWeek == 1 ? "session" : "sessions"} per week',
              style: TextStyle(
                color: AppColors.goldMiddle,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Step 3: Preferred Days ───

  Widget _buildPreferredDaysStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Text(
            'WHICH DAYS?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick $_selectedDaysPerWeek ${_selectedDaysPerWeek == 1 ? "day" : "days"} you prefer to train',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(_weekDays.length, (i) {
              final day = _weekDays[i];
              final short = _weekDayShort[i];
              final isSelected = _selectedDays.contains(day);
              final canSelect =
                  isSelected || _selectedDays.length < _selectedDaysPerWeek;

              return GestureDetector(
                onTap: () {
                  if (!canSelect && !isSelected) return;
                  setState(() {
                    if (isSelected) {
                      _selectedDays.remove(day);
                    } else {
                      _selectedDays.add(day);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: (MediaQuery.of(context).size.width - 48 - 30) / 4,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient:
                        isSelected ? AppColors.goldGradientHorizontal : null,
                    color: isSelected
                        ? null
                        : canSelect
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected
                        ? null
                        : Border.all(
                            color: Colors.white.withValues(
                              alpha: canSelect ? 0.1 : 0.05,
                            ),
                          ),
                  ),
                  child: Center(
                    child: Text(
                      short,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : canSelect
                                ? Colors.white.withValues(alpha: 0.8)
                                : Colors.white.withValues(alpha: 0.3),
                        fontSize: 15,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          if (_selectedDays.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              '${_selectedDays.length} / $_selectedDaysPerWeek days selected',
              style: TextStyle(
                color: AppColors.goldMiddle,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Reusable selection card ───

class _OptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.goldGradientHorizontal : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }
}
