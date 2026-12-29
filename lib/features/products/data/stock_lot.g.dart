// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_lot.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetStockLotCollection on Isar {
  IsarCollection<StockLot> get stockLots => this.collection();
}

const StockLotSchema = CollectionSchema(
  name: r'StockLot',
  id: 1460726826748235449,
  properties: {
    r'active': PropertySchema(id: 0, name: r'active', type: IsarType.bool),
    r'costAmountMinor': PropertySchema(
      id: 1,
      name: r'costAmountMinor',
      type: IsarType.long,
    ),
    r'currencyCode': PropertySchema(
      id: 2,
      name: r'currencyCode',
      type: IsarType.long,
    ),
    r'initialQuantityMinor': PropertySchema(
      id: 3,
      name: r'initialQuantityMinor',
      type: IsarType.long,
    ),
    r'productId': PropertySchema(
      id: 4,
      name: r'productId',
      type: IsarType.long,
    ),
    r'receivedAt': PropertySchema(
      id: 5,
      name: r'receivedAt',
      type: IsarType.dateTime,
    ),
    r'remainingQuantityMinor': PropertySchema(
      id: 6,
      name: r'remainingQuantityMinor',
      type: IsarType.long,
    ),
  },

  estimateSize: _stockLotEstimateSize,
  serialize: _stockLotSerialize,
  deserialize: _stockLotDeserialize,
  deserializeProp: _stockLotDeserializeProp,
  idName: r'id',
  indexes: {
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

  getId: _stockLotGetId,
  getLinks: _stockLotGetLinks,
  attach: _stockLotAttach,
  version: '3.4.1',
);

int _stockLotEstimateSize(
  StockLot object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _stockLotSerialize(
  StockLot object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.active);
  writer.writeLong(offsets[1], object.costAmountMinor);
  writer.writeLong(offsets[2], object.currencyCode);
  writer.writeLong(offsets[3], object.initialQuantityMinor);
  writer.writeLong(offsets[4], object.productId);
  writer.writeDateTime(offsets[5], object.receivedAt);
  writer.writeLong(offsets[6], object.remainingQuantityMinor);
}

StockLot _stockLotDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = StockLot();
  object.active = reader.readBool(offsets[0]);
  object.costAmountMinor = reader.readLong(offsets[1]);
  object.currencyCode = reader.readLong(offsets[2]);
  object.id = id;
  object.initialQuantityMinor = reader.readLong(offsets[3]);
  object.productId = reader.readLong(offsets[4]);
  object.receivedAt = reader.readDateTime(offsets[5]);
  object.remainingQuantityMinor = reader.readLong(offsets[6]);
  return object;
}

P _stockLotDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _stockLotGetId(StockLot object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _stockLotGetLinks(StockLot object) {
  return [];
}

void _stockLotAttach(IsarCollection<dynamic> col, Id id, StockLot object) {
  object.id = id;
}

extension StockLotQueryWhereSort on QueryBuilder<StockLot, StockLot, QWhere> {
  QueryBuilder<StockLot, StockLot, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterWhere> anyProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'productId'),
      );
    });
  }
}

