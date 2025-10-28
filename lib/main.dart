import 'package:path/path.dart' as p;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';

// ----------------------------- MODELS -----------------------------------
class UserModel {
  int? id;
  String name;
  String email;
  String password; // plain text for demo only — DO NOT do this in production

  UserModel({this.id, required this.name, required this.email, required this.password});

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
      };

  static UserModel fromMap(Map<String, dynamic> m) => UserModel(
        id: m['id'],
        name: m['name'],
        email: m['email'],
        password: m['password'],
      );
}

class CategoryModel {
  int? id;
  String title;
  int? creatorId;
  String? creatorName;
  String createdAt;
  int? modifierId;
  String? modifierName;
  String modifiedAt;

  CategoryModel({
    this.id,
    required this.title,
    this.creatorId,
    this.creatorName,
    String? createdAt,
    this.modifierId,
    this.modifierName,
    String? modifiedAt,
  })  : createdAt = createdAt ?? DateTime.now().toIso8601String(),
        modifiedAt = modifiedAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'creatorId': creatorId,
        'creatorName': creatorName,
        'createdAt': createdAt,
        'modifierId': modifierId,
        'modifierName': modifierName,
        'modifiedAt': modifiedAt,
      };

  static CategoryModel fromMap(Map<String, dynamic> m) => CategoryModel(
        id: m['id'],
        title: m['title'],
        creatorId: m['creatorId'],
        creatorName: m['creatorName'],
        createdAt: m['createdAt'],
        modifierId: m['modifierId'],
        modifierName: m['modifierName'],
        modifiedAt: m['modifiedAt'],
      );
}

class ProductModel {
  int? id;
  String name;
  String description;
  int? categoryId;
  String? categoryTitle;
  int? creatorId;
  String? creatorName;
  String createdAt;
  int? modifierId;
  String? modifierName;
  String modifiedAt;

  ProductModel({
    this.id,
    required this.name,
    this.description = '',
    this.categoryId,
    this.categoryTitle,
    this.creatorId,
    this.creatorName,
    String? createdAt,
    this.modifierId,
    this.modifierName,
    String? modifiedAt,
  })  : createdAt = createdAt ?? DateTime.now().toIso8601String(),
        modifiedAt = modifiedAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'categoryId': categoryId,
        'categoryTitle': categoryTitle,
        'creatorId': creatorId,
        'creatorName': creatorName,
        'createdAt': createdAt,
        'modifierId': modifierId,
        'modifierName': modifierName,
        'modifiedAt': modifiedAt,
      };

  static ProductModel fromMap(Map<String, dynamic> m) => ProductModel(
        id: m['id'],
        name: m['name'],
        description: m['description'],
        categoryId: m['categoryId'],
        categoryTitle: m['categoryTitle'],
        creatorId: m['creatorId'],
        creatorName: m['creatorName'],
        createdAt: m['createdAt'],
        modifierId: m['modifierId'],
        modifierName: m['modifierName'],
        modifiedAt: m['modifiedAt'],
      );
}

