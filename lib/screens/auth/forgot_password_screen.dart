import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../widgets/common_button.dart';

class ForgotPasswordScreen  extends StatefulWidget{
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>_ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {

  final emailController=TextEditingController();

  @override
  Widget build(BuildContext context) {
   return Scaffold(
     appBar: AppBar(
       title: const Text("Forgot Password"),
     ),
     body: Padding(
       padding: const EdgeInsets.all(20),
       child: Column(
         children: [
           const SizedBox(height: 30),
           // CommonTextField(
           //   controller: emailController,
           //   hint: "Enter Email",
           // ),

           const SizedBox(height: 20),

           CommonButton(
             title: "Send Reset Link",
             onTap: () {},
           )
         ],
       ),
     ),
   );
  }

}