import 'package:flutter/material.dart';
import 'package:test_snippet/main.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ContactBook contactBook = ContactBook();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        centerTitle: true,
        title: Text(
          'Contacts',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: contactBook,
        builder: (context, value, child) {
          return ListView.builder(
            itemCount: value.length,
            itemBuilder: (context, index) {
              final contact = value[index];
              return Dismissible(
                // Required: Unique key for each item
                key: Key(contact.id), // Use the contact's unique ID
                
                // Swipe direction (optional)
                direction: DismissDirection.endToStart, // Only swipe left to delete
                
                // Background that appears when swiping
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.only(right: 20),
                  child: Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                
                // Secondary background (for opposite swipe direction)
                secondaryBackground: Container(
                  color: Colors.red,
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.only(left: 20),
                  child: Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                
                // Confirm deletion with a dialog
                confirmDismiss: (direction) async {
                  return await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text("Confirm Delete"),
                        content: Text("Are you sure you want to delete ${contact.name}?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text("Delete", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      );
                    },
                  );
                },
                
                // What happens when dismissed
                onDismissed: (direction) {
                  // Remove the contact from the list
                  contactBook.remove(contact.id);
                  
                  // Optional: Show a snackbar with undo option
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${contact.name} deleted"),
                      action: SnackBarAction(
                        label: "Undo",
                        onPressed: () {
                          // Add the contact back
                          contactBook.add(contact: contact);
                        },
                      ),
                    ),
                  );
                },
                
                // The actual contact item
                child: ListTile(
                  title: Text(contact.name),
                  subtitle: Text(contact.phoneNumber),
                  leading: CircleAvatar(
                    child: Text(contact.name[0].toUpperCase()),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddContactDialog(context);
        },
        child: Icon(Icons.add),
      ),
    );
  }

  void _showAddContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return _AddContactDialog(
          onAddContact: (String name, String phoneNumber) {
            if (name.isNotEmpty) {
              Contact myContact = Contact(name: name, phoneNumber: phoneNumber);
              contactBook.add(contact: myContact);
            }
          },
        );
      },
    );
  }
}

// Updated dialog to include phone number input
class _AddContactDialog extends StatefulWidget {
  final Function(String, String) onAddContact;

  const _AddContactDialog({required this.onAddContact});

  @override
  __AddContactDialogState createState() => __AddContactDialogState();
}

class __AddContactDialogState extends State<_AddContactDialog> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Contact'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter contact name',
              labelText: 'Name',
            ),
          ),
          SizedBox(height: 10),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: 'Enter phone number',
              labelText: 'Phone',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            widget.onAddContact(
              _nameController.text.trim(),
              _phoneController.text.trim(),
            );
            Navigator.of(context).pop();
          },
          child: Text('Add'),
        ),
      ],
    );
  }
}