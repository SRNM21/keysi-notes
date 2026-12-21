import 'package:flutter/painting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/features/shared/utils/encrypted_note_image_provider.dart';

class NoteMediaCubit extends Cubit<int> {
  final NoteMediaRepository _mediaRepository;

  NoteMediaCubit({required NoteMediaRepository mediaRepository})
    : _mediaRepository = mediaRepository,
      super(mediaRepository.cacheGeneration);

  ImageProvider<Object> imageProviderFor(String mediaId, {int? cacheWidth}) {
    final EncryptedNoteImageProvider base = EncryptedNoteImageProvider(
      mediaId: mediaId,
      cacheGeneration: _mediaRepository.cacheGeneration,
      loader: _mediaRepository.loadImageBytes,
    );
    return ResizeImage.resizeIfNeeded(cacheWidth, null, base);
  }

  void notifyMediaChanged() {
    emit(_mediaRepository.cacheGeneration);
  }
}
