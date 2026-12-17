import 'package:flutter/material.dart';
import '../features/profile/data/profile_options.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_ext.dart';
import 'custom_inputs.dart';
import 'translated_text.dart';

abstract final class SurnameTooltips {
  static const surname = 'Your current family surname (last name).';
  static const differentSurname =
      'For married women: your other surname, if it is different from the surname entered above.';
  static const maternal = "Your mother's surname before her marriage.";
}

const kNoSelfiesMessage = 'No selfies allowed.';

/// Field label with an optional tap-to-show info tooltip.
class FieldLabel extends StatelessWidget {
  final String label;
  final String? tooltip;

  const FieldLabel(this.label, {super.key, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: TranslatedText(
              label,
              style: TextStyle(
                color: AppColors.indigo,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (tooltip != null) ...[
            SizedBox(width: 4.w),
            InfoTooltip(tooltip!),
          ],
        ],
      ),
    );
  }
}

class InfoTooltip extends StatelessWidget {
  final String message;

  const InfoTooltip(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 4),
      child: Icon(
        Icons.info_outline_rounded,
        size: 15.r,
        color: AppColors.textMuted,
      ),
    );
  }
}

class PhotoGuideline extends StatelessWidget {
  const PhotoGuideline({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: kNoSelfiesMessage,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 4),
      child: Padding(
        padding: EdgeInsets.all(6.r),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 14.r,
              color: AppColors.textMuted,
            ),
            SizedBox(width: 4.w),
            TranslatedText(
              'Photo guidelines',
              style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Labelled text field with an optional tooltip on the label.
class LabeledTextField extends StatelessWidget {
  final String label;
  final String? tooltip;
  final String? hintText;
  final TextEditingController controller;
  final int maxLines;
  final bool enabled;

  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.tooltip,
    this.hintText,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, tooltip: tooltip),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: hintText),
        ),
      ],
    );
  }
}

/// Dropdown bound to [controller]. With [allowOthers], an "Others" entry
/// reveals a text field and the typed text becomes the controller's value.
class OptionDropdownField extends StatefulWidget {
  final String label;
  final String hint;
  final List<String> options;
  final TextEditingController controller;
  final bool allowOthers;
  final Widget? prefixIcon;
  final ValueChanged<String>? onChanged;

  const OptionDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.options,
    required this.controller,
    this.allowOthers = false,
    this.prefixIcon,
    this.onChanged,
  });

  @override
  State<OptionDropdownField> createState() => _OptionDropdownFieldState();
}

class _OptionDropdownFieldState extends State<OptionDropdownField> {
  bool _isOthers = false;

  @override
  Widget build(BuildContext context) {
    final value = widget.controller.text.trim();
    // A saved value that is no longer in the list stays selectable.
    final items = [
      ...{...widget.options, if (!_isOthers && value.isNotEmpty) value}.toList()
        ..sort(),
      if (widget.allowOthers) kOthersOption,
    ];
    final selected = _isOthers ? kOthersOption : (value.isEmpty ? null : value);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(widget.label),
        SearchableDropdownFormField<String>(
          key: ValueKey('${widget.label}_$selected'),
          initialValue: selected,
          decoration: InputDecoration(
            prefixIcon: widget.prefixIcon,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 12.h,
            ),
          ),
          items: [
            for (final option in items)
              DropdownMenuItem(
                value: option,
                child: TranslatedText(
                  option,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              if (widget.allowOthers && v == kOthersOption) {
                if (!_isOthers) widget.controller.clear();
                _isOthers = true;
              } else {
                _isOthers = false;
                widget.controller.text = v;
              }
            });
            widget.onChanged?.call(widget.controller.text);
          },
          hint: TranslatedText(widget.hint),
          isExpanded: true,
        ),
        if (_isOthers) ...[
          SizedBox(height: 8.h),
          TextField(
            controller: widget.controller,
            textCapitalization: TextCapitalization.words,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              hintText: 'Enter ${widget.label.replaceAll('*', '').trim()}',
            ),
          ),
        ],
      ],
    );
  }
}
