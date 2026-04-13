import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

const _kUsers = 'campus_users_json';
const _kProducts = 'campus_products_json';
const _kRequests = 'campus_requests_json';
const _kSessionEmail = 'campus_session_email';
const _kWelcomePrefix = 'campus_welcome_done_';

/// Local demo-only credentials. Not for production.
class CampusUser {
  const CampusUser({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {'email': email, 'password': password};

  static CampusUser fromJson(Map<String, dynamic> j) =>
      CampusUser(email: j['email'] as String, password: j['password'] as String);
}

class Product {
  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.phone,
    required this.branch,
    required this.sellerEmail,
    this.imagePath,
    required this.badges,
  });

  final String id;
  final String name;
  final String description;
  int quantity;
  final String phone;
  final String branch;
  final String sellerEmail;
  final String? imagePath;
  final List<String> badges;

  bool get isSoldOut => quantity <= 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'quantity': quantity,
        'phone': phone,
        'branch': branch,
        'sellerEmail': sellerEmail,
        'imagePath': imagePath,
        'badges': badges,
      };

  static Product fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String,
        quantity: j['quantity'] as int,
        phone: j['phone'] as String,
        branch: j['branch'] as String,
        sellerEmail: j['sellerEmail'] as String,
        imagePath: j['imagePath'] as String?,
        badges: List<String>.from(j['badges'] as List<dynamic>? ?? const []),
      );
}

class PurchaseRequest {
  PurchaseRequest({
    required this.id,
    required this.productId,
    required this.productName,
    required this.sellerEmail,
    required this.buyerEmail,
    required this.buyerName,
    required this.buyerCollege,
    required this.createdAt,
  });

  final String id;
  final String productId;
  final String productName;
  final String sellerEmail;
  final String buyerEmail;
  final String buyerName;
  final String buyerCollege;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'productName': productName,
        'sellerEmail': sellerEmail,
        'buyerEmail': buyerEmail,
        'buyerName': buyerName,
        'buyerCollege': buyerCollege,
        'createdAt': createdAt.toIso8601String(),
      };

  static PurchaseRequest fromJson(Map<String, dynamic> j) => PurchaseRequest(
        id: j['id'] as String,
        productId: j['productId'] as String,
        productName: j['productName'] as String,
        sellerEmail: j['sellerEmail'] as String,
        buyerEmail: j['buyerEmail'] as String,
        buyerName: j['buyerName'] as String,
        buyerCollege: j['buyerCollege'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class AppState extends ChangeNotifier {
  AppState._({
    required this.prefs,
    required Map<String, CampusUser> users,
    required List<Product> products,
    required List<PurchaseRequest> requests,
    String? sessionEmail,
  })  : _users = users,
        _products = products,
        _requests = requests,
        _sessionEmail = sessionEmail;

  final SharedPreferences prefs;
  final Map<String, CampusUser> _users;
  final List<Product> _products;
  final List<PurchaseRequest> _requests;
  String? _sessionEmail;

  static const uuid = Uuid();

  static Future<AppState> load() async {
    final p = await SharedPreferences.getInstance();
    final usersRaw = p.getString(_kUsers);
    final productsRaw = p.getString(_kProducts);
    final requestsRaw = p.getString(_kRequests);
    final session = p.getString(_kSessionEmail);

    final users = <String, CampusUser>{};
    if (usersRaw != null) {
      final map = jsonDecode(usersRaw) as Map<String, dynamic>;
      for (final e in map.entries) {
        users[e.key] = CampusUser.fromJson(e.value as Map<String, dynamic>);
      }
    }

    final products = <Product>[];
    if (productsRaw != null) {
      final list = jsonDecode(productsRaw) as List<dynamic>;
      for (final item in list) {
        products.add(Product.fromJson(item as Map<String, dynamic>));
      }
    }

    final requests = <PurchaseRequest>[];
    if (requestsRaw != null) {
      final list = jsonDecode(requestsRaw) as List<dynamic>;
      for (final item in list) {
        requests.add(PurchaseRequest.fromJson(item as Map<String, dynamic>));
      }
    }

    return AppState._(
      prefs: p,
      users: users,
      products: products,
      requests: requests,
      sessionEmail: session,
    );
  }

  String? get currentUserEmail => _sessionEmail;

  bool get isLoggedIn => _sessionEmail != null && _sessionEmail!.isNotEmpty;

  List<Product> get products => List.unmodifiable(_products);

  List<PurchaseRequest> requestsForSeller(String sellerEmail) {
    return _requests.where((r) => r.sellerEmail == sellerEmail).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  bool hasSeenWelcome(String email) =>
      prefs.getBool('$_kWelcomePrefix$email') ?? false;

  Future<void> markWelcomeSeen(String email) async {
    await prefs.setBool('$_kWelcomePrefix$email', true);
    notifyListeners();
  }

  Future<bool> signUp(String email, String password) async {
    final key = email.trim().toLowerCase();
    if (key.isEmpty || password.isEmpty) return false;
    if (_users.containsKey(key)) return false;
    _users[key] = CampusUser(email: key, password: password);
    await _persistUsers();
    _sessionEmail = key;
    await prefs.setString(_kSessionEmail, key);
    notifyListeners();
    return true;
  }

  Future<bool> login(String email, String password) async {
    final key = email.trim().toLowerCase();
    final u = _users[key];
    if (u == null || u.password != password) return false;
    _sessionEmail = key;
    await prefs.setString(_kSessionEmail, key);
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _sessionEmail = null;
    await prefs.remove(_kSessionEmail);
    notifyListeners();
  }

  Future<void> _persistUsers() async {
    final map = <String, dynamic>{};
    for (final e in _users.entries) {
      map[e.key] = e.value.toJson();
    }
    await prefs.setString(_kUsers, jsonEncode(map));
  }

  Future<void> _persistProducts() async {
    await prefs.setString(
      _kProducts,
      jsonEncode(_products.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _persistRequests() async {
    await prefs.setString(
      _kRequests,
      jsonEncode(_requests.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addProduct(Product product) async {
    _products.insert(0, product);
    await _persistProducts();
    notifyListeners();
  }

  /// Returns an error message if claim failed, otherwise null.
  Future<String?> claimProduct({
    required String productId,
    required String buyerName,
    required String buyerCollege,
  }) async {
    final buyer = _sessionEmail;
    if (buyer == null) return 'Not signed in.';

    final index = _products.indexWhere((p) => p.id == productId);
    if (index < 0) return 'Product not found.';
    final product = _products[index];
    if (product.isSoldOut) return 'This item is sold out.';
    if (product.sellerEmail == buyer) {
      return 'You cannot request your own listing.';
    }

    product.quantity -= 1;
    _requests.insert(
      0,
      PurchaseRequest(
        id: uuid.v4(),
        productId: product.id,
        productName: product.name,
        sellerEmail: product.sellerEmail,
        buyerEmail: buyer,
        buyerName: buyerName.trim(),
        buyerCollege: buyerCollege.trim(),
        createdAt: DateTime.now(),
      ),
    );

    await _persistProducts();
    await _persistRequests();
    notifyListeners();
    return null;
  }

  Future<void> deleteProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
    _requests.removeWhere((r) => r.productId == id);
    await _persistProducts();
    await _persistRequests();
    notifyListeners();
  }
}
