import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'gradient_button.dart';
import 'section_header.dart';

/// Sectioned create-group form used by the dashboard's create tab.
///
/// Keeping the form in its own widget makes the dashboard state small and the
/// layout easy to reuse (for example from a future modal or onboarding flow).
class CreateGroupPanel extends StatelessWidget {
  const CreateGroupPanel({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.subjectController,
    required this.locationController,
    required this.whatsappController,
    required this.descriptionController,
    required this.departments,
    required this.department,
    required this.onDepartmentChanged,
    required this.maxMembers,
    required this.onMaxMembersChanged,
    required this.sessionDateLabel,
    required this.expiryDateLabel,
    required this.onPickSessionDate,
    required this.onPickExpiryDate,
    required this.onCreate,
    required this.onClear,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController subjectController;
  final TextEditingController locationController;
  final TextEditingController whatsappController;
  final TextEditingController descriptionController;
  final List<String> departments;
  final String department;
  final ValueChanged<String> onDepartmentChanged;
  final int maxMembers;
  final ValueChanged<int> onMaxMembersChanged;
  final String sessionDateLabel;
  final String expiryDateLabel;
  final VoidCallback onPickSessionDate;
  final VoidCallback onPickExpiryDate;
  final VoidCallback onCreate;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          icon: Icons.add_circle_outline_rounded,
          title: 'Start a study circle',
          subtitle:
              'Set the topic, time and place — classmates can request to join.',
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 900) {
              return Column(
                children: [
                  _formCard(context),
                  const SizedBox(height: AppSpacing.lg),
                  const _CreateTips(),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _formCard(context)),
                const SizedBox(width: AppSpacing.lg),
                const SizedBox(width: 292, child: _CreateTips()),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _formCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel(
              icon: Icons.edit_note_rounded,
              title: 'The basics',
              hint: 'What is this circle about?',
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Group name *',
                hintText: 'e.g. HCI Final Exam Sprint',
                prefixIcon: Icon(Icons.groups_2_outlined, size: 20),
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Give your circle a name'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject / course *',
                hintText: 'e.g. Human Computer Interaction',
                prefixIcon: Icon(Icons.menu_book_outlined, size: 20),
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Add the course or subject'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              key: ValueKey(department),
              initialValue: department,
              isExpanded: true,
              borderRadius: BorderRadius.circular(AppRadii.md),
              icon: const Icon(Icons.expand_more_rounded),
              decoration: const InputDecoration(
                labelText: 'Department',
                prefixIcon: Icon(Icons.school_outlined, size: 20),
              ),
              items: departments
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: Text(item, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) onDepartmentChanged(value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText:
                    'What will you cover? Any prerequisites or goals for the group…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Divider(color: context.borderColor),
            const SizedBox(height: AppSpacing.lg),
            const _SectionLabel(
              icon: Icons.event_available_rounded,
              title: 'Schedule & logistics',
              hint: 'Help people show up at the right place.',
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _DateField(
                    label: 'Session date',
                    value: sessionDateLabel,
                    selected: sessionDateLabel != 'Pick a date',
                    icon: Icons.event_outlined,
                    onTap: onPickSessionDate,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _DateField(
                    label: 'Join by',
                    value: expiryDateLabel,
                    selected: expiryDateLabel != 'Pick a date',
                    icon: Icons.hourglass_bottom_rounded,
                    onTap: onPickExpiryDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location / platform',
                      hintText: 'Library Room 3 or Google Meet',
                      prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextFormField(
                    controller: whatsappController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'WhatsApp',
                      hintText: '03001234567',
                      prefixIcon: Icon(Icons.phone_outlined, size: 20),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                const _SectionLabel(
                  icon: Icons.people_alt_outlined,
                  title: 'Seats available',
                  hint: null,
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.brandColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    '$maxMembers members',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 5,
                activeTrackColor: context.brandColor,
                inactiveTrackColor: context.borderColor,
                thumbColor: context.brandColor,
                overlayColor: context.brandColor.withValues(alpha: 0.12),
              ),
              child: Slider(
                value: maxMembers.toDouble(),
                min: 2,
                max: 12,
                divisions: 10,
                label: '$maxMembers',
                onChanged: (value) => onMaxMembersChanged(value.round()),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: GradientButton(
                    label: 'Create study circle',
                    icon: Icons.rocket_launch_rounded,
                    onPressed: onCreate,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                TextButton(
                  onPressed: onClear,
                  child: const Text('Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.icon,
    required this.title,
    required this.hint,
  });

  final IconData icon;
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: context.brandColor),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
        if (hint != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              hint!,
              style: TextStyle(fontSize: 11, color: context.mutedText),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.md),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          suffixIcon: const Icon(Icons.calendar_month_outlined, size: 18),
        ),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            color: selected ? context.titleColor : context.mutedText,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _CreateTips extends StatelessWidget {
  const _CreateTips();

  @override
  Widget build(BuildContext context) {
    const tips = [
      (
        Icons.track_changes_rounded,
        'Name the outcome',
        '“Past papers + chapter 4” gets more joins than “Study group”.',
      ),
      (
        Icons.schedule_rounded,
        'Pick a real time',
        'A date and location turn interest into actual attendance.',
      ),
      (
        Icons.people_outline_rounded,
        'Keep it small',
        'Four to six people keeps every voice in the conversation.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.cardColor.withValues(alpha: 0.75),
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppGradients.brand,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Make it inviting',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < tips.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(tips[i].$1, size: 16, color: context.brandColor),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tips[i].$2,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tips[i].$3,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: context.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i != tips.length - 1) const SizedBox(height: AppSpacing.md),
          ],
          const SizedBox(height: AppSpacing.lg),
          Divider(color: context.borderColor),
          const SizedBox(height: AppSpacing.md),
          Text(
            'New circles start with you as the first member. Share the group to invite classmates once it is live.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: context.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
