import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/bloc/note_media_cubit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NoteImageDisplay extends StatelessWidget {
  final String mediaId;
  final BoxFit fit;
  final int? cacheWidth;
  final double? width;
  final double? height;
  final Widget? unavailableFallback;

  const NoteImageDisplay({
    super.key,
    required this.mediaId,
    this.fit = BoxFit.contain,
    this.cacheWidth,
    this.width,
    this.height,
    this.unavailableFallback,
  });

  @override
  Widget build(BuildContext context) {
    final NoteMediaCubit? mediaCubit = context.readOrNull<NoteMediaCubit>();
    if (mediaCubit == null) {
      return unavailableFallback ??
          _NoteImageUnavailable(width: width, height: height);
    }

    return BlocBuilder<NoteMediaCubit, int>(
      bloc: mediaCubit,
      builder: (BuildContext context, int _) {
        final ImageProvider<Object> provider = mediaCubit.imageProviderFor(
          mediaId,
          cacheWidth: cacheWidth,
        );

        return Image(
          image: provider,
          fit: fit,
          width: width,
          height: height,
          gaplessPlayback: true,
          frameBuilder:
              (
                BuildContext context,
                Widget child,
                int? frame,
                bool wasSynchronouslyLoaded,
              ) {
                if (wasSynchronouslyLoaded || frame != null) {
                  return child;
                }
                return _NoteImageLoading(width: width, height: height);
              },
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) {
                return unavailableFallback ??
                    _NoteImageUnavailable(width: width, height: height);
              },
        );
      },
    );
  }
}

class _NoteImageLoading extends StatelessWidget {
  final double? width;
  final double? height;

  const _NoteImageLoading({this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height ?? AppDimensions.editorImageMinHeight,
      color: context.colors.surfaceContainer,
      alignment: Alignment.center,
      child: SizedBox.square(
        dimension: AppDimensions.loadingIndicatorSmallSize,
        child: CircularProgressIndicator(
          strokeWidth: AppDimensions.loadingIndicatorStrokeWidth,
          color: context.colors.primary,
        ),
      ),
    );
  }
}

class _NoteImageUnavailable extends StatelessWidget {
  final double? width;
  final double? height;

  const _NoteImageUnavailable({this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Container(
      width: width,
      height: height ?? AppDimensions.editorImageMinHeight,
      color: colors.surfaceContainer,
      padding: const EdgeInsets.all(AppStyle.s4),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppStyle.s2,
        children: <Widget>[
          Icon(
            LucideIcons.imageOff600,
            size: AppStyle.iconSizeMD,
            color: colors.onSurfaceVariant,
          ),
          Text(
            AppStrings.imageUnavailableLabel,
            style: context.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
