import 'package:drift/drift.dart';
import 'package:learningtestproject/migration/appdatabase.dart';
import 'package:learningtestproject/migration/categories.dart';

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get description => text()();
  RealColumn get amout => real()();
  DateTimeColumn get expenseTime => dateTime()();
  IntColumn get categoryId => integer().references(Categories, #id)();
}
