//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:fieldops_api/src/model/import_staff_row_result_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_staff_result_dto.g.dart';

/// ImportStaffResultDto
///
/// Properties:
/// * [created] 
/// * [existing] 
/// * [failed] 
/// * [results] - One entry per row, in row order
@BuiltValue()
abstract class ImportStaffResultDto implements Built<ImportStaffResultDto, ImportStaffResultDtoBuilder> {
  @BuiltValueField(wireName: r'created')
  num get created;

  @BuiltValueField(wireName: r'existing')
  num get existing;

  @BuiltValueField(wireName: r'failed')
  num get failed;

  /// One entry per row, in row order
  @BuiltValueField(wireName: r'results')
  BuiltList<ImportStaffRowResultDto> get results;

  ImportStaffResultDto._();

  factory ImportStaffResultDto([void updates(ImportStaffResultDtoBuilder b)]) = _$ImportStaffResultDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportStaffResultDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportStaffResultDto> get serializer => _$ImportStaffResultDtoSerializer();
}

class _$ImportStaffResultDtoSerializer implements PrimitiveSerializer<ImportStaffResultDto> {
  @override
  final Iterable<Type> types = const [ImportStaffResultDto, _$ImportStaffResultDto];

  @override
  final String wireName = r'ImportStaffResultDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportStaffResultDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'created';
    yield serializers.serialize(
      object.created,
      specifiedType: const FullType(num),
    );
    yield r'existing';
    yield serializers.serialize(
      object.existing,
      specifiedType: const FullType(num),
    );
    yield r'failed';
    yield serializers.serialize(
      object.failed,
      specifiedType: const FullType(num),
    );
    yield r'results';
    yield serializers.serialize(
      object.results,
      specifiedType: const FullType(BuiltList, [FullType(ImportStaffRowResultDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportStaffResultDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportStaffResultDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'created':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.created = valueDes;
          break;
        case r'existing':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.existing = valueDes;
          break;
        case r'failed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.failed = valueDes;
          break;
        case r'results':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ImportStaffRowResultDto)]),
          ) as BuiltList<ImportStaffRowResultDto>;
          result.results.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportStaffResultDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportStaffResultDtoBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

