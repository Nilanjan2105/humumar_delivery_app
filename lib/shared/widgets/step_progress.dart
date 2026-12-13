import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Reusable 3-step horizontal progress indicator (`01 Personal`, `02 Vehicle`, `03 Documents`).
class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.currentStep,
    required this.onStepTap,
  });

  final int currentStep;
  final ValueChanged<int> onStepTap;

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('01', 'Personal'),
      ('02', 'Vehicle'),
      ('03', 'Documents'),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onStepTap(i),
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: i < currentStep
                          ? AppColors.emeraldGreen
                          : i == currentStep
                              ? AppColors.primary
                              : AppColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i < currentStep
                            ? AppColors.emeraldGreen
                            : i == currentStep
                                ? AppColors.primary
                                : AppColors.surfaceDim,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: i < currentStep
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            )
                          : Text(
                              steps[i].$1,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: i == currentStep
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    steps[i].$2,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: i == currentStep
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: i == currentStep
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ),
          if (i < steps.length - 1)
            Padding(
              padding: const EdgeInsets.only(top: 17),
              child: Container(
                width: 34,
                height: 2,
                color: i < currentStep
                    ? AppColors.emeraldGreen
                    : AppColors.surfaceDim,
              ),
            ),
        ],
      ],
    );
  }
}
