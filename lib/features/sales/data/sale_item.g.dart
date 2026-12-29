// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_item.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetSaleItemCollection on Isar {
  IsarCollection<SaleItem> get saleItems => this.collection();
}

const SaleItemSchema = CollectionSchema(
  name: r'SaleItem',
  id: 8503636501889557541,
  properties: {
    r'costAmountMinor': PropertySchema(
      id: 0,
      name: r'costAmountMinor',
      type: IsarType.long,
    ),
    r'lotId': PropertySchema(id: 1, name: r'lotId', type: IsarType.long),
    r'measureUnit': PropertySchema(
      id: 2,
      name: r'measureUnit',
      type: IsarType.long,
    ),
    r'productId': PropertySchema(
      id: 3,
      name: r'productId',
      type: IsarType.long,
    ),
    r'productNameSnapshot': PropertySchema(
      id: 4,
      name: r'productNameSnapshot',
      type: IsarType.string,
    ),
    r'quantityMinor': PropertySchema(
      id: 5,
      name: r'quantityMinor',
      type: IsarType.long,
    ),
    r'saleId': PropertySchema(id: 6, name: r'saleId', type: IsarType.long),
    r'subtotalMinor': PropertySchema(
      id: 7,
      name: r'subtotalMinor',
      type: IsarType.long,
    ),
    r'unitPriceMinor': PropertySchema(
      id: 8,
      name: r'unitPriceMinor',
      type: IsarType.long,
    ),
  },

  estimateSize: _saleItemEstimateSize,
  serialize: _saleItemSerialize,
  deserialize: _saleItemDeserialize,
  deserializeProp: _saleItemDeserializeProp,
  idName: r'id',
  indexes: {
    r'saleId': IndexSchema(
      id: -4056742760800787207,
      name: r'saleId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'saleId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'productId': IndexSchema(
      id: 5580769080710688203,
      name: r'productId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'productId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _saleItemGetId,
  getLinks: _saleItemGetLinks,
  attach: _saleItemAttach,
  version: '3.4.1',
);

int _saleItemEstimateSize(
  SaleItem object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.productNameSnapshot.length * 3;
  return bytesCount;
}

void _saleItemSerialize(
  SaleItem object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.costAmountMinor);
  writer.writeLong(offsets[1], object.lotId);
  writer.writeLong(offsets[2], object.measureUnit);
  writer.writeLong(offsets[3], object.productId);
  writer.writeString(offsets[4], object.productNameSnapshot);
  writer.writeLong(offsets[5], object.quantityMinor);
  writer.writeLong(offsets[6], object.saleId);
  writer.writeLong(offsets[7], object.subtotalMinor);
  writer.writeLong(offsets[8], object.unitPriceMinor);
}

SaleItem _saleItemDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SaleItem();
  object.costAmountMinor = reader.readLong(offsets[0]);
  object.id = id;
  object.lotId = reader.readLongOrNull(offsets[1]);
  object.measureUnit = reader.readLongOrNull(offsets[2]);
  object.productId = reader.readLong(offsets[3]);
  object.productNameSnapshot = reader.readString(offsets[4]);
  object.quantityMinor = reader.readLong(offsets[5]);
  object.saleId = reader.readLong(offsets[6]);
  object.subtotalMinor = reader.readLong(offsets[7]);
  object.unitPriceMinor = reader.readLong(offsets[8]);
  return object;
}

P _saleItemDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _saleItemGetId(SaleItem object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _saleItemGetLinks(SaleItem object) {
  return [];
}

void _saleItemAttach(IsarCollection<dynamic> col, Id id, SaleItem object) {
  object.id = id;
}

extension SaleItemQueryWhereSort on QueryBuilder<SaleItem, SaleItem, QWhere> {
  QueryBuilder<SaleItem, SaleItem, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhere> anySaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'saleId'),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhere> anyProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'productId'),
      );
    });
  }
}

