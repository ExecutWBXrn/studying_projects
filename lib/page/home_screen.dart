import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:learningtestproject/migration/appdatabase.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen> {
  late Stream<List<ExpenseWithCategory>> _allExpenses;
  int? pressedExpense;

  @override
  void initState() {
    super.initState();
    _allExpenses = watchAllExpenses();
  }

  Stream<List<ExpenseWithCategory>> watchAllExpenses() {
    final query =
        (CategoryDatabase().select(CategoryDatabase().expenses)..orderBy([
              (e) => OrderingTerm(expression: e.id, mode: OrderingMode.desc),
            ]))
            .join([
              leftOuterJoin(
                CategoryDatabase().categories,
                CategoryDatabase().categories.id.equalsExp(
                  CategoryDatabase().expenses.categoryId,
                ),
              ),
            ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final expenseData = row.readTable(CategoryDatabase().expenses);
        final categoryData = row.readTable(CategoryDatabase().categories);

        return ExpenseWithCategory(
          expense: expenseData,
          category: categoryData,
        );
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expenses'),
        centerTitle: true,
        backgroundColor: Colors.orange,
        actions: pressedExpense == null
            ? []
            : [
                IconButton(
                  onPressed: () async {
                    await (CategoryDatabase().delete(
                          CategoryDatabase().expenses,
                        )..where(
                          (e) => e.id.equalsExp(Constant(pressedExpense)),
                        ))
                        .go();
                    setState(() {
                      pressedExpense = null;
                    });
                  },
                  icon: Icon(Icons.delete),
                ),
              ],
      ),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: StreamBuilder<List<ExpenseWithCategory>>(
          stream: _allExpenses,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final expenses = snapshot.data;

            if (expenses == null || expenses.isEmpty) {
              return Center(child: Text('Поки немає витрат'));
            }

            return ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                Icon _currentIcon = _pickIcon(expenses[index].category.icon);

                return GestureDetector(
                  child: ListTile(
                    leading: _currentIcon,
                    contentPadding: EdgeInsets.zero,
                    iconColor: Color(expenses[index].category.color),
                    title: Text(
                      'Сума витрат: ${expenses[index].expense.amout}',
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Категорія: ${expenses[index].category.name}'),
                        Text('Товар: ${expenses[index].expense.description}'),
                      ],
                    ),
                    trailing: SizedBox(
                      width: 100,
                      child: Text('${expenses[index].expense.expenseTime}'),
                    ),
                  ),
                  onLongPress: () {
                    setState(() {
                      pressedExpense = expenses[index].expense.id;
                    });
                  },
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          width: 50,
          height: 50,
          margin: EdgeInsets.symmetric(horizontal: 100),
          child: IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/edit');
            },
            icon: Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  Icon _pickIcon(String name) {
    if (name == 'shopping_cart') {
      return Icon(Icons.shopping_cart);
    } else if (name == 'directions_car') {
      return Icon(Icons.directions_car);
    } else if (name == 'sports_esports') {
      return Icon(Icons.sports_esports);
    } else if (name == 'receipt_long') {
      return Icon(Icons.receipt_long);
    }
    return Icon(Icons.question_mark);
  }
}
