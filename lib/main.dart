import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'SQLite Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final datacontroller = TextEditingController();
  List<Map<String, dynamic>> items = [];

  Database? db;

  @override
  void initState() {
    super.initState();
    initDB();
  }

  Future<void> initDB() async {
    final path = join(await getDatabasesPath(), 'my_db.db');

    db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT CHECK (LENGTH(text) <= 50)
          );
        ''');
      },
    );

    loadItems();
  }


  Future<void> loadItems() async {
    final result = await db!.query('items',  orderBy: 'id DESC');
    setState(() {
      items = result;
    });
  }


  Future<void> addItem() async {
    if (datacontroller.text.isEmpty) return;

    await db!.insert('items', {
      'text': datacontroller.text,
    });

    datacontroller.clear();
    loadItems();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: datacontroller,
                  decoration: InputDecoration(
                    hintText: "Введіть текст",
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: addItem,
                child: Text("add"),
              )
            ],
          ),

          const SizedBox(height: 20),

          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(item['text']),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}