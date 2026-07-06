import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../core/constants.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';

class CreateRaceScreen extends ConsumerStatefulWidget {
  const CreateRaceScreen({super.key});

  @override
  ConsumerState<CreateRaceScreen> createState() => _CreateRaceScreenState();
}

class _CreateRaceScreenState extends ConsumerState<CreateRaceScreen> {
  final _nameController = TextEditingController(text: 'Finals Week Step-Off');
  RaceCategory _category = RaceCategory.steps;
  RaceDuration _duration = RaceDuration.oneWeek;
  JoinPolicy _joinPolicy = JoinPolicy.friends;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Give your race a name first!')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final raceId = await ref.read(raceRepositoryProvider).createRace(
            name: name,
            category: _category,
            duration: _duration,
            joinPolicy: _joinPolicy,
          );
      ref.invalidate(myRacesProvider);
      if (mounted) {
        // Replace Create with the new race's detail (back → Races).
        context.pushReplacement('/races/$raceId');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create race: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Row(
              children: [
                AppBackButton(onTap: () => context.pop()),
                const SizedBox(width: 12),
                Text('New race', style: AppText.baloo(size: 24)),
              ],
            ),
            const SizedBox(height: 18),
            const _FieldLabel('NAME YOUR RACE'),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: AppText.baloo(size: 17, weight: FontWeight.w700),
              decoration: const InputDecoration(hintText: 'Race name'),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('CATEGORY'),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.2,
              children: [
                for (final category in RaceCategory.values)
                  _ChoiceChip(
                    label: '${category.icon} ${category.label}',
                    selected: _category == category,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const _FieldLabel('DURATION'),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (i, duration) in RaceDuration.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _ChoiceChip(
                      label: duration.label,
                      selected: _duration == duration,
                      onTap: () => setState(() => _duration = duration),
                      pill: true,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            const _FieldLabel('WHO CAN JOIN'),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.4,
              children: [
                for (final policy in JoinPolicy.values)
                  _ChoiceChip(
                    label: '${policy.icon} ${policy.label}',
                    selected: _joinPolicy == policy,
                    onTap: () => setState(() => _joinPolicy = policy),
                    fontSize: 14,
                  ),
              ],
            ),
            const SizedBox(height: 24),
            GradientCtaButton(
              label: 'Create race 🏁',
              busy: _submitting,
              onTap: _submit,
            ),
            const SizedBox(height: 10),
            Text(
              'Friends get an invite the moment you hit create',
              textAlign: TextAlign.center,
              style: AppText.nunito(size: 12, color: AppColors.textMuted2),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppText.nunito(
        size: 13,
        weight: FontWeight.w900,
        color: AppColors.textMuted,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.pill = false,
    this.fontSize = 15,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool pill;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.card,
          borderRadius: BorderRadius.circular(pill ? 999 : 16),
          border: Border.all(
            width: 2,
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppText.baloo(
            size: fontSize,
            color: selected ? AppColors.primaryLightText : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
