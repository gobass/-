import 'package:flutter/material.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إحصائياتي')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text('رسم بياني للنشاط (قريبًا)', style: TextStyle(fontSize: 20)),
            SizedBox(height: 32),
            // TODO: أضف رسم بياني حقيقي باستخدام charts_flutter أو fl_chart
          ],
        ),
      ),
    );
  }
} 