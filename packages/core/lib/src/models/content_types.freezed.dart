// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
Item _$ItemFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'fact':
          return ItemFact.fromJson(
            json
          );
                case 'term':
          return ItemTerm.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'Item',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$Item {

 List<String> get aliases;
/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemCopyWith<Item> get copyWith => _$ItemCopyWithImpl<Item>(this as Item, _$identity);

  /// Serializes this Item to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Item;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Item&&const DeepCollectionEquality().equals(other.aliases, _this.aliases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Item;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.aliases));
}

@override
String toString() {
  final _this = this as Item;
  return 'Item(aliases: ${_this.aliases})';
}


}

/// @nodoc
abstract mixin class $ItemCopyWith<$Res>  {
  factory $ItemCopyWith(Item value, $Res Function(Item) _then) = _$ItemCopyWithImpl;
@useResult
$Res call({
 List<String> aliases
});




}
/// @nodoc
class _$ItemCopyWithImpl<$Res>
    implements $ItemCopyWith<$Res> {
  _$ItemCopyWithImpl(this._self, this._then);

  final Item _self;
  final $Res Function(Item) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? aliases = null,}) {
  return _then(_self.copyWith(
aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Item].
extension ItemPatterns on Item {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ItemFact value)?  fact,TResult Function( ItemTerm value)?  term,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ItemFact() when fact != null:
return fact(_that);case ItemTerm() when term != null:
return term(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ItemFact value)  fact,required TResult Function( ItemTerm value)  term,}){
final _that = this;
switch (_that) {
case ItemFact():
return fact(_that);case ItemTerm():
return term(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ItemFact value)?  fact,TResult? Function( ItemTerm value)?  term,}){
final _that = this;
switch (_that) {
case ItemFact() when fact != null:
return fact(_that);case ItemTerm() when term != null:
return term(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String statement,  String? prompt,  List<String> aliases)?  fact,TResult Function( String word,  String definition,  List<String> aliases)?  term,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ItemFact() when fact != null:
return fact(_that.statement,_that.prompt,_that.aliases);case ItemTerm() when term != null:
return term(_that.word,_that.definition,_that.aliases);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String statement,  String? prompt,  List<String> aliases)  fact,required TResult Function( String word,  String definition,  List<String> aliases)  term,}) {final _that = this;
switch (_that) {
case ItemFact():
return fact(_that.statement,_that.prompt,_that.aliases);case ItemTerm():
return term(_that.word,_that.definition,_that.aliases);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String statement,  String? prompt,  List<String> aliases)?  fact,TResult? Function( String word,  String definition,  List<String> aliases)?  term,}) {final _that = this;
switch (_that) {
case ItemFact() when fact != null:
return fact(_that.statement,_that.prompt,_that.aliases);case ItemTerm() when term != null:
return term(_that.word,_that.definition,_that.aliases);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class ItemFact extends Item {
  const ItemFact({required this.statement, this.prompt,  List<String> aliases = const [],  String? $type}): _aliases = aliases,$type = $type ?? 'fact',super._();
  factory ItemFact.fromJson(Map<String, dynamic> json) => _$ItemFactFromJson(json);

 final  String statement;
 final  String? prompt;
 final  List<String> _aliases;
@override@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemFactCopyWith<ItemFact> get copyWith => _$ItemFactCopyWithImpl<ItemFact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemFactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemFact&&(identical(other.statement, statement) || other.statement == statement)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.aliases, _aliases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,statement,prompt,const DeepCollectionEquality().hash(_aliases));
}

@override
String toString() {
    return 'Item.fact(statement: $statement, prompt: $prompt, aliases: $aliases)';
}


}

