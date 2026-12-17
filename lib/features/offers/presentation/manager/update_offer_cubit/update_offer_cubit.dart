library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:fixgo/features/offers/domain/use_cases/upload_offer_image_use_case.dart';

import '../../../domain/use_cases/update_offer_use_case.dart';
import 'update_offer_states.dart';

@injectable
class UpdateOfferCubit extends Cubit<UpdateOfferStates> {
  final UpdateOfferUseCase updateOfferUseCase;
  final UploadOfferImageUseCase uploadOfferImageUseCase;

  UpdateOfferCubit(this.updateOfferUseCase, this.uploadOfferImageUseCase)
    : super(UpdateOfferInitial());

  static const _folderName = "offers_images";

  Future<String> uploadOfferImage(XFile image) {
    return uploadOfferImageUseCase(image: image, folderName: _folderName);
  }

  /// Updates the offer. Any [newImages] are uploaded in parallel first and
  /// appended after the kept [images]. Pass an empty [imageUrl] to make the
  /// first image of the final list the cover.
  Future<void> updateOffer({
    required String offerId,
    required String title,
    required String description,
    required String category,
    required String serviceCategory,
    required int yearsOfExperience,
    required String imageUrl,
    required List<String> images,
    required String location,
    List<XFile> newImages = const [],
    double? latitude,
    double? longitude,
    String? neighborhood,
    String? profession,
  }) async {
    emit(UpdateOfferLoading());

    try {
      final uploadedUrls = newImages.isEmpty
          ? const <String>[]
          : await Future.wait(newImages.map(uploadOfferImage));
      final allImages = [...images, ...uploadedUrls];

      await updateOfferUseCase.call(
        offerId: offerId,
        title: title,
        description: description,
        category: category,
        serviceCategory: serviceCategory,
        yearsOfExperience: yearsOfExperience,
        imageUrl: imageUrl.isEmpty && allImages.isNotEmpty
            ? allImages.first
            : imageUrl,
        images: allImages,
        location: location,
        latitude: latitude,
        longitude: longitude,
        neighborhood: neighborhood,
        profession: profession,
      );

      emit(UpdateOfferSuccess());
    } catch (e) {
      emit(UpdateOfferFailure(e.toString()));
    }
  }
}