extension SaleItemQueryWhere on QueryBuilder<SaleItem, SaleItem, QWhereClause> {
  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> saleIdEqualTo(
    int saleId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'saleId', value: [saleId]),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> saleIdNotEqualTo(
    int saleId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'saleId',
                lower: [],
                upper: [saleId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'saleId',
                lower: [saleId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'saleId',
                lower: [saleId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'saleId',
                lower: [],
                upper: [saleId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> saleIdGreaterThan(
    int saleId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'saleId',
          lower: [saleId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> saleIdLessThan(
    int saleId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'saleId',
          lower: [],
          upper: [saleId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> saleIdBetween(
    int lowerSaleId,
    int upperSaleId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'saleId',
          lower: [lowerSaleId],
          includeLower: includeLower,
          upper: [upperSaleId],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> productIdEqualTo(
    int productId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'productId', value: [productId]),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> productIdNotEqualTo(
    int productId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'productId',
                lower: [],
                upper: [productId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'productId',
                lower: [productId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'productId',
                lower: [productId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'productId',
                lower: [],
                upper: [productId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> productIdGreaterThan(
    int productId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'productId',
          lower: [productId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> productIdLessThan(
    int productId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'productId',
          lower: [],
          upper: [productId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterWhereClause> productIdBetween(
    int lowerProductId,
    int upperProductId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'productId',
          lower: [lowerProductId],
          includeLower: includeLower,
          upper: [upperProductId],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SaleItemQueryFilter
    on QueryBuilder<SaleItem, SaleItem, QFilterCondition> {
  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  costAmountMinorEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'costAmountMinor', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  costAmountMinorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'costAmountMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  costAmountMinorLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'costAmountMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  costAmountMinorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'costAmountMinor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> lotIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lotId'),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> lotIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lotId'),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> lotIdEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lotId', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> lotIdGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lotId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> lotIdLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lotId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> lotIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lotId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> measureUnitIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'measureUnit'),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  measureUnitIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'measureUnit'),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> measureUnitEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'measureUnit', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  measureUnitGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'measureUnit',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> measureUnitLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'measureUnit',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> measureUnitBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'measureUnit',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> productIdEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'productId', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> productIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'productId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> productIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'productId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> productIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'productId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'productNameSnapshot',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'productNameSnapshot',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'productNameSnapshot',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'productNameSnapshot',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'productNameSnapshot',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'productNameSnapshot',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'productNameSnapshot',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'productNameSnapshot',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'productNameSnapshot', value: ''),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  productNameSnapshotIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'productNameSnapshot',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> quantityMinorEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'quantityMinor', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  quantityMinorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'quantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> quantityMinorLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'quantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> quantityMinorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'quantityMinor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> saleIdEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'saleId', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> saleIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'saleId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> saleIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'saleId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> saleIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'saleId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> subtotalMinorEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'subtotalMinor', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  subtotalMinorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'subtotalMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> subtotalMinorLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'subtotalMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> subtotalMinorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'subtotalMinor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> unitPriceMinorEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'unitPriceMinor', value: value),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  unitPriceMinorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'unitPriceMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition>
  unitPriceMinorLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'unitPriceMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterFilterCondition> unitPriceMinorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'unitPriceMinor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SaleItemQueryObject
    on QueryBuilder<SaleItem, SaleItem, QFilterCondition> {}

extension SaleItemQueryLinks
    on QueryBuilder<SaleItem, SaleItem, QFilterCondition> {}

extension SaleItemQuerySortBy on QueryBuilder<SaleItem, SaleItem, QSortBy> {
  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByCostAmountMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByCostAmountMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByLotId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lotId', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByLotIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lotId', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByMeasureUnit() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'measureUnit', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByMeasureUnitDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'measureUnit', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByProductNameSnapshot() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productNameSnapshot', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy>
  sortByProductNameSnapshotDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productNameSnapshot', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByQuantityMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityMinor', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortBySaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleId', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortBySaleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleId', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortBySubtotalMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtotalMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortBySubtotalMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtotalMinor', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByUnitPriceMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitPriceMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> sortByUnitPriceMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitPriceMinor', Sort.desc);
    });
  }
}

extension SaleItemQuerySortThenBy
    on QueryBuilder<SaleItem, SaleItem, QSortThenBy> {
  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByCostAmountMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByCostAmountMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByLotId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lotId', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByLotIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lotId', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByMeasureUnit() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'measureUnit', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByMeasureUnitDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'measureUnit', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByProductNameSnapshot() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productNameSnapshot', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy>
  thenByProductNameSnapshotDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productNameSnapshot', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByQuantityMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityMinor', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenBySaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleId', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenBySaleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleId', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenBySubtotalMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtotalMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenBySubtotalMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtotalMinor', Sort.desc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByUnitPriceMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitPriceMinor', Sort.asc);
    });
  }

  QueryBuilder<SaleItem, SaleItem, QAfterSortBy> thenByUnitPriceMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitPriceMinor', Sort.desc);
    });
  }
}

extension SaleItemQueryWhereDistinct
    on QueryBuilder<SaleItem, SaleItem, QDistinct> {
  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctByCostAmountMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'costAmountMinor');
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctByLotId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lotId');
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctByMeasureUnit() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'measureUnit');
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'productId');
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctByProductNameSnapshot({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'productNameSnapshot',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctByQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantityMinor');
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctBySaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saleId');
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctBySubtotalMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'subtotalMinor');
    });
  }

  QueryBuilder<SaleItem, SaleItem, QDistinct> distinctByUnitPriceMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'unitPriceMinor');
    });
  }
}

extension SaleItemQueryProperty
    on QueryBuilder<SaleItem, SaleItem, QQueryProperty> {
  QueryBuilder<SaleItem, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SaleItem, int, QQueryOperations> costAmountMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'costAmountMinor');
    });
  }

  QueryBuilder<SaleItem, int?, QQueryOperations> lotIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lotId');
    });
  }

  QueryBuilder<SaleItem, int?, QQueryOperations> measureUnitProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'measureUnit');
    });
  }

  QueryBuilder<SaleItem, int, QQueryOperations> productIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productId');
    });
  }

  QueryBuilder<SaleItem, String, QQueryOperations>
  productNameSnapshotProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productNameSnapshot');
    });
  }

  QueryBuilder<SaleItem, int, QQueryOperations> quantityMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantityMinor');
    });
  }

  QueryBuilder<SaleItem, int, QQueryOperations> saleIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saleId');
    });
  }

  QueryBuilder<SaleItem, int, QQueryOperations> subtotalMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'subtotalMinor');
    });
  }

  QueryBuilder<SaleItem, int, QQueryOperations> unitPriceMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'unitPriceMinor');
    });
  }
}
