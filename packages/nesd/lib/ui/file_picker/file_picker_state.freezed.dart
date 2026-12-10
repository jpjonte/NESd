// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'file_picker_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FilePickerData {


/// Create a copy of FilePickerData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilePickerDataCopyWith<FilePickerData> get copyWith => _$FilePickerDataCopyWithImpl<FilePickerData>(this as FilePickerData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FilePickerData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilePickerData&&(identical(other.directory, _this.directory) || other.directory == _this.directory)&&const DeepCollectionEquality().equals(other.files, _this.files)&&(identical(other.refreshing, _this.refreshing) || other.refreshing == _this.refreshing));
}


@override
int get hashCode {
  final _this = this as FilePickerData;
  return Object.hash(runtimeType,_this.directory,const DeepCollectionEquality().hash(_this.files),_this.refreshing);
}

@override
String toString() {
  final _this = this as FilePickerData;
  return 'FilePickerData(directory: ${_this.directory}, files: ${_this.files}, refreshing: ${_this.refreshing})';
}


}

/// @nodoc
abstract mixin class $FilePickerDataCopyWith<$Res>  {
  factory $FilePickerDataCopyWith(FilePickerData value, $Res Function(FilePickerData) _then) = _$FilePickerDataCopyWithImpl;
@useResult
$Res call({
 FilesystemFile directory, List<FilesystemFile> files, bool refreshing
});




}
/// @nodoc
class _$FilePickerDataCopyWithImpl<$Res>
    implements $FilePickerDataCopyWith<$Res> {
  _$FilePickerDataCopyWithImpl(this._self, this._then);

  final FilePickerData _self;
  final $Res Function(FilePickerData) _then;

/// Create a copy of FilePickerData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? directory = null,Object? files = null,Object? refreshing = null,}) {
  return _then(FilePickerData(
directory: null == directory ? _self.directory : directory // ignore: cast_nullable_to_non_nullable
as FilesystemFile,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<FilesystemFile>,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



// dart format on