/// @nodoc
abstract mixin class $ItemFactCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory $ItemFactCopyWith(ItemFact value, $Res Function(ItemFact) _then) = _$ItemFactCopyWithImpl;
@override @useResult
$Res call({
 String statement, String? prompt, List<String> aliases
});




}
/// @nodoc
class _$ItemFactCopyWithImpl<$Res>
    implements $ItemFactCopyWith<$Res> {
  _$ItemFactCopyWithImpl(this._self, this._then);

  final ItemFact _self;
  final $Res Function(ItemFact) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? statement = null,Object? prompt = freezed,Object? aliases = null,}) {
  return _then(ItemFact(
statement: null == statement ? _self.statement : statement // ignore: cast_nullable_to_non_nullable
as String,prompt: freezed == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String?,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ItemTerm extends Item {
  const ItemTerm({required this.word, required this.definition,  List<String> aliases = const [],  String? $type}): _aliases = aliases,$type = $type ?? 'term',super._();
  factory ItemTerm.fromJson(Map<String, dynamic> json) => _$ItemTermFromJson(json);

 final  String word;
 final  String definition;
 final  List<String> _aliases;
@override@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemTermCopyWith<ItemTerm> get copyWith => _$ItemTermCopyWithImpl<ItemTerm>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemTermToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemTerm&&(identical(other.word, word) || other.word == word)&&(identical(other.definition, definition) || other.definition == definition)&&const DeepCollectionEquality().equals(other.aliases, _aliases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,word,definition,const DeepCollectionEquality().hash(_aliases));
}

@override
String toString() {
    return 'Item.term(word: $word, definition: $definition, aliases: $aliases)';
}


}

/// @nodoc
abstract mixin class $ItemTermCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory $ItemTermCopyWith(ItemTerm value, $Res Function(ItemTerm) _then) = _$ItemTermCopyWithImpl;
@override @useResult
$Res call({
 String word, String definition, List<String> aliases
});




}
/// @nodoc
class _$ItemTermCopyWithImpl<$Res>
    implements $ItemTermCopyWith<$Res> {
  _$ItemTermCopyWithImpl(this._self, this._then);

  final ItemTerm _self;
  final $Res Function(ItemTerm) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? word = null,Object? definition = null,Object? aliases = null,}) {
  return _then(ItemTerm(
word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

Task _$TaskFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'singleChoice':
          return TaskSingleChoice.fromJson(
            json
          );
                case 'trueFalse':
          return TaskTrueFalse.fromJson(
            json
          );
                case 'flashcard':
          return TaskFlashcard.fromJson(
            json
          );
                case 'matching':
          return TaskMatching.fromJson(
            json
          );
                case 'fillBlank':
          return TaskFillBlank.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'Task',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$Task {



  /// Serializes this Task to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Task);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Task()';
}


}

/// @nodoc
class $TaskCopyWith<$Res>  {
$TaskCopyWith(Task _, $Res Function(Task) __);
}


/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TaskSingleChoice value)?  singleChoice,TResult Function( TaskTrueFalse value)?  trueFalse,TResult Function( TaskFlashcard value)?  flashcard,TResult Function( TaskMatching value)?  matching,TResult Function( TaskFillBlank value)?  fillBlank,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TaskSingleChoice() when singleChoice != null:
return singleChoice(_that);case TaskTrueFalse() when trueFalse != null:
return trueFalse(_that);case TaskFlashcard() when flashcard != null:
return flashcard(_that);case TaskMatching() when matching != null:
return matching(_that);case TaskFillBlank() when fillBlank != null:
return fillBlank(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TaskSingleChoice value)  singleChoice,required TResult Function( TaskTrueFalse value)  trueFalse,required TResult Function( TaskFlashcard value)  flashcard,required TResult Function( TaskMatching value)  matching,required TResult Function( TaskFillBlank value)  fillBlank,}){
final _that = this;
switch (_that) {
case TaskSingleChoice():
return singleChoice(_that);case TaskTrueFalse():
return trueFalse(_that);case TaskFlashcard():
return flashcard(_that);case TaskMatching():
return matching(_that);case TaskFillBlank():
return fillBlank(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TaskSingleChoice value)?  singleChoice,TResult? Function( TaskTrueFalse value)?  trueFalse,TResult? Function( TaskFlashcard value)?  flashcard,TResult? Function( TaskMatching value)?  matching,TResult? Function( TaskFillBlank value)?  fillBlank,}){
final _that = this;
switch (_that) {
case TaskSingleChoice() when singleChoice != null:
return singleChoice(_that);case TaskTrueFalse() when trueFalse != null:
return trueFalse(_that);case TaskFlashcard() when flashcard != null:
return flashcard(_that);case TaskMatching() when matching != null:
return matching(_that);case TaskFillBlank() when fillBlank != null:
return fillBlank(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String prompt,  List<String> options,  int correct_index)?  singleChoice,TResult Function( String statement,  bool is_true,  String? explanation)?  trueFalse,TResult Function( String front,  String back,  List<String> aliases)?  flashcard,TResult Function( String prompt,  Map<String, String> pairs,  List<String> distractors)?  matching,TResult Function( String text,  String blank_word,  List<String> aliases,  String? hint)?  fillBlank,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TaskSingleChoice() when singleChoice != null:
return singleChoice(_that.prompt,_that.options,_that.correct_index);case TaskTrueFalse() when trueFalse != null:
return trueFalse(_that.statement,_that.is_true,_that.explanation);case TaskFlashcard() when flashcard != null:
return flashcard(_that.front,_that.back,_that.aliases);case TaskMatching() when matching != null:
return matching(_that.prompt,_that.pairs,_that.distractors);case TaskFillBlank() when fillBlank != null:
return fillBlank(_that.text,_that.blank_word,_that.aliases,_that.hint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String prompt,  List<String> options,  int correct_index)  singleChoice,required TResult Function( String statement,  bool is_true,  String? explanation)  trueFalse,required TResult Function( String front,  String back,  List<String> aliases)  flashcard,required TResult Function( String prompt,  Map<String, String> pairs,  List<String> distractors)  matching,required TResult Function( String text,  String blank_word,  List<String> aliases,  String? hint)  fillBlank,}) {final _that = this;
switch (_that) {
case TaskSingleChoice():
return singleChoice(_that.prompt,_that.options,_that.correct_index);case TaskTrueFalse():
return trueFalse(_that.statement,_that.is_true,_that.explanation);case TaskFlashcard():
return flashcard(_that.front,_that.back,_that.aliases);case TaskMatching():
return matching(_that.prompt,_that.pairs,_that.distractors);case TaskFillBlank():
return fillBlank(_that.text,_that.blank_word,_that.aliases,_that.hint);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String prompt,  List<String> options,  int correct_index)?  singleChoice,TResult? Function( String statement,  bool is_true,  String? explanation)?  trueFalse,TResult? Function( String front,  String back,  List<String> aliases)?  flashcard,TResult? Function( String prompt,  Map<String, String> pairs,  List<String> distractors)?  matching,TResult? Function( String text,  String blank_word,  List<String> aliases,  String? hint)?  fillBlank,}) {final _that = this;
switch (_that) {
case TaskSingleChoice() when singleChoice != null:
return singleChoice(_that.prompt,_that.options,_that.correct_index);case TaskTrueFalse() when trueFalse != null:
return trueFalse(_that.statement,_that.is_true,_that.explanation);case TaskFlashcard() when flashcard != null:
return flashcard(_that.front,_that.back,_that.aliases);case TaskMatching() when matching != null:
return matching(_that.prompt,_that.pairs,_that.distractors);case TaskFillBlank() when fillBlank != null:
return fillBlank(_that.text,_that.blank_word,_that.aliases,_that.hint);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class TaskSingleChoice extends Task {
  const TaskSingleChoice({required this.prompt, required  List<String> options, required this.correct_index,  String? $type}): _options = options,$type = $type ?? 'singleChoice',super._();
  factory TaskSingleChoice.fromJson(Map<String, dynamic> json) => _$TaskSingleChoiceFromJson(json);

 final  String prompt;
 final  List<String> _options;
 List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

 final  int correct_index;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskSingleChoiceCopyWith<TaskSingleChoice> get copyWith => _$TaskSingleChoiceCopyWithImpl<TaskSingleChoice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskSingleChoiceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskSingleChoice&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.correct_index, correct_index) || other.correct_index == correct_index));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,prompt,const DeepCollectionEquality().hash(_options),correct_index);
}

