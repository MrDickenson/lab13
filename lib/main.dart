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
      debugShowCheckedModeBanner: false,
      title: 'Мої Нотатки',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFFFFFBFF),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final datacontroller = TextEditingController();
  List<Map<String, dynamic>> items = [];
  Database? db;

  String? _errorText;

  @override
  void initState() {
    super.initState();
    initDB();
  }

  Future<void> initDB() async {
    final path = join(await getDatabasesPath(), 'notes_db.db');

    db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT,
            date TEXT
          );
        ''');
      },
    );

    loadItems();
  }

  Future<void> loadItems() async {
    final result = await db!.query('items', orderBy: 'id DESC');
    setState(() {
      items = result;
    });
  }

  Future<void> addItem() async {
    if (datacontroller.text.isEmpty) {
      setState(() {
        _errorText = "Введіть текст нотатки!";
      });
      return;
    }

    setState(() {
      _errorText = null;
    });

    await db!.insert('items', {
      'text': datacontroller.text,
      'date': DateTime.now().toIso8601String(),
    });

    datacontroller.clear();
    loadItems();
  }

  String formatDate(String isoDate) {
    final dt = DateTime.parse(isoDate);
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(dt.day)}.${twoDigits(dt.month)}.${dt.year} ${twoDigits(dt.hour)}:${twoDigits(dt.minute)}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Мої Нотатки",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: datacontroller,
                      decoration: InputDecoration(
                        hintText: "Нова нотатка",
                        hintStyle: TextStyle(color: Colors.red[300]),
                        errorText: _errorText,
                        errorStyle: const TextStyle(color: Colors.red),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: const BorderSide(color: Colors.brown, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: const BorderSide(color: Colors.brown, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: const BorderSide(color: Colors.red, width: 1),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: const BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                      onChanged: (value) {
                        if (_errorText != null && value.isNotEmpty) {
                          setState(() {
                            _errorText = null;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 48,
                    width: 48,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3E5F5), // ОСЬ ТУТ БУЛА ПОМИЛКА
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: addItem,
                      icon: const Text("Add", style: TextStyle(fontSize: 12, color: Colors.black54)),
                      style: IconButton.styleFrom(
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  )
                ],
              ),

              const SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E5F5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['text'],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['date'] != null
                                ? formatDate(item['date'])
                                : "",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}