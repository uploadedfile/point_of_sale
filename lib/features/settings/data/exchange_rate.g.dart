// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_rate.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetExchangeRateCollection on Isar {
  IsarCollection<ExchangeRate> get exchangeRates => this.collection();
}

const ExchangeRateSchema = CollectionSchema(
  name: r'ExchangeRate',
  id: 2471902153154867119,
  properties: {
    r'active': PropertySchema(id: 0, name: r'active', type: IsarType.bool),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'cupPerUsdMinor': PropertySchema(
      id: 2,
      name: r'cupPerUsdMinor',
      type: IsarType.long,
    ),
    r'effectiveAt': PropertySchema(
      id: 3,
      name: r'effectiveAt',
      type: IsarType.dateTime,
    ),
    r'source': PropertySchema(id: 4, name: r'source', type: IsarType.string),
  },

  estimateSize: _exchangeRateEstimateSize,
  serialize: _exchangeRateSerialize,
  deserialize: _exchangeRateDeserialize,
  deserializeProp: _exchangeRateDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _exchangeRateGetId,
  getLinks: _exchangeRateGetLinks,
  attach: _exchangeRateAttach,
  version: '3.4.1',
);

int _exchangeRateEstimateSize(
  ExchangeRate object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.source.length * 3;
  return bytesCount;
}

void _exchangeRateSerialize(
  ExchangeRate object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.active);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeLong(offsets[2], object.cupPerUsdMinor);
  writer.writeDateTime(offsets[3], object.effectiveAt);
  writer.writeString(offsets[4], object.source);
}

ExchangeRate _exchangeRateDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ExchangeRate();
  object.active = reader.readBool(offsets[0]);
  object.createdAt = reader.readDateTime(offsets[1]);
  object.cupPerUsdMinor = reader.readLong(offsets[2]);
  object.effectiveAt = reader.readDateTime(offsets[3]);
  object.id = id;
  object.source = reader.readString(offsets[4]);
  return object;
}

P _exchangeRateDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _exchangeRateGetId(ExchangeRate object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _exchangeRateGetLinks(ExchangeRate object) {
  return [];
}

void _exchangeRateAttach(
  IsarCollection<dynamic> col,
  Id id,
  ExchangeRate object,
) {
  object.id = id;
}

extension ExchangeRateQueryWhereSort
    on QueryBuilder<ExchangeRate, ExchangeRate, QWhere> {
  QueryBuilder<ExchangeRate, ExchangeRate, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ExchangeRateQueryWhere
    on QueryBuilder<ExchangeRate, ExchangeRate, QWhereClause> {
  QueryBuilder<ExchangeRate, ExchangeRate, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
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

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterWhereClause> idBetween(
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
}

extension ExchangeRateQueryFilter
    on QueryBuilder<ExchangeRate, ExchangeRate, QFilterCondition> {
  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> activeEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'active', value: value),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  createdAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  createdAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  cupPerUsdMinorEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cupPerUsdMinor', value: value),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  cupPerUsdMinorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cupPerUsdMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  cupPerUsdMinorLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cupPerUsdMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  cupPerUsdMinorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cupPerUsdMinor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  effectiveAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'effectiveAt', value: value),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  effectiveAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'effectiveAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  effectiveAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'effectiveAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  effectiveAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'effectiveAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> idBetween(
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

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> sourceEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  sourceGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  sourceLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> sourceBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'source',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  sourceStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  sourceEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  sourceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition> sourceMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'source',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  sourceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'source', value: ''),
      );
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterFilterCondition>
  sourceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'source', value: ''),
      );
    });
  }
}

extension ExchangeRateQueryObject
    on QueryBuilder<ExchangeRate, ExchangeRate, QFilterCondition> {}

extension ExchangeRateQueryLinks
    on QueryBuilder<ExchangeRate, ExchangeRate, QFilterCondition> {}

extension ExchangeRateQuerySortBy
    on QueryBuilder<ExchangeRate, ExchangeRate, QSortBy> {
  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> sortByActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> sortByActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy>
  sortByCupPerUsdMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cupPerUsdMinor', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy>
  sortByCupPerUsdMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cupPerUsdMinor', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> sortByEffectiveAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'effectiveAt', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy>
  sortByEffectiveAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'effectiveAt', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> sortBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> sortBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }
}

extension ExchangeRateQuerySortThenBy
    on QueryBuilder<ExchangeRate, ExchangeRate, QSortThenBy> {
  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenByActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenByActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy>
  thenByCupPerUsdMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cupPerUsdMinor', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy>
  thenByCupPerUsdMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cupPerUsdMinor', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenByEffectiveAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'effectiveAt', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy>
  thenByEffectiveAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'effectiveAt', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QAfterSortBy> thenBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }
}

extension ExchangeRateQueryWhereDistinct
    on QueryBuilder<ExchangeRate, ExchangeRate, QDistinct> {
  QueryBuilder<ExchangeRate, ExchangeRate, QDistinct> distinctByActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'active');
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QDistinct>
  distinctByCupPerUsdMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cupPerUsdMinor');
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QDistinct> distinctByEffectiveAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'effectiveAt');
    });
  }

  QueryBuilder<ExchangeRate, ExchangeRate, QDistinct> distinctBySource({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'source', caseSensitive: caseSensitive);
    });
  }
}

extension ExchangeRateQueryProperty
    on QueryBuilder<ExchangeRate, ExchangeRate, QQueryProperty> {
  QueryBuilder<ExchangeRate, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ExchangeRate, bool, QQueryOperations> activeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'active');
    });
  }

  QueryBuilder<ExchangeRate, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<ExchangeRate, int, QQueryOperations> cupPerUsdMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cupPerUsdMinor');
    });
  }

  QueryBuilder<ExchangeRate, DateTime, QQueryOperations> effectiveAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'effectiveAt');
    });
  }

  QueryBuilder<ExchangeRate, String, QQueryOperations> sourceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'source');
    });
  }
}
