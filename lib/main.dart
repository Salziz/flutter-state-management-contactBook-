import 'package:flutter/material.dart';
import 'HomePage.dart';
import 'package:uuid/uuid.dart';

void main(){
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Contact Book',
      home:MyHomePage(),
    );
  }
}
class Contact{
  String name;
  String phoneNumber ;
  String id;
  
Contact({required this.name, required this.phoneNumber})
  :id=Uuid().v4();
}
class ContactBook extends ValueNotifier<List<Contact>>{
  ContactBook._sharedInstance() : super([]);
  static final ContactBook _shared = ContactBook._sharedInstance();
  factory ContactBook() => _shared;

  void add({required Contact contact}){
    final contactList = value;
    contactList.add(contact);
    notifyListeners();
  }

  // Add this remove method
  void remove(String id) {
    final contactList = value;
    contactList.removeWhere((contact) => contact.id == id);
    notifyListeners();
  }
  
  // ... rest of your methods
}