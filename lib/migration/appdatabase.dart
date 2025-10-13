import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:learningtestproject/migration/categories.dart';
import 'package:learningtestproject/migration/expense.dart';

part 'appdatabase.g.dart';

@DriftDatabase(tables: [Categories, Expenses])
class CategoryDatabase extends _$CategoryDatabase {
  CategoryDatabase._internal() : super(_openConnection());

  static final CategoryDatabase _instance = CategoryDatabase._internal();

  factory CategoryDatabase() {
    return _instance;
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();

        await batch((b) {
          b.insertAll(categories, [
            CategoriesCompanion.insert(
              name: 'Їжа',
              color: 0xFFFFA100, // orange
              icon: 'shopping_cart',
            ),
            CategoriesCompanion.insert(
              name: 'Транспорт',
              color: 0xFF007FFF,
              icon: 'directions_car',
            ),
            CategoriesCompanion.insert(
              name: 'Розваги',
              color: 0xFF88E718,
              icon: 'sports_esports',
            ),
            CategoriesCompanion.insert(
              name: 'Комунальні',
              color: 0xFF00FF3C,
              icon: 'receipt_long',
            ),
          ]);
        });
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final path = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(path);
  });
}

class ExpenseWithCategory {
  final Expense expense;
  final Category category;

  ExpenseWithCategory({required this.expense, required this.category});
}
