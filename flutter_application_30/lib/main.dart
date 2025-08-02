import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('API Call')),
        body: Home(),
      ),
    );
  }
}

class Home extends StatefulWidget {
  @override
  HomeState createState() => HomeState();
}

class HomeState extends State<Home> {
  Future? myFuture;
  List myDataList = [];

  @override
  void initState() {
    super.initState();
    myFuture = fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: myFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Something went wrong :('));
        }

        return ListView.builder(
          itemCount: snapshot.data.length,
          itemBuilder: (context, index) {
            return Card(
              child: ListTile(
                leading: Image.network(
                  snapshot.data[index]['image'],
                  width: 80,
                  fit: BoxFit.cover,
                ),
                title: Text(snapshot.data[index]['title'].toString()),
                subtitle: Text("\$${snapshot.data[index]['price'].toString()}"),
              ),
            );
          },
        );
      },
    );
  }

  Future<List> fetchData() async {
    try {
      var url = Uri.https('fakestoreapi.com', 'products');
      var response = await http.get(url);
      if (response.statusCode == 200) {
        List<dynamic> productList = json.decode(response.body);
        myDataList = productList;
        return myDataList;
      } else {
        throw Exception('Failed to load products');
      }
    } catch (error) {
      throw Exception('Error: $error');
    }
  }
}
