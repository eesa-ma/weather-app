import 'package:flutter/material.dart';

//weather forecast cards
class HourlyforecastItem extends StatelessWidget {
  final String time;
  final IconData icon;
  final String temperature;
  const HourlyforecastItem({
    super.key,
    required this.time,
    required this.icon,
    required this.temperature,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          width: 100,
          child: Column(
            spacing: 8,
            children: [
              Text(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                time,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Icon(icon, size: 32),
              Text(temperature),
            ],
          ),
        ),
      ),
    );
  }
}
