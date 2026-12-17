import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fixgo/core/components/custom_app_bar.dart';
import 'package:fixgo/core/components/custom_top_error_message.dart';
import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/services/location_service/get_address_from_lat_lng.dart';
import 'package:fixgo/core/services/location_service/location_service.dart';
import 'package:fixgo/features/home/presentation/tabs/services/presentation/widgets/edit_service_form.dart';
import 'package:fixgo/features/offers/domain/entities/offer_entity.dart';
import 'package:fixgo/features/offers/presentation/manager/offers_cubit/offers_cubit.dart';
import 'package:fixgo/features/offers/presentation/manager/update_offer_cubit/update_offer_cubit.dart';
import 'package:fixgo/features/offers/presentation/manager/update_offer_cubit/update_offer_states.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class EditServiceView extends StatefulWidget {
  final OfferEntity offer;

  const EditServiceView({super.key, required this.offer});

  @override
  State<EditServiceView> createState() => _EditServiceViewState();
}

class _EditServiceViewState extends State<EditServiceView> {
  static const _baseExperiences = ["1", "2", "3", "4", "5", "10+"];

  late String selectedCategory;
  late String selectedService;
  late String selectedExperience;
  late final List<String> experiences;
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  final TextEditingController locationController = TextEditingController();

  /// Already uploaded images the provider keeps.
  late final List<String> existingImages;

  /// Newly picked images, uploaded only when saving.
  final List<XFile> newImages = [];

  double? selectedLat;
  double? selectedLng;
  bool isLoading = false;

  List<String> get currentServices =>
      ServiceCategories.getServiceIdsByCategory(selectedCategory);

  @override
  void initState() {
    super.initState();
    final offer = widget.offer;

    // Old offers may hold a category the app no longer knows; fall back to
    // the first category so the service list is never empty.
    final storedCategoryId = ServiceCategories.categoryId(offer.category);
    selectedCategory =
        ServiceCategories.mainCategoryIds.contains(storedCategoryId)
        ? storedCategoryId
        : ServiceCategories.mainCategoryIds.first;

    final availableServices = currentServices;
    final storedServiceId = ServiceCategories.serviceId(offer.serviceCategory);
    selectedService = availableServices.contains(storedServiceId)
        ? storedServiceId
        : availableServices.first;

    // Map the stored years onto the dropdown values; values that aren't in
    // the list (e.g. 8) are kept so the dropdown never gets an unknown value.
    final years = offer.yearsOfExperience;
    selectedExperience = years >= 10 ? "10+" : (years < 1 ? "1" : "$years");
    if (_baseExperiences.contains(selectedExperience)) {
      experiences = _baseExperiences;
    } else {
      final numeric = [
        ..._baseExperiences.where((e) => !e.endsWith("+")),
        selectedExperience,
      ]..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
      experiences = [...numeric, "10+"];
    }

    titleController = TextEditingController(text: offer.title);
    descriptionController = TextEditingController(text: offer.description);

    existingImages = [
      ...offer.images.where((url) => url.isNotEmpty),
      // Legacy offers only stored a single cover image.
      if (offer.images.isEmpty && offer.imageUrl.isNotEmpty) offer.imageUrl,
    ];
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isSuccess = false}) {
    CustomTopErrorMessage.show(context, message: message, isSuccess: isSuccess);
  }

  Future<void> pickImages() async {
    final images = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (images.isEmpty || !mounted) return;
    setState(() => newImages.addAll(images));
  }

  Future<void> selectLocation() async {
    final l10n = AppLocalizations.of(context);
    final position = await LocationService.getCurrentLocation(
      context,
      offerSettingsWhenBlocked: true,
    );
    if (position == null || !mounted) return;

    final address = await getAddressFromLatLng(position);
    if (!mounted) return;

    setState(() {
      selectedLat = position.latitude;
      selectedLng = position.longitude;
      locationController.text = address;
    });
    _showMessage(l10n.locationSelected, isSuccess: true);
  }

  void updateService() {
    if (isLoading) return;
    final l10n = AppLocalizations.of(context);
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) return _showMessage(l10n.enterServiceTitle);
    if (description.isEmpty) return _showMessage(l10n.serviceBioRequired);
    if (existingImages.isEmpty && newImages.isEmpty) {
      return _showMessage(l10n.selectServiceImage);
    }

    final offer = widget.offer;
    final keepsCover = existingImages.contains(offer.imageUrl);

    context.read<UpdateOfferCubit>().updateOffer(
      offerId: offer.id,
      title: title,
      description: description,
      category: selectedCategory,
      serviceCategory: selectedService,
      yearsOfExperience:
          int.tryParse(selectedExperience.replaceAll("+", "")) ?? 1,
      // Keep the current cover if it is still in the gallery, otherwise let
      // the cubit use the first image of the final list.
      imageUrl: keepsCover ? offer.imageUrl : "",
      images: List.of(existingImages),
      newImages: List.of(newImages),
      location: offer.location,
      latitude: selectedLat,
      longitude: selectedLng,
      neighborhood: offer.neighborhood,
      profession: offer.profession ?? "",
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateOfferCubit, UpdateOfferStates>(
      listener: _handleUpdateState,
      child: Scaffold(
        appBar: CustomAppBar(title: AppLocalizations.of(context).editService),
        body: EditServiceForm(
          selectedCategory: selectedCategory,
          selectedService: selectedService,
          selectedExperience: selectedExperience,
          categories: ServiceCategories.mainCategoryIds,
          services: currentServices,
          experiences: experiences,
          existingImages: existingImages,
          newImages: newImages,
          titleController: titleController,
          descriptionController: descriptionController,
          locationController: locationController,
          isLoading: isLoading,
          onCategoryChanged: (value) {
            if (value == null || value == selectedCategory) return;
            final services = ServiceCategories.getServiceIdsByCategory(value);
            if (services.isEmpty) return;
            setState(() {
              selectedCategory = value;
              selectedService = services.first;
            });
          },
          onServiceChanged: (value) {
            if (value == null) return;
            setState(() => selectedService = value);
          },
          onExperienceChanged: (value) {
            if (value == null) return;
            setState(() => selectedExperience = value);
          },
          onPickImages: pickImages,
          onRemoveExistingImage: (index) =>
              setState(() => existingImages.removeAt(index)),
          onRemoveNewImage: (index) =>
              setState(() => newImages.removeAt(index)),
          onSelectLocation: selectLocation,
          onSubmit: updateService,
        ),
      ),
    );
  }

  Future<void> _handleUpdateState(
    BuildContext context,
    UpdateOfferStates state,
  ) async {
    if (state is UpdateOfferLoading) {
      setState(() => isLoading = true);
      return;
    }
    if (state is UpdateOfferSuccess) {
      setState(() => isLoading = false);
      _showMessage(
        AppLocalizations.of(context).serviceUpdatedSuccess,
        isSuccess: true,
      );
      // Refresh in the background instead of blocking the pop on it.
      context.read<OffersCubit>().loadHomeOffers();
      context.pop(true);
      return;
    }
    if (state is UpdateOfferFailure) {
      setState(() => isLoading = false);
      _showMessage(state.message);
    }
  }
}
