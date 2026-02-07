import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geo_recorder/auth_services/firebase_functions.dart';
import 'package:geo_recorder/pages/home/home_page.dart';
import 'package:get/get.dart';

class FirebaseServices {
  static signupUser(
      String email, String password, String name, BuildContext context) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      await FirebaseAuth.instance.currentUser!.updateDisplayName(name);

      await FirebaseAuth.instance.currentUser!.verifyBeforeUpdateEmail(email);

      await FireStoreServices.saveUser(name, email, userCredential.user!.uid);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful')));
      Get.to(const HomePage());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        Fluttertoast.showToast(msg: 'password is too weak');
      } else if (e.code == 'email-already-in-use') {
        Fluttertoast.showToast(msg: 'email already provided');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  static signinUser(String email, String password, BuildContext context) async {
    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      Fluttertoast.showToast(msg: 'login successful');
      Get.to(const HomePage());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        Fluttertoast.showToast(msg: "No user found with this email");
      } else if (e.code == 'wrong-password') {
        Fluttertoast.showToast(msg: 'Incorrect password');
      } else {
        Fluttertoast.showToast(msg: e.message ?? 'Login failed');
      }
    }
  }
}
