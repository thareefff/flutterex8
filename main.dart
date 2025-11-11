import 'package:flutter/material.dart'; 
import 'package:firebase_core/firebase_core.dart'; import 'package:cloud_firestore/cloud_firestore.dart'; void main() async { 
  WidgetsFlutterBinding.ensureInitialized();   await Firebase.initializeApp();   runApp(ProductApp()); 
} 
class ProductApp extends StatelessWidget { 
  @override 
  Widget build(BuildContext context) {     return MaterialApp( 
      title: 'Product Search', 
      theme: ThemeData(primarySwatch: Colors.blue),       home: ProductSearchScreen(), 
    ); 
  } } 
class ProductSearchScreen extends StatefulWidget { 
  @override 
  _ProductSearchScreenState createState() => _ProductSearchScreenState(); 
} 
class _ProductSearchScreenState extends State<ProductSearchScreen> {   final _searchController = TextEditingController(); 
  Map<String, dynamic>? searchResult; 
  String errorMessage = ''; 
 
  // Firestore reference   final CollectionReference products = 
      FirebaseFirestore.instance.collection('products'); 
  // Function to search product   Future<void> searchProduct() async { 
    setState(() {       searchResult = null;       errorMessage = ''; 
    }); 
    if (_searchController.text.isEmpty) { 
      setState(() { 
        errorMessage = 'Please enter a product name'; 
      });       return; 
    } 
    // Query Firestore     var querySnapshot = await products 
        .where('name', isEqualTo: _searchController.text) 
        .limit(1) 
        .get(); 
 
    if (querySnapshot.docs.isEmpty) { 
      setState(() { 
        errorMessage = 'Product not found'; 
      }); 
    } else {       setState(() { 
        searchResult = querySnapshot.docs.first.data() as Map<String, dynamic>; 
      }); 
    } 
  } 
  @override 
  Widget build(BuildContext context) { 
    return Scaffold(       appBar: AppBar( 
        title: Text('Product Search'), 
      ), 
      body: Padding( 
        padding: EdgeInsets.all(16.0),         child: Column( 
          children: [             TextField(               controller: _searchController,               decoration: InputDecoration(                 labelText: 'Enter Product Name',                 border: OutlineInputBorder(), 
              ), 
            ), 
            SizedBox(height: 16),             ElevatedButton(               onPressed: searchProduct,               child: Text('Search'), 
            ), 
            SizedBox(height: 20),             if (errorMessage.isNotEmpty) 
              Text(                 errorMessage,                 style: TextStyle(color: Colors.red), 
              ), 
            if (searchResult != null) ...[               Card(                 child: Padding(                   padding: EdgeInsets.all(16.0),                   child: Column( 
                    crossAxisAlignment: CrossAxisAlignment.start, 
                    children: [ 
                      Text( 
                        'Product Name: ${searchResult!['name']}',                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), 
                      ), 
                      SizedBox(height: 8), 
                      Text('Quantity: ${searchResult!['quantity']}'), 
                      Text('Price: \$${searchResult!['price'].toStringAsFixed(2)}'),                       if ((searchResult!['quantity'] as num) < 5)                         Padding( 
                          padding: EdgeInsets.only(top: 8), 
                          child: Text(                             'Low Stock!',                             style: TextStyle(                               color: Colors.red,                               fontWeight: FontWeight.bold, 
                            ), 
                          ), 
                        ), 
                    ], 
                  ), 
                ), 
              ), 
            ], 
          ], 
        ), 
      ), 
    ); 
  } 
} 
