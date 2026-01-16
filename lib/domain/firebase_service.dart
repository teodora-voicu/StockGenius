import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// FirebaseService - Gestionează autentificarea și baza de date cloud
class FirebaseService {
  // ========== SINGLETON ==========
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // ========== INSTANȚE FIREBASE ==========
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== GETTERS ==========
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  bool get isLoggedIn => currentUser != null;
  String? get userId => currentUser?.uid;

  // ========== INIȚIALIZARE ==========
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      print('✅ Firebase initialized successfully');
    } catch (e) {
      print('❌ Firebase initialization error: $e');
      rethrow;
    }
  }

  // ========== AUTENTIFICARE ==========

  /// Înregistrează un utilizator nou
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      print('📝 Creating account for: $email');

      // Încearcă să creeze contul
      try {
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        // Ignorăm eroarea PigeonUserDetails dacă apare
        if (!e.toString().contains('PigeonUserDetails')) {
          rethrow;
        }
        print('⚠️ PigeonUserDetails error ignored during signup');
      }

      // Așteaptă puțin pentru ca Firebase să proceseze
      await Future.delayed(const Duration(milliseconds: 500));

      // Verifică dacă s-a creat contul
      User? user = _auth.currentUser;

      if (user != null) {
        print('✅ Auth account created with UID: ${user.uid}');

        // Creează documentul în Firestore
        try {
          await _firestore.collection('users').doc(user.uid).set({
            'email': email,
            'name': name,
            'cash': 100000.0,
            'createdAt': FieldValue.serverTimestamp(),
          });
          print('✅ Firestore document created');
        } catch (e) {
          print('⚠️ Firestore doc creation error (might already exist): $e');
        }

        return {
          'success': true,
          'uid': user.uid,
          'name': name,
        };
      } else {
        return {
          'success': false,
          'error': 'user-not-created',
          'message': 'Account was not created. Please try again.',
        };
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Sign up FirebaseAuth error: ${e.code}');
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Authentication error',
      };
    } catch (e) {
      print('❌ Sign up error: $e');

      // Verifică dacă contul s-a creat în ciuda erorii
      await Future.delayed(const Duration(milliseconds: 500));
      User? user = _auth.currentUser;

      if (user != null) {
        // Contul s-a creat cu succes
        try {
          await _firestore.collection('users').doc(user.uid).set({
            'email': email,
            'name': name,
            'cash': 100000.0,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } catch (_) {}

        return {
          'success': true,
          'uid': user.uid,
          'name': name,
        };
      }

      // Verifică dacă eroarea e "email already in use"
      if (e.toString().contains('email-already-in-use')) {
        return {
          'success': false,
          'error': 'email-already-in-use',
          'message':
              'An account with this email already exists. Try signing in.',
        };
      }

      return {
        'success': false,
        'error': 'unknown',
        'message': 'An error occurred. Please try again.',
      };
    }
  }

  /// Autentifică un utilizator existent
  /// Autentifică un utilizator existent
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 Signing in: $email');

      // Încearcă autentificarea
      try {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        // Ignorăm eroarea PigeonUserDetails dacă apare
        if (!e.toString().contains('PigeonUserDetails')) {
          rethrow;
        }
        print('⚠️ PigeonUserDetails error ignored during signin');
      }

      // Așteaptă puțin
      await Future.delayed(const Duration(milliseconds: 500));

      // Verifică dacă s-a autentificat
      User? user = _auth.currentUser;

      if (user != null) {
        print('✅ User signed in: ${user.email}');

        // Verifică/creează documentul în Firestore
        DocumentSnapshot doc =
            await _firestore.collection('users').doc(user.uid).get();

        String userName;
        if (!doc.exists) {
          print('⚠️ Creating user document...');
          userName = email.split('@')[0];
          await _firestore.collection('users').doc(user.uid).set({
            'email': email,
            'name': userName,
            'cash': 100000.0,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          userName = data['name'] ?? email.split('@')[0];
        }

        return {
          'success': true,
          'uid': user.uid,
          'name': userName,
        };
      } else {
        return {
          'success': false,
          'error': 'auth-failed',
          'message': 'Sign in failed. Check your email and password.',
        };
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Sign in FirebaseAuth error: ${e.code}');
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Authentication error',
      };
    } catch (e) {
      print('⚠️ Sign in caught error: $e');

      // Verifică dacă autentificarea a reușit în ciuda erorii
      await Future.delayed(const Duration(milliseconds: 500));
      User? user = _auth.currentUser;

      if (user != null) {
        print('✅ User is actually signed in: ${user.email}');
        String userName = await getUserName();
        return {
          'success': true,
          'uid': user.uid,
          'name': userName,
        };
      }

      // Parsează eroarea pentru mesaj mai bun
      String errorMessage = 'Sign in failed. Please try again.';
      if (e.toString().contains('wrong-password') ||
          e.toString().contains('invalid-credential')) {
        errorMessage = 'Invalid email or password.';
      } else if (e.toString().contains('user-not-found')) {
        errorMessage = 'No account found with this email.';
      }

      return {
        'success': false,
        'error': 'unknown',
        'message': errorMessage,
      };
    }
  }

  /// Deconectează utilizatorul
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('✅ User signed out');
    } catch (e) {
      print('❌ Sign out error: $e');
    }
  }

  // ========== OPERAȚII FIRESTORE - CASH ==========

  /// Obține cash-ul utilizatorului curent
  Future<double> getCash() async {
    if (userId == null) {
      print('⚠️ getCash: No user logged in');
      return 0.0;
    }

    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        double cash = (data['cash'] as num?)?.toDouble() ?? 100000.0;
        print('💰 getCash: \$${cash.toStringAsFixed(2)}');
        return cash;
      } else {
        // Document nu există, îl creăm
        print('⚠️ getCash: Document not found, creating with default cash');
        await _firestore.collection('users').doc(userId).set({
          'email': currentUser?.email ?? '',
          'name': currentUser?.email?.split('@')[0] ?? 'User',
          'cash': 100000.0,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return 100000.0;
      }
    } catch (e) {
      print('❌ getCash error: $e');
      return 100000.0; // Returnează default în caz de eroare
    }
  }

  /// Actualizează cash-ul
  Future<void> updateCash(double newCash) async {
    if (userId == null) return;

    try {
      await _firestore.collection('users').doc(userId).update({
        'cash': newCash,
      });
      print('💰 Cash updated to: \$${newCash.toStringAsFixed(2)}');
    } catch (e) {
      print('❌ updateCash error: $e');
    }
  }

  /// Stream pentru cash (se actualizează în timp real!)
  Stream<double> get cashStream {
    if (userId == null) {
      return Stream.value(0.0);
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        return (data['cash'] as num?)?.toDouble() ?? 0.0;
      }
      return 0.0;
    });
  }

  // ========== OPERAȚII FIRESTORE - ACHIZIȚII ==========

  /// Adaugă sau actualizează o achiziție
  Future<bool> addPurchase({
    required String symbol,
    required int quantity,
    required double valueBought,
  }) async {
    if (userId == null) return false;

    try {
      DocumentReference purchaseRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('purchases')
          .doc(symbol);

      DocumentSnapshot existing = await purchaseRef.get();

      if (existing.exists) {
        Map<String, dynamic> oldData = existing.data() as Map<String, dynamic>;
        int oldQuantity = oldData['quantity'] ?? 0;
        double oldValue = (oldData['valueBought'] as num?)?.toDouble() ?? 0.0;

        await purchaseRef.update({
          'quantity': oldQuantity + quantity,
          'valueBought': oldValue + valueBought,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await purchaseRef.set({
          'symbol': symbol,
          'quantity': quantity,
          'valueBought': valueBought,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // Actualizează cash-ul
      double currentCash = await getCash();
      await updateCash(currentCash - valueBought);

      print(
          '✅ Purchase added: $quantity x $symbol for \$${valueBought.toStringAsFixed(2)}');
      return true;
    } catch (e) {
      print('❌ Add purchase error: $e');
      return false;
    }
  }

  /// Vinde acțiuni
  Future<bool> sellPurchase({
    required String symbol,
    required int quantityToSell,
    required double currentPrice,
  }) async {
    if (userId == null) return false;

    try {
      DocumentReference purchaseRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('purchases')
          .doc(symbol);

      DocumentSnapshot doc = await purchaseRef.get();

      if (!doc.exists) return false;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      int currentQuantity = data['quantity'] ?? 0;
      double currentValueBought =
          (data['valueBought'] as num?)?.toDouble() ?? 0.0;

      if (quantityToSell > currentQuantity) return false;

      double saleValue = quantityToSell * currentPrice;

      if (quantityToSell == currentQuantity) {
        await purchaseRef.delete();
      } else {
        double valuePerStock = currentValueBought / currentQuantity;
        await purchaseRef.update({
          'quantity': currentQuantity - quantityToSell,
          'valueBought': currentValueBought - (valuePerStock * quantityToSell),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      double currentCash = await getCash();
      await updateCash(currentCash + saleValue);

      print(
          '✅ Sold $quantityToSell x $symbol for \$${saleValue.toStringAsFixed(2)}');
      return true;
    } catch (e) {
      print('❌ Sell error: $e');
      return false;
    }
  }

  /// Obține toate achizițiile
  Future<List<Map<String, dynamic>>> getAllPurchases() async {
    if (userId == null) return [];

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('purchases')
          .get();

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['symbol'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ getAllPurchases error: $e');
      return [];
    }
  }

  /// Stream pentru achiziții
  Stream<List<Map<String, dynamic>>> get purchasesStream {
    if (userId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('purchases')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        data['symbol'] = doc.id;
        return data;
      }).toList();
    });
  }

  /// Obține numele utilizatorului
  Future<String> getUserName() async {
    if (userId == null) {
      print('⚠️ getUserName: No user logged in');
      return '';
    }

    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String name =
            data['name'] ?? currentUser?.email?.split('@')[0] ?? 'User';
        print('👤 getUserName: $name');
        return name;
      } else {
        // Returnează partea din email
        return currentUser?.email?.split('@')[0] ?? 'User';
      }
    } catch (e) {
      print('❌ getUserName error: $e');
      return currentUser?.email?.split('@')[0] ?? 'User';
    }
  }
}
