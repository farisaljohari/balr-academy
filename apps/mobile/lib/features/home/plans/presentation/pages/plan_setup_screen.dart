import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/plans_bloc.dart';
import '../bloc/plans_event.dart';
import '../bloc/plans_state.dart';

class PlanSetupScreen extends StatefulWidget {
  const PlanSetupScreen({super.key});

  @override
  State<PlanSetupScreen> createState() => _PlanSetupScreenState();
}

class _PlanSetupScreenState extends State<PlanSetupScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Selections
  int? _selectedDuration;
  int? _selectedDaysPerWeek;
  final Set<String> _selectedDays = {};
  String? _selectedLevel;

  static const _durations = [30, 45, 60];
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
  static const _levels = ['Beginner', 'Advanced'];

  bool get _canProceed {
    switch (_currentStep) {
      case 0:
        return _selectedDuration != null;
      case 1:
        return _selectedDaysPerWeek != null;
      case 2:
        return _selectedDays.length == _selectedDaysPerWeek;
      case 3:
        return _selectedLevel != null;
      default:
        return false;
    }
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _generatePlan();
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

  void _generatePlan() {
    context.read<PlansBloc>().add(CreatePlan(
          durationDays: _selectedDuration!,
          daysPerWeek: _selectedDaysPerWeek!,
          preferredDays: _selectedDays.toList(),
          level: _selectedLevel!,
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
            'CREATE YOUR PLAN',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        body: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: List.generate(4, (i) {
                  return Expanded(
                    child: Container(
                      height: 3,
                      margin: EdgeInsets.only(right: i < 3 ? 8 : 0),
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
                  _buildLevelStep(),
                ],
              ),
            ),
            // Bottom button
            BlocBuilder<PlansBloc, PlansState>(
              builder: (context, state) {
                final isCreating = state is PlansCreating;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: _canProceed && !isCreating
                            ? AppColors.goldGradientHorizontal
                            : null,
                        color: !_canProceed || isCreating
                            ? Colors.white.withValues(alpha: 0.1)
                            : null,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: MaterialButton(
                        onPressed: _canProceed && !isCreating ? _nextStep : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: isCreating
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _currentStep == 3 ? 'Generate Plan' : 'Continue',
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
            'HOW LONG IS YOUR PLAN?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose the duration of your training plan',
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
            'HOW MANY DAYS PER WEEK?',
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
                        _selectedDays.clear(); // Reset day selection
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
          if (_selectedDaysPerWeek != null) ...[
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
                  isSelected || _selectedDays.length < (_selectedDaysPerWeek ?? 0);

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

  // ─── Step 4: Level ───

  Widget _buildLevelStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Text(
            'CHOOSE YOUR LEVEL',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select the difficulty that fits your skill',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 32),
          ...List.generate(_levels.length, (i) {
            final level = _levels[i];
            final isSelected = _selectedLevel == level;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _OptionCard(
                title: level,
                subtitle: level == 'Beginner'
                    ? 'Start with the fundamentals'
                    : 'Challenge yourself with advanced drills',
                isSelected: isSelected,
                onTap: () => setState(() => _selectedLevel = level),
              ),
            );
          }),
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
