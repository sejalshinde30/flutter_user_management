import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../widgets/custom_textfield.dart';

class UserDetailScreen extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> data;

  const UserDetailScreen({super.key, required this.userId, required this.data});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.data['name']);
    emailController = TextEditingController(text: widget.data['email']);
    phoneController = TextEditingController(text: widget.data['phone']);
  }

  void updateUser() async {
    setState(() => loading = true);
    try {
      await _firestore.collection("users").doc(widget.userId).update({
        "name": nameController.text.trim(),
        "email": emailController.text.trim(),
        "phone": phoneController.text.trim(),
      });
      Fluttertoast.showToast(msg: "User Updated Successfully!");
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
    setState(() => loading = false);
  }

  void deleteUser() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("No")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Yes")),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => loading = true);
    try {
      await _firestore.collection("users").doc(widget.userId).delete();
      Fluttertoast.showToast(msg: "User Deleted!");
      Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("User Details")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(controller: nameController, label: "Name"),
            const SizedBox(height: 16),
            CustomTextField(controller: emailController, label: "Email"),
            const SizedBox(height: 16),
            CustomTextField(controller: phoneController, label: "Phone"),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: loading ? null : updateUser,
                  child: const Text("Update"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: loading ? null : deleteUser,
                  child: const Text("Delete"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
