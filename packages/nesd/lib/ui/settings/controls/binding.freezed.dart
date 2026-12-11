// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'binding.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Binding {


/// Create a copy of Binding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BindingCopyWith<Binding> get copyWith => _$BindingCopyWithImpl<Binding>(this as Binding, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Binding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Binding&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.input, _this.input) || other.input == _this.input)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.type, _this.type) || other.type == _this.type));
}


@override
int get hashCode {
  final _this = this as Binding;
  return Object.hash(runtimeType,_this.index,_this.input,_this.action,_this.type);
}

@override
String toString() {
  final _this = this as Binding;
  return 'Binding(index: ${_this.index}, input: ${_this.input}, action: ${_this.action}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $BindingCopyWith<$Res>  {
  factory $BindingCopyWith(Binding value, $Res Function(Binding) _then) = _$BindingCopyWithImpl;
@useResult
$Res call({
 int index, InputCombination input, InputAction action, BindingType type
});


$InputCombinationCopyWith<$Res> get input;

}
/// @nodoc
class _$BindingCopyWithImpl<$Res>
    implements $BindingCopyWith<$Res> {
  _$BindingCopyWithImpl(this._self, this._then);

  final Binding _self;
  final $Res Function(Binding) _then;

/// Create a copy of Binding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = null,Object? input = null,Object? action = null,Object? type = null,}) {
  return _then(Binding(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,input: null == input ? _self.input : input // ignore: cast_nullable_to_non_nullable
as InputCombination,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as InputAction,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as BindingType,
  ));
}
/// Create a copy of Binding
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InputCombinationCopyWith<$Res> get input {
  
  return $InputCombinationCopyWith<$Res>(_self.input, (value) {
    return _then(_self.copyWith(input: value));
  });
}
}



// dart format on
