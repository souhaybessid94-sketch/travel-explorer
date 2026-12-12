import 'package:flutter/material.dart';

class FlagImage extends StatelessWidget {
  final String url;
  final double? height;
  const FlagImage({super.key, required this.url, this.height});

  @override
  Widget build(BuildContext context) {
     return Image.network(
        key: ValueKey(url),
   url,
   height: height,
   fit: BoxFit.contain,
  
   errorBuilder: (_, __, ___) =>
       SizedBox(height: height, child: const Icon(Icons.flag)),
 );
  }
}
