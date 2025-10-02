import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,//removed debug messaged
      home: Scaffold(
        backgroundColor: Colors.deepPurple[200],//for background colou
        appBar: AppBar(
          title: Text("hello"),
          backgroundColor: Colors.deepPurple[400],
          elevation: 0,
          leading:  Icon(Icons.menu),
          actions: [
            Icon(Icons.search),
            Icon(Icons.notifications),
          ],
        ),// r


        body: Center(
        child: Container(
          height: 300,
          width: 300,
          decoration: BoxDecoration(
          color: Colors.deepPurple,
            //for the colour of the cotainer
          //curving the coners of box
          borderRadius: BorderRadius.circular(20),
          ),
          padding: EdgeInsets.all(25),
          // child: Text
          //   ("mitch koko",
          //     style:TextStyle(color: Colors.white,
          //     fontSize: 25,
          //     fontWeight: FontWeight.bold,))

          child: Icon(Icons.favorite,
          color: Colors.white,
          size: 33,
          ),



        )
        ),
      ),
    );
  }
}
