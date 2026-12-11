import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nesd/ui/file_picker/file_system/filesystem_file.dart';

part 'file_picker_state.freezed.dart';

sealed class FilePickerState;

class FilePickerLoading extends FilePickerState;

class FilePickerError(final String message) extends FilePickerState;

@freezed
class FilePickerData({
  required final FilesystemFile directory,
  required final List<FilesystemFile> files,
  final bool refreshing = false,
}) extends FilePickerState with _$FilePickerData;