// ----------------------------- DATABASE ----------------------------------
class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
   final dbPath = await getDatabasesPath();
   final path = p.join(dbPath, 'cruds.db');


    return await openDatabase(path, version: 1, onCreate: (Database db, int version) async {
      await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE categories(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          creatorId INTEGER,
          creatorName TEXT,
          createdAt TEXT,
          modifierId INTEGER,
          modifierName TEXT,
          modifiedAt TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE products(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          description TEXT,
          categoryId INTEGER,
          categoryTitle TEXT,
          creatorId INTEGER,
          creatorName TEXT,
          createdAt TEXT,
          modifierId INTEGER,
          modifierName TEXT,
          modifiedAt TEXT
        )
      ''');

      // seed a default user
      await db.insert('users', {'name': 'Admin', 'email': 'admin@example.com', 'password': 'admin'});
    });
  }

  Future close() async {
    final dbClient = await db;
    return dbClient.close();
  }
}

// --------------------------- REPOSITORIES --------------------------------
class UserRepository {
  final DBHelper _db = DBHelper();

  Future<UserModel?> authenticate(String email, String password) async {
    final dbClient = await _db.db;
    final res = await dbClient.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password]);
    if (res.isNotEmpty) return UserModel.fromMap(res.first);
    return null;
  }

  Future<UserModel?> create(UserModel u) async {
    final dbClient = await _db.db;
    u.id = await dbClient.insert('users', u.toMap());
    return u;
  }

  Future<UserModel?> findById(int id) async {
    final dbClient = await _db.db;
    final res = await dbClient.query('users', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) return UserModel.fromMap(res.first);
    return null;
  }
}

class CategoryRepository {
  final DBHelper _db = DBHelper();

  Future<int> insert(CategoryModel c) async {
    final dbClient = await _db.db;
    return await dbClient.insert('categories', c.toMap());
  }

  Future<int> update(CategoryModel c) async {
    final dbClient = await _db.db;
    return await dbClient.update('categories', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> delete(int id) async {
    final dbClient = await _db.db;
    return await dbClient.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CategoryModel>> getAll() async {
    final dbClient = await _db.db;
    final res = await dbClient.query('categories', orderBy: 'createdAt DESC');
    return res.map((m) => CategoryModel.fromMap(m)).toList();
  }
}

class ProductRepository {
  final DBHelper _db = DBHelper();

  Future<int> insert(ProductModel p) async {
    final dbClient = await _db.db;
    return await dbClient.insert('products', p.toMap());
  }

  Future<int> update(ProductModel p) async {
    final dbClient = await _db.db;
    return await dbClient.update('products', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  Future<int> delete(int id) async {
    final dbClient = await _db.db;
    return await dbClient.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ProductModel>> getAll() async {
    final dbClient = await _db.db;
    final res = await dbClient.query('products', orderBy: 'createdAt DESC');
    return res.map((m) => ProductModel.fromMap(m)).toList();
  }

  Future<List<ProductModel>> getByCategory(int categoryId) async {
    final dbClient = await _db.db;
    final res = await dbClient.query('products', where: 'categoryId = ?', whereArgs: [categoryId], orderBy: 'createdAt DESC');
    return res.map((m) => ProductModel.fromMap(m)).toList();
  }
}

// ----------------------------- PROVIDERS ---------------------------------
class AuthProvider extends ChangeNotifier {
  final UserRepository _repo = UserRepository();
  UserModel? _user;
  UserModel? get user => _user;

  bool get isLoggedIn => _user != null;

  Future<bool> login(String email, String password) async {
    final u = await _repo.authenticate(email, password);
    if (u != null) {
      _user = u;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final u = await _repo.create(UserModel(name: name, email: email, password: password));
      if (u != null) {
        _user = u;
        notifyListeners();
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repo = CategoryRepository();
  List<CategoryModel> _items = [];
  List<CategoryModel> get items => _items;

  Future<void> load() async {
    _items = await _repo.getAll();
    notifyListeners();
  }

  Future<void> add(CategoryModel c) async {
    c.id = await _repo.insert(c);
    await load();
  }

  Future<void> update(CategoryModel c) async {
    c.modifiedAt = DateTime.now().toIso8601String();
    await _repo.update(c);
    await load();
  }

  Future<void> remove(int id) async {
    await _repo.delete(id);
    await load();
  }
}

class ProductProvider extends ChangeNotifier {
  final ProductRepository _repo = ProductRepository();
  List<ProductModel> _items = [];
  List<ProductModel> get items => _items;

  Future<void> load() async {
    _items = await _repo.getAll();
    notifyListeners();
  }

  Future<void> add(ProductModel p) async {
    p.id = await _repo.insert(p);
    await load();
  }

  Future<void> update(ProductModel p) async {
    p.modifiedAt = DateTime.now().toIso8601String();
    await _repo.update(p);
    await load();
  }

  Future<void> remove(int id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> loadByCategory(int categoryId) async {
    _items = await _repo.getByCategory(categoryId);
    notifyListeners();
  }
}

// ------------------------------- UI -------------------------------------
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp( MyApp());
}

final theme = ThemeData(
  primarySwatch: Colors.indigo,
  visualDensity: VisualDensity.adaptivePlatformDensity,
  elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(minimumSize: Size.fromHeight(48))),
);

class MyApp extends StatelessWidget {
   const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
      ],
      child: MaterialApp(
        title: 'CRUD Categories & Products',
        theme: theme,
        home:  RootScreen(),
      ),
    );
  }
}

class RootScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(builder: (context, auth, _) {
      if (!auth.isLoggedIn) return AuthHomeScreen();
      return HomeScreen();
    });
  }
}

class AuthHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Bienvenue', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Connectez-vous ou inscrivez-vous pour commencer', textAlign: TextAlign.center),
            SizedBox(height: 24),
            ElevatedButton.icon(
              icon: Icon(Icons.login),
              label: Text('Se connecter'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen())),
            ),
            SizedBox(height: 12),
            OutlinedButton.icon(
              icon: Icon(Icons.person_add),
              label: Text('S\'inscrire'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen())),
            ),
          ]),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Se connecter')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              decoration: InputDecoration(labelText: 'Email'),
              onSaved: (v) => email = v!.trim(),
              validator: (v) => v != null && v.contains('@') ? null : 'Email invalide',
            ),
            SizedBox(height: 12),
            TextFormField(
              decoration: InputDecoration(labelText: 'Mot de passe'),
              obscureText: true,
              onSaved: (v) => password = v!.trim(),
              validator: (v) => v != null && v.length >= 3 ? null : 'Mot de passe trop court',
            ),
            SizedBox(height: 20),
            if (loading) CircularProgressIndicator(),
            if (!loading)
              ElevatedButton(
                child: Text('Se connecter'),
                onPressed: () async {
                  final f = _formKey.currentState!;
                  if (!f.validate()) return;
                  f.save();
                  setState(() => loading = true);
                  final ok = await Provider.of<AuthProvider>(context, listen: false).login(email, password);
                  setState(() => loading = false);
                  if (ok) {
                    // load providers
                    await Provider.of<CategoryProvider>(context, listen: false).load();
                    await Provider.of<ProductProvider>(context, listen: false).load();
                    Navigator.of(context).pop();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Échec de connexion')));
                  }
                },
              ),
          ]),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String email = '';
  String password = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('S\'inscrire')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(decoration: InputDecoration(labelText: 'Nom'), onSaved: (v) => name = v!.trim(), validator: (v) => v != null && v.isNotEmpty ? null : 'Nom requis'),
            SizedBox(height: 12),
            TextFormField(decoration: InputDecoration(labelText: 'Email'), onSaved: (v) => email = v!.trim(), validator: (v) => v != null && v.contains('@') ? null : 'Email invalide'),
            SizedBox(height: 12),
            TextFormField(decoration: InputDecoration(labelText: 'Mot de passe'), obscureText: true, onSaved: (v) => password = v!.trim(), validator: (v) => v != null && v.length >= 3 ? null : 'Mot de passe trop court'),
            SizedBox(height: 20),
            if (loading) CircularProgressIndicator(),
            if (!loading)
              ElevatedButton(
                child: Text('Créer un compte'),
                onPressed: () async {
                  final f = _formKey.currentState!;
                  if (!f.validate()) return;
                  f.save();
                  setState(() => loading = true);
                  final ok = await Provider.of<AuthProvider>(context, listen: false).register(name, email, password);
                  setState(() => loading = false);
                  if (ok) {
                    await Provider.of<CategoryProvider>(context, listen: false).load();
                    await Provider.of<ProductProvider>(context, listen: false).load();
                    Navigator.of(context).pop();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Échec création')));
                  }
                },
              ),
          ]),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final tabs = [CategoriesTab(), ProductsTab(), ProfileTab()];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await Provider.of<CategoryProvider>(context, listen: false).load();
      await Provider.of<ProductProvider>(context, listen: false).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Gestion Produits')),
      body: tabs[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Catégories'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Produits'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_index == 0) Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryFormScreen()));
          if (_index == 1) Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen()));
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

class CategoriesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(builder: (context, provider, _) {
      final list = provider.items;
      if (list.isEmpty) return Center(child: Text('Aucune catégorie. Ajoutez-en une.'));
      return RefreshIndicator(
        onRefresh: () => provider.load(),
        child: ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final c = list[i];
            return Card(
              elevation: 4,
              margin: EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(c.title, style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(_metaCategory(c)),
                trailing: PopupMenuButton<String>(
                  onSelected: (s) async {
                    if (s == 'edit') {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryFormScreen(category: c)));
                    } else if (s == 'delete') {
                      await Provider.of<CategoryProvider>(context, listen: false).remove(c.id!);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Catégorie supprimée')));
                    }
                  },
                  itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text('Modifier')), PopupMenuItem(value: 'delete', child: Text('Supprimer'))],
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryProductsScreen(category: c)));
                },
              ),
            );
          },
        ),
      );
    });
  }

  String _metaCategory(CategoryModel c) {
    final created = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(c.createdAt));
    final modified = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(c.modifiedAt));
    return 'Créé: $created par ${c.creatorName ?? '—'}\nModifié: $modified par ${c.modifierName ?? '—'}';
  }
}

class CategoryFormScreen extends StatefulWidget {
  final CategoryModel? category;
  CategoryFormScreen({this.category});
  @override
  _CategoryFormScreenState createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  bool saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) title = widget.category!.title;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: Text(widget.category == null ? 'Nouvelle catégorie' : 'Modifier catégorie')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(initialValue: title, decoration: InputDecoration(labelText: 'Titre'), onSaved: (v) => title = v!.trim(), validator: (v) => v != null && v.isNotEmpty ? null : 'Titre requis'),
            SizedBox(height: 20),
            if (saving) CircularProgressIndicator(),
            if (!saving)
              ElevatedButton(
                child: Text('Enregistrer'),
                onPressed: () async {
                  final f = _formKey.currentState!;
                  if (!f.validate()) return;
                  f.save();
                  setState(() => saving = true);
                  final catRepo = Provider.of<CategoryProvider>(context, listen: false);
                  if (widget.category == null) {
                    final c = CategoryModel(title: title, creatorId: auth.user!.id, creatorName: auth.user!.name);
                    await catRepo.add(c);
                  } else {
                    final c = widget.category!;
                    c.title = title;
                    c.modifierId = auth.user!.id;
                    c.modifierName = auth.user!.name;
                    c.modifiedAt = DateTime.now().toIso8601String();
                    await catRepo.update(c);
                  }
                  setState(() => saving = false);
                  Navigator.of(context).pop();
                },
              )
          ]),
        ),
      ),
    );
  }
}

class CategoryProductsScreen extends StatelessWidget {
  final CategoryModel category;
  CategoryProductsScreen({required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('Produits de la catégorie', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Expanded(child: Consumer<ProductProvider>(builder: (context, provider, _) {
          return FutureBuilder<void>(
            future: provider.loadByCategory(category.id!),
            builder: (context, snap) {
              final items = provider.items;
              if (items.isEmpty) return Center(child: Text('Aucun produit pour cette catégorie'));
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final p = items[i];
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text('Créé: ${DateFormat('yyyy-MM-dd').format(DateTime.parse(p.createdAt))} par ${p.creatorName ?? '—'}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (s) async {
                          if (s == 'edit') Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)));
                          if (s == 'delete') {
                            await Provider.of<ProductProvider>(context, listen: false).remove(p.id!);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Produit supprimé')));
                          }
                        },
                        itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text('Modifier')), PopupMenuItem(value: 'delete', child: Text('Supprimer'))],
                      ),
                    ),
                  );
                },
              );
            },
          );
        }))
      ]),
    );
  }
}

class ProductsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(builder: (context, provider, _) {
      final list = provider.items;
      if (list.isEmpty) return Center(child: Text('Aucun produit. Ajoutez-en un.'));
      return RefreshIndicator(
        onRefresh: () => provider.load(),
        child: ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final p = list[i];
            return Card(
              elevation: 3,
              margin: EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text(p.name, style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(_metaProduct(p)),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
                trailing: PopupMenuButton<String>(
                  onSelected: (s) async {
                    if (s == 'edit') Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)));
                    if (s == 'delete') {
                      await Provider.of<ProductProvider>(context, listen: false).remove(p.id!);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Produit supprimé')));
                    }
                  },
                  itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text('Modifier')), PopupMenuItem(value: 'delete', child: Text('Supprimer'))],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  String _metaProduct(ProductModel p) {
    final created = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(p.createdAt));
    final modified = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(p.modifiedAt));
    return 'Catégorie: ${p.categoryTitle ?? '—'}\nCréé: $created par ${p.creatorName ?? '—'}\nModifié: $modified par ${p.modifierName ?? '—'}';
  }
}

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;
  ProductFormScreen({this.product});
  @override
  _ProductFormScreenState createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String description = '';
  CategoryModel? selectedCat;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      name = widget.product!.name;
      description = widget.product!.description;
    }
    Future.microtask(() => Provider.of<CategoryProvider>(context, listen: false).load());
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final categories = Provider.of<CategoryProvider>(context).items;
    return Scaffold(
      appBar: AppBar(title: Text(widget.product == null ? 'Nouveau produit' : 'Modifier produit')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(initialValue: name, decoration: InputDecoration(labelText: 'Nom'), onSaved: (v) => name = v!.trim(), validator: (v) => v != null && v.isNotEmpty ? null : 'Nom requis'),
            SizedBox(height: 12),
            DropdownButtonFormField<CategoryModel?>(
             value: widget.product != null
    ? categories.firstWhere(
        (c) => c.id == widget.product!.categoryId,
        orElse: () => categories.isNotEmpty ? categories.first : CategoryModel(id: 0, title: 'Aucune'),
      )
    : null,

              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c.title))).toList(),
              onChanged: (v) => selectedCat = v,
              onSaved: (v) => selectedCat = v,
              decoration: InputDecoration(labelText: 'Catégorie'),
              validator: (v) => v != null ? null : 'Sélectionner une catégorie',
            ),
            SizedBox(height: 12),
            TextFormField(initialValue: description, decoration: InputDecoration(labelText: 'Description'), onSaved: (v) => description = v!.trim(), maxLines: 3),
            SizedBox(height: 20),
            if (saving) CircularProgressIndicator(),
            if (!saving)
              ElevatedButton(
                child: Text('Enregistrer'),
                onPressed: () async {
                  final f = _formKey.currentState!;
                  if (!f.validate()) return;
                  f.save();
                  setState(() => saving = true);
                  final pRepo = Provider.of<ProductProvider>(context, listen: false);
                  if (widget.product == null) {
                    final p = ProductModel(
                      name: name,
                      description: description,
                      categoryId: selectedCat!.id,
                      categoryTitle: selectedCat!.title,
                      creatorId: auth.user!.id,
                      creatorName: auth.user!.name,
                    );
                    await pRepo.add(p);
                  } else {
                    final p = widget.product!;
                    p.name = name;
                    p.description = description;
                    p.categoryId = selectedCat!.id;
                    p.categoryTitle = selectedCat!.title;
                    p.modifierId = auth.user!.id;
                    p.modifierName = auth.user!.name;
                    p.modifiedAt = DateTime.now().toIso8601String();
                    await pRepo.update(p);
                  }
                  setState(() => saving = false);
                  Navigator.of(context).pop();
                },
              )
          ]),
        ),
      ),
    );
  }
}

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;
  ProductDetailScreen({required this.product});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Catégorie: ${product.categoryTitle ?? '—'}'),
          SizedBox(height: 8),
          Text('Description:'),
          SizedBox(height: 6),
          Text(product.description.isNotEmpty ? product.description : '—'),
          SizedBox(height: 12),
          Text('Créé: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(product.createdAt))} par ${product.creatorName ?? '—'}'),
          SizedBox(height: 6),
          Text('Modifié: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(product.modifiedAt))} par ${product.modifierName ?? '—'}'),
        ]),
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Profil', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(auth.user!.name.substring(0, 1).toUpperCase())),
            title: Text(auth.user!.name),
            subtitle: Text(auth.user!.email),
          ),
        ),
        SizedBox(height: 12),
        ElevatedButton.icon(icon: Icon(Icons.logout), label: Text('Se déconnecter'), onPressed: () {
          auth.logout();
        })
      ]),
    );
  }
}

// -------------------------------------------------------------------------
// End of single-file demo