@override
String toString() {
    return 'Task.singleChoice(prompt: $prompt, options: $options, correct_index: $correct_index)';
}


}

/// @nodoc
abstract mixin class $TaskSingleChoiceCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory $TaskSingleChoiceCopyWith(TaskSingleChoice value, $Res Function(TaskSingleChoice) _then) = _$TaskSingleChoiceCopyWithImpl;
@useResult
$Res call({
 String prompt, List<String> options, int correct_index
});




}
/// @nodoc
class _$TaskSingleChoiceCopyWithImpl<$Res>
    implements $TaskSingleChoiceCopyWith<$Res> {
  _$TaskSingleChoiceCopyWithImpl(this._self, this._then);

  final TaskSingleChoice _self;
  final $Res Function(TaskSingleChoice) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? options = null,Object? correct_index = null,}) {
  return _then(TaskSingleChoice(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correct_index: null == correct_index ? _self.correct_index : correct_index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TaskTrueFalse extends Task {
  const TaskTrueFalse({required this.statement, required this.is_true, this.explanation,  String? $type}): $type = $type ?? 'trueFalse',super._();
  factory TaskTrueFalse.fromJson(Map<String, dynamic> json) => _$TaskTrueFalseFromJson(json);

 final  String statement;
 final  bool is_true;
 final  String? explanation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskTrueFalseCopyWith<TaskTrueFalse> get copyWith => _$TaskTrueFalseCopyWithImpl<TaskTrueFalse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskTrueFalseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskTrueFalse&&(identical(other.statement, statement) || other.statement == statement)&&(identical(other.is_true, is_true) || other.is_true == is_true)&&(identical(other.explanation, explanation) || other.explanation == explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,statement,is_true,explanation);
}

@override
String toString() {
    return 'Task.trueFalse(statement: $statement, is_true: $is_true, explanation: $explanation)';
}


}

/// @nodoc
abstract mixin class $TaskTrueFalseCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory $TaskTrueFalseCopyWith(TaskTrueFalse value, $Res Function(TaskTrueFalse) _then) = _$TaskTrueFalseCopyWithImpl;
@useResult
$Res call({
 String statement, bool is_true, String? explanation
});




}
/// @nodoc
class _$TaskTrueFalseCopyWithImpl<$Res>
    implements $TaskTrueFalseCopyWith<$Res> {
  _$TaskTrueFalseCopyWithImpl(this._self, this._then);

  final TaskTrueFalse _self;
  final $Res Function(TaskTrueFalse) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? statement = null,Object? is_true = null,Object? explanation = freezed,}) {
  return _then(TaskTrueFalse(
statement: null == statement ? _self.statement : statement // ignore: cast_nullable_to_non_nullable
as String,is_true: null == is_true ? _self.is_true : is_true // ignore: cast_nullable_to_non_nullable
as bool,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TaskFlashcard extends Task {
  const TaskFlashcard({required this.front, required this.back,  List<String> aliases = const [],  String? $type}): _aliases = aliases,$type = $type ?? 'flashcard',super._();
  factory TaskFlashcard.fromJson(Map<String, dynamic> json) => _$TaskFlashcardFromJson(json);

 final  String front;
 final  String back;
 final  List<String> _aliases;
@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskFlashcardCopyWith<TaskFlashcard> get copyWith => _$TaskFlashcardCopyWithImpl<TaskFlashcard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskFlashcardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskFlashcard&&(identical(other.front, front) || other.front == front)&&(identical(other.back, back) || other.back == back)&&const DeepCollectionEquality().equals(other.aliases, _aliases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,front,back,const DeepCollectionEquality().hash(_aliases));
}

@override
String toString() {
    return 'Task.flashcard(front: $front, back: $back, aliases: $aliases)';
}


}

/// @nodoc
abstract mixin class $TaskFlashcardCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory $TaskFlashcardCopyWith(TaskFlashcard value, $Res Function(TaskFlashcard) _then) = _$TaskFlashcardCopyWithImpl;
@useResult
$Res call({
 String front, String back, List<String> aliases
});




}
/// @nodoc
class _$TaskFlashcardCopyWithImpl<$Res>
    implements $TaskFlashcardCopyWith<$Res> {
  _$TaskFlashcardCopyWithImpl(this._self, this._then);

  final TaskFlashcard _self;
  final $Res Function(TaskFlashcard) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? front = null,Object? back = null,Object? aliases = null,}) {
  return _then(TaskFlashcard(
front: null == front ? _self.front : front // ignore: cast_nullable_to_non_nullable
as String,back: null == back ? _self.back : back // ignore: cast_nullable_to_non_nullable
as String,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TaskMatching extends Task {
  const TaskMatching({required this.prompt, required  Map<String, String> pairs,  List<String> distractors = const [],  String? $type}): _pairs = pairs,_distractors = distractors,$type = $type ?? 'matching',super._();
  factory TaskMatching.fromJson(Map<String, dynamic> json) => _$TaskMatchingFromJson(json);

 final  String prompt;
 final  Map<String, String> _pairs;
 Map<String, String> get pairs {
  if (_pairs is EqualUnmodifiableMapView) return _pairs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pairs);
}

 final  List<String> _distractors;
@JsonKey() List<String> get distractors {
  if (_distractors is EqualUnmodifiableListView) return _distractors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_distractors);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskMatchingCopyWith<TaskMatching> get copyWith => _$TaskMatchingCopyWithImpl<TaskMatching>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskMatchingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskMatching&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.pairs, _pairs)&&const DeepCollectionEquality().equals(other.distractors, _distractors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,prompt,const DeepCollectionEquality().hash(_pairs),const DeepCollectionEquality().hash(_distractors));
}

@override
String toString() {
    return 'Task.matching(prompt: $prompt, pairs: $pairs, distractors: $distractors)';
}


}

