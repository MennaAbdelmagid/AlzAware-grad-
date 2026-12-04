import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:provider/provider.dart';
import 'font_size_provider.dart';

class SliderPage extends StatelessWidget {
  const SliderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FontSizeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Font Size",
        style: TextStyle(color: kTextPrimary),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "Preview Text",
              style: const TextStyle(fontSize: 20, color: kTextPrimary),
            ),

            const SizedBox(height: 20),

            Slider(
              value: provider.scale,
              min: 0.5,
              max: 2.0,
              divisions: 15,
              label: provider.scale.toStringAsFixed(2),
              onChanged: (value) {
                provider.updateScale(value);
              },
            ),

            Text("Scale: ${provider.scale.toStringAsFixed(2)}",
            style: TextStyle(color: kTextPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
