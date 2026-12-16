// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'totales_periodo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TotalesPeriodo {

/// Lunes (semana) o día 1 (mes), a las 00:00 locales.
 DateTime get inicio;/// Domingo o último día del mes, a las 00:00 locales.
 DateTime get fin;/// Kilómetros, suma sin redondear.
 double get distancia;/// Suma del tiempo de las sesiones.
 Duration get tiempo;/// Suma de las calorías.
 int get calorias;/// Número de sesiones.
 int get sesiones;/// Número de días (`dia`) distintos con sesión.
 int get dias;
/// Create a copy of TotalesPeriodo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TotalesPeriodoCopyWith<TotalesPeriodo> get copyWith => _$TotalesPeriodoCopyWithImpl<TotalesPeriodo>(this as TotalesPeriodo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TotalesPeriodo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TotalesPeriodo&&(identical(other.inicio, _this.inicio) || other.inicio == _this.inicio)&&(identical(other.fin, _this.fin) || other.fin == _this.fin)&&(identical(other.distancia, _this.distancia) || other.distancia == _this.distancia)&&(identical(other.tiempo, _this.tiempo) || other.tiempo == _this.tiempo)&&(identical(other.calorias, _this.calorias) || other.calorias == _this.calorias)&&(identical(other.sesiones, _this.sesiones) || other.sesiones == _this.sesiones)&&(identical(other.dias, _this.dias) || other.dias == _this.dias));
}


@override
int get hashCode {
  final _this = this as TotalesPeriodo;
  return Object.hash(runtimeType,_this.inicio,_this.fin,_this.distancia,_this.tiempo,_this.calorias,_this.sesiones,_this.dias);
}

@override
String toString() {
  final _this = this as TotalesPeriodo;
  return 'TotalesPeriodo(inicio: ${_this.inicio}, fin: ${_this.fin}, distancia: ${_this.distancia}, tiempo: ${_this.tiempo}, calorias: ${_this.calorias}, sesiones: ${_this.sesiones}, dias: ${_this.dias})';
}


}

/// @nodoc
abstract mixin class $TotalesPeriodoCopyWith<$Res>  {
  factory $TotalesPeriodoCopyWith(TotalesPeriodo value, $Res Function(TotalesPeriodo) _then) = _$TotalesPeriodoCopyWithImpl;
@useResult
$Res call({
 DateTime inicio, DateTime fin, double distancia, Duration tiempo, int calorias, int sesiones, int dias
});




}
/// @nodoc
class _$TotalesPeriodoCopyWithImpl<$Res>
    implements $TotalesPeriodoCopyWith<$Res> {
  _$TotalesPeriodoCopyWithImpl(this._self, this._then);

  final TotalesPeriodo _self;
  final $Res Function(TotalesPeriodo) _then;

/// Create a copy of TotalesPeriodo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inicio = null,Object? fin = null,Object? distancia = null,Object? tiempo = null,Object? calorias = null,Object? sesiones = null,Object? dias = null,}) {
  return _then(TotalesPeriodo(
inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,distancia: null == distancia ? _self.distancia : distancia // ignore: cast_nullable_to_non_nullable
as double,tiempo: null == tiempo ? _self.tiempo : tiempo // ignore: cast_nullable_to_non_nullable
as Duration,calorias: null == calorias ? _self.calorias : calorias // ignore: cast_nullable_to_non_nullable
as int,sesiones: null == sesiones ? _self.sesiones : sesiones // ignore: cast_nullable_to_non_nullable
as int,dias: null == dias ? _self.dias : dias // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TotalesPeriodo].
extension TotalesPeriodoPatterns on TotalesPeriodo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TotalesPeriodo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TotalesPeriodo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TotalesPeriodo value)  $default,){
final _that = this;
switch (_that) {
case _TotalesPeriodo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TotalesPeriodo value)?  $default,){
final _that = this;
switch (_that) {
case _TotalesPeriodo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime inicio,  DateTime fin,  double distancia,  Duration tiempo,  int calorias,  int sesiones,  int dias)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TotalesPeriodo() when $default != null:
return $default(_that.inicio,_that.fin,_that.distancia,_that.tiempo,_that.calorias,_that.sesiones,_that.dias);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime inicio,  DateTime fin,  double distancia,  Duration tiempo,  int calorias,  int sesiones,  int dias)  $default,) {final _that = this;
switch (_that) {
case _TotalesPeriodo():
return $default(_that.inicio,_that.fin,_that.distancia,_that.tiempo,_that.calorias,_that.sesiones,_that.dias);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime inicio,  DateTime fin,  double distancia,  Duration tiempo,  int calorias,  int sesiones,  int dias)?  $default,) {final _that = this;
switch (_that) {
case _TotalesPeriodo() when $default != null:
return $default(_that.inicio,_that.fin,_that.distancia,_that.tiempo,_that.calorias,_that.sesiones,_that.dias);case _:
  return null;

}
}

}

