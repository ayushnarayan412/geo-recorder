import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geo_recorder/auth_services/firebase_services.dart';
import 'package:geo_recorder/base/show_custom_snackbar.dart';
import 'package:geo_recorder/pages/auth/sign_in_page.dart';
import 'package:geo_recorder/utils/dimensions.dart';
import 'package:geo_recorder/widgets/app_text_field.dart';
import 'package:get/get.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    var nameController = TextEditingController();
    var emailController = TextEditingController();
    var passwordController = TextEditingController();

    void registration() {
      String email = emailController.text.trim();
      String password = passwordController.text.trim();
      String name = nameController.text.trim();
      if (email.isEmpty) {
        showCustomSnackBar("Type in your email", title: "Email");
      } else if (name.isEmpty) {
        showCustomSnackBar("Type in your phone number", title: "Phone number");
      } else if (!GetUtils.isEmail(email)) {
        showCustomSnackBar("Type in a valid email",
            title: "Valid email address");
      } else if (password.isEmpty) {
        showCustomSnackBar("Type in your password", title: "password");
      } else if (password.length < 6) {
        showCustomSnackBar("Password cannot be less than six characters",
            title: "Password");
      } else {
        FirebaseServices.signupUser(email, password, name, context);
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: Dimensions.screenHeight * 0.05,
            ),
            Container(
              width: double.maxFinite,
              margin: const EdgeInsets.only(left: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Hello",
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Sign into your account",
                    style: TextStyle(fontSize: 20, color: Colors.blue[500]),
                  )
                ],
              ),
            ),
            const SizedBox(
              height: 40,
            ),
            AppTextField(
                textEditingController: nameController,
                hintText: "Enter your name",
                icon: Icons.person),
            const SizedBox(
              height: 20,
            ),
            AppTextField(
                textEditingController: emailController,
                hintText: "Email",
                icon: Icons.email),
            const SizedBox(
              height: 20,
            ),
            AppTextField(
                isObscure: true,
                textEditingController: passwordController,
                hintText: "Password",
                icon: Icons.lock),
            const SizedBox(
              height: 40,
            ),
            GestureDetector(
              onTap: () {
                registration();
              },
              child: Container(
                width: Dimensions.screenWidth / 2,
                height: Dimensions.screenHeight / 13,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: const Color(0xff89dad0)),
                child: const Center(
                  child: Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 35, color: Colors.white),
                  ),
                ),
              ),
            ),
            SizedBox(height: Dimensions.screenHeight * 0.05),
            RichText(
                text: TextSpan(
                    recognizer: TapGestureRecognizer()
                      ..onTap = () => Get.to(const SignInPage()),
                    text: "Have an account already?",
                    style: TextStyle(color: Colors.grey[500], fontSize: 20))),
          ],
        ),
      ),
    );
  }
}
