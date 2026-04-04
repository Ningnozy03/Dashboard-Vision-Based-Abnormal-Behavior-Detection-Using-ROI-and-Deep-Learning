import 'package:flutter/material.dart';
import 'package:gate_mobile/widgets/digital_ptz_view.dart';
import '../widgets/ai_stream_view.dart';
import '../widgets/event_timeline.dart';
import '../config.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _reloadKey = 0; // ใช้บังคับรีโหลด widget ที่สตรีม

  Future<void> _openServerSettings() async {
    final controller = TextEditingController(text: AppConfig.baseUrl);

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('ตั้งค่า Server'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'เช่น http://1111.111.0.101:8000',
              labelText: 'Base URL',
            ),
            keyboardType: TextInputType.url,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('บันทึก'),
            ),
          ],
        );
      },
    );

    if (result == null || result.isEmpty) return;

    final normalized = _normalizeBaseUrl(result);
    if (normalized == null) {
      _showSnack('รูปแบบ URL ไม่ถูกต้อง (ต้องมี http:// และ :port)');
      return;
    }

    await AppConfig.setBaseUrl(normalized);

    // รีโหลดหน้าที่ใช้ URL
    setState(() => _reloadKey++);

    _showSnack('เปลี่ยน Server เป็น $normalized แล้ว');
  }

  String? _normalizeBaseUrl(String input) {
    var s = input.trim();

    // กันเผลอใส่ท้ายด้วย /
    if (s.endsWith('/')) s = s.substring(0, s.length - 1);

    // ต้องขึ้นต้นด้วย http:// หรือ https://
    final isHttp = s.startsWith('http://') || s.startsWith('https://');
    if (!isHttp) return null;

    // ต้องมี :port (เช่น :8000) สำหรับโปรเจคนี้
    final uri = Uri.tryParse(s);
    if (uri == null || uri.host.isEmpty || uri.port == 0) return null;

    return s;
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openServerSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          // สำคัญ: ใส่ Key เพื่อบังคับให้ MJPEG widget รีโหลดเมื่อ _reloadKey เปลี่ยน
          Expanded(child: AiStreamView(key: ValueKey('stream_$_reloadKey'))),
          Expanded(child: EventTimeline(key: ValueKey('events_$_reloadKey'))),
        ],
      ),
    );
  }
}
