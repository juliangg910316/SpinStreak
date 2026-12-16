// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'evolution_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EvolutionState {

 EvolutionStatus get status;/// Tipo de periodo seleccionado; empieza en semanas (RF-1).
 TipoPeriodo get tipo;/// Periodos semanales, del actual al más antiguo.
 List<TotalesPeriodo> get semanas;/// Periodos mensuales, del actual al más antiguo.
 List<TotalesPeriodo> get meses;/// No hay ninguna sesión (RF-9).
 bool get sinSesiones;/// El `now()` de la última carga, para titular los periodos.
 DateTime? get hoy;
/// Create a copy of EvolutionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EvolutionStateCopyWith<EvolutionState> get copyWith => _$EvolutionStateCopyWithImpl<EvolutionState>(this as EvolutionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EvolutionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EvolutionState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.tipo, _this.tipo) || other.tipo == _this.tipo)&&const DeepCollectionEquality().equals(other.semanas, _this.semanas)&&const DeepCollectionEquality().equals(other.meses, _this.meses)&&(identical(other.sinSesiones, _this.sinSesiones) || other.sinSesiones == _this.sinSesiones)&&(identical(other.hoy, _this.hoy) || other.hoy == _this.hoy));
}


@override
int get hashCode {
  final _this = this as EvolutionState;
  return Object.hash(runtimeType,_this.status,_this.tipo,const DeepCollectionEquality().hash(_this.semanas),const DeepCollectionEquality().hash(_this.meses),_this.sinSesiones,_this.hoy);
}

@override
String toString() {
  final _this = this as EvolutionState;
  return 'EvolutionState(status: ${_this.status}, tipo: ${_this.tipo}, semanas: ${_this.semanas}, meses: ${_this.meses}, sinSesiones: ${_this.sinSesiones}, hoy: ${_this.hoy})';
}


}

/// @nodoc
abstract mixin class $EvolutionStateCopyWith<$Res>  {
  factory $EvolutionStateCopyWith(EvolutionState value, $Res Function(EvolutionState) _then) = _$EvolutionStateCopyWithImpl;
@useResult
$Res call({
 EvolutionStatus status, TipoPeriodo tipo, List<TotalesPeriodo> semanas, List<TotalesPeriodo> meses, bool sinSesiones, DateTime? hoy
});




}
/// @nodoc
class _$EvolutionStateCopyWithImpl<$Res>
    implements $EvolutionStateCopyWith<$Res> {
  _$EvolutionStateCopyWithImpl(this._self, this._then);

  final EvolutionState _self;
  final $Res Function(EvolutionState) _then;

/// Create a copy of EvolutionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? tipo = null,Object? semanas = null,Object? meses = null,Object? sinSesiones = null,Object? hoy = freezed,}) {
  return _then(EvolutionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EvolutionStatus,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoPeriodo,semanas: null == semanas ? _self.semanas : semanas // ignore: cast_nullable_to_non_nullable
as List<TotalesPeriodo>,meses: null == meses ? _self.meses : meses // ignore: cast_nullable_to_non_nullable
as List<TotalesPeriodo>,sinSesiones: null == sinSesiones ? _self.sinSesiones : sinSesiones // ignore: cast_nullable_to_non_nullable
as bool,hoy: freezed == hoy ? _self.hoy : hoy // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [EvolutionState].
extension EvolutionStatePatterns on EvolutionState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EvolutionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EvolutionState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EvolutionState value)  $default,){
final _that = this;
switch (_that) {
case _EvolutionState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EvolutionState value)?  $default,){
final _that = this;
switch (_that) {
case _EvolutionState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EvolutionStatus status,  TipoPeriodo tipo,  List<TotalesPeriodo> semanas,  List<TotalesPeriodo> meses,  bool sinSesiones,  DateTime? hoy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EvolutionState() when $default != null:
return $default(_that.status,_that.tipo,_that.semanas,_that.meses,_that.sinSesiones,_that.hoy);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EvolutionStatus status,  TipoPeriodo tipo,  List<TotalesPeriodo> semanas,  List<TotalesPeriodo> meses,  bool sinSesiones,  DateTime? hoy)  $default,) {final _that = this;
switch (_that) {
case _EvolutionState():
return $default(_that.status,_that.tipo,_that.semanas,_that.meses,_that.sinSesiones,_that.hoy);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EvolutionStatus status,  TipoPeriodo tipo,  List<TotalesPeriodo> semanas,  List<TotalesPeriodo> meses,  bool sinSesiones,  DateTime? hoy)?  $default,) {final _that = this;
switch (_that) {
case _EvolutionState() when $default != null:
return $default(_that.status,_that.tipo,_that.semanas,_that.meses,_that.sinSesiones,_that.hoy);case _:
  return null;

}
}

}

