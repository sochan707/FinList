import 'package:flutter/widgets.dart';

class PetScreen extends StatelessWidget {
  const PetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text("This is pet page")
        ],
      ),
    );
  }
}