import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../common_widgets/custom_buttons.dart';
import '../../../common_widgets/translated_text.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/app_messenger.dart';
import '../../../utils/responsive_ext.dart';
import '../data/community_repository.dart';

/// Off until the backend exposes the ZingUp RSVP endpoint.
/// Enable with `--dart-define=RSVP_ENABLED=true`.
const kRsvpEnabled = bool.fromEnvironment('RSVP_ENABLED');

class RsvpSheet extends HookConsumerWidget {
  final String eventId;

  const RsvpSheet({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attending = useState<bool?>(null);
    final countController = useTextEditingController();
    final isSubmitting = useState(false);

    Future<void> submit() async {
      final answer = attending.value;
      if (answer == null) {
        AppMessenger.showInfo('Please select Yes or No.');
        return;
      }
      var count = 0;
      if (answer) {
        count = int.tryParse(countController.text) ?? 0;
        if (count < 1) {
          AppMessenger.showInfo(
            'Please enter the total number of attending members.',
          );
          return;
        }
      }
      isSubmitting.value = true;
      try {
        await ref
            .read(communityRepositoryProvider)
            .submitRsvp(eventId, attending: answer, attendeeCount: count);
        if (context.mounted) Navigator.of(context).pop();
        AppMessenger.showSuccess('Your RSVP has been submitted.');
      } catch (e) {
        AppMessenger.showException(
          e,
          fallbackMessage: 'We couldn\'t submit your RSVP. Please try again.',
        );
        if (context.mounted) isSubmitting.value = false;
      }
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        20.h,
        20.w,
        MediaQuery.viewInsetsOf(context).bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TranslatedText(
            'Will you attend this event?',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.indigo,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              for (final option in const [(true, 'Yes'), (false, 'No')])
                Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: ChoiceChip(
                    label: TranslatedText(option.$2),
                    selected: attending.value == option.$1,
                    selectedColor: AppColors.orangeLight,
                    onSelected: (_) => attending.value = option.$1,
                  ),
                ),
            ],
          ),
          if (attending.value == true) ...[
            SizedBox(height: 16.h),
            TextField(
              controller: countController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Total number of attending members',
              ),
            ),
          ],
          SizedBox(height: 20.h),
          isSubmitting.value
              ? const Center(child: CircularProgressIndicator())
              : PrimaryButton(text: 'Submit RSVP', onPressed: submit),
        ],
      ),
    );
  }
}