/// @nodoc


class _EvolutionState implements EvolutionState {
  const _EvolutionState({this.status = EvolutionStatus.loading, this.tipo = TipoPeriodo.semana,  List<TotalesPeriodo> semanas = const [],  List<TotalesPeriodo> meses = const [], this.sinSesiones = false, this.hoy}): _semanas = semanas,_meses = meses;
  

@override@JsonKey() final  EvolutionStatus status;
/// Tipo de periodo seleccionado; empieza en semanas (RF-1).
@override@JsonKey() final  TipoPeriodo tipo;
/// Periodos semanales, del actual al más antiguo.
 final  List<TotalesPeriodo> _semanas;
/// Periodos semanales, del actual al más antiguo.
@override@JsonKey() List<TotalesPeriodo> get semanas {
  if (_semanas is EqualUnmodifiableListView) return _semanas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_semanas);
}

/// Periodos mensuales, del actual al más antiguo.
 final  List<TotalesPeriodo> _meses;
/// Periodos mensuales, del actual al más antiguo.
@override@JsonKey() List<TotalesPeriodo> get meses {
  if (_meses is EqualUnmodifiableListView) return _meses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meses);
}

/// No hay ninguna sesión (RF-9).
@override@JsonKey() final  bool sinSesiones;
/// El `now()` de la última carga, para titular los periodos.
@override final  DateTime? hoy;

/// Create a copy of EvolutionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EvolutionStateCopyWith<_EvolutionState> get copyWith => __$EvolutionStateCopyWithImpl<_EvolutionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EvolutionState&&(identical(other.status, status) || other.status == status)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&const DeepCollectionEquality().equals(other.semanas, _semanas)&&const DeepCollectionEquality().equals(other.meses, _meses)&&(identical(other.sinSesiones, sinSesiones) || other.sinSesiones == sinSesiones)&&(identical(other.hoy, hoy) || other.hoy == hoy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,tipo,const DeepCollectionEquality().hash(_semanas),const DeepCollectionEquality().hash(_meses),sinSesiones,hoy);
}

@override
String toString() {
    return 'EvolutionState(status: $status, tipo: $tipo, semanas: $semanas, meses: $meses, sinSesiones: $sinSesiones, hoy: $hoy)';
}


}

/// @nodoc
abstract mixin class _$EvolutionStateCopyWith<$Res> implements $EvolutionStateCopyWith<$Res> {
  factory _$EvolutionStateCopyWith(_EvolutionState value, $Res Function(_EvolutionState) _then) = __$EvolutionStateCopyWithImpl;
@override @useResult
$Res call({
 EvolutionStatus status, TipoPeriodo tipo, List<TotalesPeriodo> semanas, List<TotalesPeriodo> meses, bool sinSesiones, DateTime? hoy
});




}
/// @nodoc
class __$EvolutionStateCopyWithImpl<$Res>
    implements _$EvolutionStateCopyWith<$Res> {
  __$EvolutionStateCopyWithImpl(this._self, this._then);

  final _EvolutionState _self;
  final $Res Function(_EvolutionState) _then;

/// Create a copy of EvolutionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? tipo = null,Object? semanas = null,Object? meses = null,Object? sinSesiones = null,Object? hoy = freezed,}) {
  return _then(_EvolutionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EvolutionStatus,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoPeriodo,semanas: null == semanas ? _self._semanas : semanas // ignore: cast_nullable_to_non_nullable
as List<TotalesPeriodo>,meses: null == meses ? _self._meses : meses // ignore: cast_nullable_to_non_nullable
as List<TotalesPeriodo>,sinSesiones: null == sinSesiones ? _self.sinSesiones : sinSesiones // ignore: cast_nullable_to_non_nullable
as bool,hoy: freezed == hoy ? _self.hoy : hoy // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
