import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/quote_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Map<String, double> _monthlyRevenue(List quotes) {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateFormat('MMM').format(DateTime(now.year, now.month - (5 - i), 1)));
    final map = { for (var m in months) m: 0.0 };
    for (var q in quotes) {
      final dt = DateTime.fromMillisecondsSinceEpoch(q.createdAt);
      final key = DateFormat('MMM').format(dt);
      if (map.containsKey(key)) map[key] = map[key]! + q.grandTotal;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<QuoteProvider>(context);
    final saved = prov.savedQuotes;
    final totalRevenue = saved.fold(0.0, (s, q) => s + q.grandTotal);
    final totalQuotes = saved.length;
    final draftCount = saved.where((q) => q.status == 'Draft').length;
    final sentCount = saved.where((q) => q.status == 'Sent').length;
    final acceptedCount = saved.where((q) => q.status == 'Accepted').length;
    final monthly = _monthlyRevenue(saved);
    final months = monthly.keys.toList();
    final values = monthly.values.toList();
    final maxY = (values.isEmpty ? 100.0 : values.reduce((a,b)=> a>b?a:b) * 1.2).clamp(100.0, double.infinity);
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
        Row(children: [
          _card('Total Revenue', fmt.format(totalRevenue)),
          const SizedBox(width: 8),
          _card('Total Quotes', '$totalQuotes'),
          const SizedBox(width: 8),
          _card('Draft', '$draftCount'),
          const SizedBox(width: 8),
          _card('Accepted', '$acceptedCount'),
        ]),
        const SizedBox(height: 18),
        Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Monthly Revenue (last 6 months)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox(height: 200, child: BarChart(BarChartData(
            gridData: FlGridData(show: true),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(leftTitles: AxisTitles(sideTitles: SideTitles(showTitles:true, reservedSize:40)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles:true, getTitlesWidget: (v, meta){ final idx = v.toInt(); if (idx < 0 || idx >= months.length) return const SizedBox(); return SideTitleWidget(child: Text(months[idx]), axisSide: meta.axisSide);}))),
            barGroups: List.generate(values.length, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: values[i], width: 18, color: Colors.blueAccent)])),
            maxY: maxY,
          ))),
          const SizedBox(height: 8),
          const Text('Recent Quotes', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ...saved.take(5).map((q) => ListTile(title: Text(q.clientName.isEmpty ? 'Untitled' : q.clientName), subtitle: Text('${q.status} • ${DateFormat('yyyy-MM-dd').format(DateTime.fromMillisecondsSinceEpoch(q.createdAt))}'), trailing: Text(fmt.format(q.grandTotal)))),
        ]))),
      ])),
    );
  }

  Widget _card(String title, String value) {
    return Expanded(child: Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10), child: Column(children: [Text(title, style: TextStyle(color: Colors.grey[700])), const SizedBox(height: 8), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]))));
  }
}