/// @nodoc


class _TotalesPeriodo implements TotalesPeriodo {
  const _TotalesPeriodo({required this.inicio, required this.fin, required this.distancia, required this.tiempo, required this.calorias, required this.sesiones, required this.dias});
  

/// Lunes (semana) o día 1 (mes), a las 00:00 locales.
@override final  DateTime inicio;
/// Domingo o último día del mes, a las 00:00 locales.
@override final  DateTime fin;
/// Kilómetros, suma sin redondear.
@override final  double distancia;
/// Suma del tiempo de las sesiones.
@override final  Duration tiempo;
/// Suma de las calorías.
@override final  int calorias;
/// Número de sesiones.
@override final  int sesiones;
/// Número de días (`dia`) distintos con sesión.
@override final  int dias;

/// Create a copy of TotalesPeriodo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TotalesPeriodoCopyWith<_TotalesPeriodo> get copyWith => __$TotalesPeriodoCopyWithImpl<_TotalesPeriodo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TotalesPeriodo&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.distancia, distancia) || other.distancia == distancia)&&(identical(other.tiempo, tiempo) || other.tiempo == tiempo)&&(identical(other.calorias, calorias) || other.calorias == calorias)&&(identical(other.sesiones, sesiones) || other.sesiones == sesiones)&&(identical(other.dias, dias) || other.dias == dias));
}


@override
int get hashCode {
    return Object.hash(runtimeType,inicio,fin,distancia,tiempo,calorias,sesiones,dias);
}

@override
String toString() {
    return 'TotalesPeriodo(inicio: $inicio, fin: $fin, distancia: $distancia, tiempo: $tiempo, calorias: $calorias, sesiones: $sesiones, dias: $dias)';
}


}

/// @nodoc
abstract mixin class _$TotalesPeriodoCopyWith<$Res> implements $TotalesPeriodoCopyWith<$Res> {
  factory _$TotalesPeriodoCopyWith(_TotalesPeriodo value, $Res Function(_TotalesPeriodo) _then) = __$TotalesPeriodoCopyWithImpl;
@override @useResult
$Res call({
 DateTime inicio, DateTime fin, double distancia, Duration tiempo, int calorias, int sesiones, int dias
});




}
/// @nodoc
class __$TotalesPeriodoCopyWithImpl<$Res>
    implements _$TotalesPeriodoCopyWith<$Res> {
  __$TotalesPeriodoCopyWithImpl(this._self, this._then);

  final _TotalesPeriodo _self;
  final $Res Function(_TotalesPeriodo) _then;

/// Create a copy of TotalesPeriodo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inicio = null,Object? fin = null,Object? distancia = null,Object? tiempo = null,Object? calorias = null,Object? sesiones = null,Object? dias = null,}) {
  return _then(_TotalesPeriodo(
inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,distancia: null == distancia ? _self.distancia : distancia // ignore: cast_nullable_to_non_nullable
as double,tiempo: null == tiempo ? _self.tiempo : tiempo // ignore: cast_nullable_to_non_nullable
as Duration,calorias: null == calorias ? _self.calorias : calorias // ignore: cast_nullable_to_non_nullable
as int,sesiones: null == sesiones ? _self.sesiones : sesiones // ignore: cast_nullable_to_non_nullable
as int,dias: null == dias ? _self.dias : dias // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
