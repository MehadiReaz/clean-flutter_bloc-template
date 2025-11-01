import 'package:drift/drift.dart';

/// Example table definition
/// This is a template - modify according to your needs
class ExampleTable extends Table {
  @override
  String get tableName => 'example_table';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

// Example of another table with foreign key
class ExampleItemsTable extends Table {
  @override
  String get tableName => 'example_items';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get exampleId => integer().references(ExampleTable, #id)();
  TextColumn get title => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
