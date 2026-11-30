import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class RoleSelectionScreen extends StatelessWidget{
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Select Role"),
      ),
      body: Padding(
          padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            roleCard(
              title:"Sales Executive",
              subtitle:"Manage customers and projects",
              icon:Icons.person,
            ),
            const SizedBox(height: 20),
            roleCard(
              title:"Sales Executive",
              subtitle:"Manage overall system",
              icon:Icons.person,
            ),
          ],
        ),
      ),
    );
  }
  Widget roleCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {

    return Container(

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
          )
        ],
      ),

      child: Row(

        children: [

          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.deepPurple.withOpacity(0.1),

            child: Icon(
              icon,
              color: Colors.deepPurple,
            ),
          ),

          const SizedBox(width: 15),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(subtitle)
            ],
          )
        ],
      ),
    );
  }
}
