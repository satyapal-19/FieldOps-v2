//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:fieldops_api/src/model/import_staff_row_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_staff_dto.g.dart';

/// ImportStaffDto
///
/// Properties:
/// * [rows] - Up to 500 rows per request, in file order
@BuiltValue()
abstract class ImportStaffDto implements Built<ImportStaffDto, ImportStaffDtoBuilder> {
  /// Up to 500 rows per request, in file order
  @BuiltValueField(wireName: r'rows')
  BuiltList<ImportStaffRowDto> get rows;

  ImportStaffDto._();

  factory ImportStaffDto([void updates(ImportStaffDtoBuilder b)]) = _$ImportStaffDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportStaffDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportStaffDto> get serializer => _$ImportStaffDtoSerializer();
}

class _$ImportStaffDtoSerializer implements PrimitiveSerializer<ImportStaffDto> {
  @override
  final Iterable<Type> types = const [ImportStaffDto, _$ImportStaffDto];

  @override
  final String wireName = r'ImportStaffDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportStaffDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'rows';
    yield serializers.serialize(
      object.rows,
      specifiedType: const FullType(BuiltList, [FullType(ImportStaffRowDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportStaffDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportStaffDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'rows':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ImportStaffRowDto)]),
          ) as BuiltList<ImportStaffRowDto>;
          result.rows.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportStaffDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportStaffDtoBuilder();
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

