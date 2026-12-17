import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fixgo/core/components/custom_button.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/l10n/app_localizations.dart';
import 'package:fixgo/core/constants/service_categories.dart';

import 'add_service_location_section.dart';
import 'edit_service_images_picker.dart';

class EditServiceForm extends StatelessWidget {
  final String selectedCategory;
  final String selectedService;
  final String selectedExperience;
  final List<String> categories;
  final List<String> services;
  final List<String> experiences;
  final List<String> existingImages;
  final List<XFile> newImages;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController locationController;
  final bool isLoading;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onServiceChanged;
  final ValueChanged<String?> onExperienceChanged;
  final VoidCallback onPickImages;
  final ValueChanged<int> onRemoveExistingImage;
  final ValueChanged<int> onRemoveNewImage;
  final Future<void> Function() onSelectLocation;
  final VoidCallback onSubmit;

  const EditServiceForm({
    super.key,
    required this.selectedCategory,
    required this.selectedService,
    required this.selectedExperience,
    required this.categories,
    required this.services,
    required this.experiences,
    required this.existingImages,
    required this.newImages,
    required this.titleController,
    required this.descriptionController,
    required this.locationController,
    required this.isLoading,
    required this.onCategoryChanged,
    required this.onServiceChanged,
    required this.onExperienceChanged,
    required this.onPickImages,
    required this.onRemoveExistingImage,
    required this.onRemoveNewImage,
    required this.onSelectLocation,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String serviceLabel(String value) =>
        ServiceCategories.labelFor(value, arabic: isArabic);

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.w(20),
        vertical: AppSizes.h(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _ServiceDropdown(
                  title: l10n.serviceCategory,
                  value: selectedCategory,
                  items: categories,
                  itemLabelBuilder: serviceLabel,
                  onChanged: isLoading ? null : onCategoryChanged,
                ),
              ),
              SizedBox(width: AppSizes.w(12)),
              Expanded(
                child: _ServiceDropdown(
                  // Rebuild when the category changes so the selected
                  // service resets to a value from the new list.
                  key: ValueKey('service-$selectedCategory'),
                  title: l10n.service,
                  value: selectedService,
                  items: services,
                  itemLabelBuilder: serviceLabel,
                  onChanged: isLoading ? null : onServiceChanged,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h(20)),
          _ServiceDropdown(
            title: l10n.yearsExperience,
            value: selectedExperience,
            items: experiences,
            itemLabelBuilder: (value) {
              final years = int.tryParse(value);
              return value.endsWith('+') || years == null
                  ? l10n.tenPlusYears
                  : l10n.yearValue(years);
            },
            onChanged: isLoading ? null : onExperienceChanged,
          ),
          SizedBox(height: AppSizes.h(24)),
          EditServiceImagesPicker(
            title: l10n.serviceImage,
            uploadHint: l10n.tapToUploadImage,
            existingUrls: existingImages,
            newImages: newImages,
            enabled: !isLoading,
            onPickImages: onPickImages,
            onRemoveExisting: onRemoveExistingImage,
            onRemoveNew: onRemoveNewImage,
          ),
          SizedBox(height: AppSizes.h(24)),
          _SectionTitle(l10n.serviceTitle),
          SizedBox(height: AppSizes.h(12)),
          TextFormField(
            controller: titleController,
            enabled: !isLoading,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(l10n.enterServiceTitle),
          ),
          SizedBox(height: AppSizes.h(24)),
          _SectionTitle(l10n.serviceBio),
          SizedBox(height: AppSizes.h(12)),
          TextFormField(
            controller: descriptionController,
            enabled: !isLoading,
            maxLines: 5,
            decoration: _inputDecoration(l10n.writeServiceBio),
          ),
          SizedBox(height: AppSizes.h(24)),
          _SectionTitle(l10n.selectLocation),
          SizedBox(height: AppSizes.h(12)),
          AddServiceLocationSection(
            controller: locationController,
            hint: l10n.selectLocation,
            onSelectLocation: isLoading ? () async {} : onSelectLocation,
          ),
          SizedBox(height: AppSizes.h(32)),
          CustomButton(
            text: l10n.editService,
            onPressed: onSubmit,
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }

  static InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: AppSizes.sp(15), fontWeight: FontWeight.w600),
    );
  }
}

class _ServiceDropdown extends StatelessWidget {
  final String title;
  final String value;
  final List<String> items;
  final ValueChanged<String?>? onChanged;
  final String Function(String)? itemLabelBuilder;

  const _ServiceDropdown({
    super.key,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppSizes.sp(14),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: AppSizes.h(8)),
        DropdownButtonFormField<String>(
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          initialValue: items.contains(value) ? value : null,
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSizes.w(14),
              vertical: AppSizes.h(14),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
            ),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    itemLabelBuilder?.call(item) ?? item,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(fontSize: AppSizes.sp(13)),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