/// @nodoc
abstract mixin class $TaskMatchingCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory $TaskMatchingCopyWith(TaskMatching value, $Res Function(TaskMatching) _then) = _$TaskMatchingCopyWithImpl;
@useResult
$Res call({
 String prompt, Map<String, String> pairs, List<String> distractors
});




}
/// @nodoc
class _$TaskMatchingCopyWithImpl<$Res>
    implements $TaskMatchingCopyWith<$Res> {
  _$TaskMatchingCopyWithImpl(this._self, this._then);

  final TaskMatching _self;
  final $Res Function(TaskMatching) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? pairs = null,Object? distractors = null,}) {
  return _then(TaskMatching(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,pairs: null == pairs ? _self._pairs : pairs // ignore: cast_nullable_to_non_nullable
as Map<String, String>,distractors: null == distractors ? _self._distractors : distractors // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TaskFillBlank extends Task {
  const TaskFillBlank({required this.text, required this.blank_word,  List<String> aliases = const [], this.hint,  String? $type}): _aliases = aliases,$type = $type ?? 'fillBlank',super._();
  factory TaskFillBlank.fromJson(Map<String, dynamic> json) => _$TaskFillBlankFromJson(json);

 final  String text;
 final  String blank_word;
 final  List<String> _aliases;
@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}

 final  String? hint;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskFillBlankCopyWith<TaskFillBlank> get copyWith => _$TaskFillBlankCopyWithImpl<TaskFillBlank>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskFillBlankToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskFillBlank&&(identical(other.text, text) || other.text == text)&&(identical(other.blank_word, blank_word) || other.blank_word == blank_word)&&const DeepCollectionEquality().equals(other.aliases, _aliases)&&(identical(other.hint, hint) || other.hint == hint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text,blank_word,const DeepCollectionEquality().hash(_aliases),hint);
}

@override
String toString() {
    return 'Task.fillBlank(text: $text, blank_word: $blank_word, aliases: $aliases, hint: $hint)';
}


}

/// @nodoc
abstract mixin class $TaskFillBlankCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory $TaskFillBlankCopyWith(TaskFillBlank value, $Res Function(TaskFillBlank) _then) = _$TaskFillBlankCopyWithImpl;
@useResult
$Res call({
 String text, String blank_word, List<String> aliases, String? hint
});




}
/// @nodoc
class _$TaskFillBlankCopyWithImpl<$Res>
    implements $TaskFillBlankCopyWith<$Res> {
  _$TaskFillBlankCopyWithImpl(this._self, this._then);

  final TaskFillBlank _self;
  final $Res Function(TaskFillBlank) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,Object? blank_word = null,Object? aliases = null,Object? hint = freezed,}) {
  return _then(TaskFillBlank(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,blank_word: null == blank_word ? _self.blank_word : blank_word // ignore: cast_nullable_to_non_nullable
as String,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
