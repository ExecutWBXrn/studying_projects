import 'package:flutter/material.dart';
import 'package:learningtestproject/migration/appdatabase.dart';

class EditScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return EditScreenState();
  }
}

class EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _expenseController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  late List<Category> _allCategories;
  int _selectedCategory = 1;

  @override
  void initState() {
    super.initState();
    _loadAllCategories();
  }

  @override
  void dispose() {
    super.dispose();
    _expenseController.clear();
    _amountController.clear();
  }

  Future<void> _loadAllCategories() async {
    final query = await CategoryDatabase()
        .select(CategoryDatabase().categories)
        .get();
    setState(() {
      _allCategories = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Expense'),
        centerTitle: true,
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Витрата'),
              TextFormField(
                controller: _expenseController,
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Введи назву витрати';
                  }
                  return null;
                },
              ),
              SizedBox(height: 30),
              Text('Сума'),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Введи суму';
                  }
                  v = v.replaceAll(',', '.');
                  double? res = double.tryParse(v);
                  if (res == null) {
                    return 'Введи суму, а не текст';
                  }
                  return null;
                },
              ),
              SizedBox(height: 30),
              Text('Категорія'),
              if (_allCategories.isEmpty)
                CircularProgressIndicator()
              else
                DropdownButton(
                  value: _selectedCategory,
                  isExpanded: true,
                  items: _allCategories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (v) {
                    setState(() {
                      _selectedCategory = v!;
                    });
                  },
                ),
              SizedBox(height: 100),
              Align(
                alignment: Alignment.center,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      CategoryDatabase()
                          .into(CategoryDatabase().expenses)
                          .insert(
                            ExpensesCompanion.insert(
                              description: _expenseController.text,
                              amout: _parseAmount(_amountController.text),
                              expenseTime: DateTime.now(),
                              categoryId: _selectedCategory,
                            ),
                          );
                      Navigator.pop(context);
                    }
                  },
                  child: Text('Зберегти'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _parseAmount(String amount) {
    amount = amount.replaceAll(',', '.');
    return double.parse(amount);
  }
}