extension StockLotQueryWhere on QueryBuilder<StockLot, StockLot, QWhereClause> {
  QueryBuilder<StockLot, StockLot, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> idBetween(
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

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> productIdEqualTo(
    int productId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'productId', value: [productId]),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> productIdNotEqualTo(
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

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> productIdGreaterThan(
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

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> productIdLessThan(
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

  QueryBuilder<StockLot, StockLot, QAfterWhereClause> productIdBetween(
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

extension StockLotQueryFilter
    on QueryBuilder<StockLot, StockLot, QFilterCondition> {
  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> activeEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'active', value: value),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  costAmountMinorEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'costAmountMinor', value: value),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> currencyCodeEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'currencyCode', value: value),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  currencyCodeGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'currencyCode',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> currencyCodeLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'currencyCode',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> currencyCodeBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'currencyCode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> idBetween(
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  initialQuantityMinorEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'initialQuantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  initialQuantityMinorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'initialQuantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  initialQuantityMinorLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'initialQuantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  initialQuantityMinorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'initialQuantityMinor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> productIdEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'productId', value: value),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> productIdGreaterThan(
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> productIdLessThan(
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> productIdBetween(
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

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> receivedAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'receivedAt', value: value),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> receivedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'receivedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> receivedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'receivedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition> receivedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'receivedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  remainingQuantityMinorEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'remainingQuantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  remainingQuantityMinorGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'remainingQuantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  remainingQuantityMinorLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'remainingQuantityMinor',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterFilterCondition>
  remainingQuantityMinorBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'remainingQuantityMinor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension StockLotQueryObject
    on QueryBuilder<StockLot, StockLot, QFilterCondition> {}

extension StockLotQueryLinks
    on QueryBuilder<StockLot, StockLot, QFilterCondition> {}

extension StockLotQuerySortBy on QueryBuilder<StockLot, StockLot, QSortBy> {
  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByCostAmountMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByCostAmountMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByCurrencyCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currencyCode', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByCurrencyCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currencyCode', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByInitialQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialQuantityMinor', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy>
  sortByInitialQuantityMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialQuantityMinor', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByReceivedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> sortByReceivedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy>
  sortByRemainingQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQuantityMinor', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy>
  sortByRemainingQuantityMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQuantityMinor', Sort.desc);
    });
  }
}

extension StockLotQuerySortThenBy
    on QueryBuilder<StockLot, StockLot, QSortThenBy> {
  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'active', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByCostAmountMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByCostAmountMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costAmountMinor', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByCurrencyCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currencyCode', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByCurrencyCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currencyCode', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByInitialQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialQuantityMinor', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy>
  thenByInitialQuantityMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialQuantityMinor', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByReceivedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy> thenByReceivedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'receivedAt', Sort.desc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy>
  thenByRemainingQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQuantityMinor', Sort.asc);
    });
  }

  QueryBuilder<StockLot, StockLot, QAfterSortBy>
  thenByRemainingQuantityMinorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQuantityMinor', Sort.desc);
    });
  }
}

extension StockLotQueryWhereDistinct
    on QueryBuilder<StockLot, StockLot, QDistinct> {
  QueryBuilder<StockLot, StockLot, QDistinct> distinctByActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'active');
    });
  }

  QueryBuilder<StockLot, StockLot, QDistinct> distinctByCostAmountMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'costAmountMinor');
    });
  }

  QueryBuilder<StockLot, StockLot, QDistinct> distinctByCurrencyCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currencyCode');
    });
  }

  QueryBuilder<StockLot, StockLot, QDistinct> distinctByInitialQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'initialQuantityMinor');
    });
  }

  QueryBuilder<StockLot, StockLot, QDistinct> distinctByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'productId');
    });
  }

  QueryBuilder<StockLot, StockLot, QDistinct> distinctByReceivedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'receivedAt');
    });
  }

  QueryBuilder<StockLot, StockLot, QDistinct>
  distinctByRemainingQuantityMinor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'remainingQuantityMinor');
    });
  }
}

extension StockLotQueryProperty
    on QueryBuilder<StockLot, StockLot, QQueryProperty> {
  QueryBuilder<StockLot, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<StockLot, bool, QQueryOperations> activeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'active');
    });
  }

  QueryBuilder<StockLot, int, QQueryOperations> costAmountMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'costAmountMinor');
    });
  }

  QueryBuilder<StockLot, int, QQueryOperations> currencyCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currencyCode');
    });
  }

  QueryBuilder<StockLot, int, QQueryOperations> initialQuantityMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'initialQuantityMinor');
    });
  }

  QueryBuilder<StockLot, int, QQueryOperations> productIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productId');
    });
  }

  QueryBuilder<StockLot, DateTime, QQueryOperations> receivedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'receivedAt');
    });
  }

  QueryBuilder<StockLot, int, QQueryOperations>
  remainingQuantityMinorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'remainingQuantityMinor');
    });
  }
}
