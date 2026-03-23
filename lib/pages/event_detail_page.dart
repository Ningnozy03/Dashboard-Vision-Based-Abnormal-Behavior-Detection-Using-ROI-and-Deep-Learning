import 'package:flutter/material.dart';
import 'package:gate_mobile/config.dart';
import '../widgets/network_clip_player.dart';

class EventDetailPage extends StatefulWidget {
  final Map<String, dynamic> event;
  const EventDetailPage({super.key, required this.event});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  String? _toFileUrl(String? rawPath) {
    if (rawPath == null || rawPath.trim().isEmpty) return null;

    // รับได้ทั้ง "outputs/events/xxx.jpg" หรือ "events/xxx.jpg" หรือ path แบบ \ ของ Windows
    var p = rawPath.replaceAll("\\", "/").trim();

    // ตัด "outputs/" ออก เพราะ API /files serve จากโฟลเดอร์ outputs อยู่แล้ว
    if (p.startsWith("outputs/")) {
      p = p.substring("outputs/".length);
    }

    // กันพลาด path เริ่มด้วย /
    p = p.replaceFirst(RegExp(r'^/+'), '');

    return "${AppConfig.baseUrl}/files/$p";
  }

  @override
  Widget build(BuildContext context) {
    final ts = (widget.event["timestamp"] ?? "").toString();
    final cls =
        (widget.event["class"] ?? widget.event["cls"] ?? "unknown").toString();
    final elapsed = (widget.event["elapsed_sec"] ?? "").toString();

    final snapUrl = _toFileUrl(widget.event["snapshot_path"]?.toString());
    final clipUrl = _toFileUrl(widget.event["clip_path"]?.toString());

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text("$cls | $ts")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              [
                if (ts.isNotEmpty) "เวลา: $ts",
                "ประเภท: $cls",
                if (elapsed.isNotEmpty) "อยู่ใน ROI: ${elapsed}s",
              ].join("\n"),
              style: const TextStyle(color: Colors.white),
            ),
          ),

          const SizedBox(height: 12),

          // Snapshot
          Text(
            "Snapshot",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                (snapUrl == null)
                    ? const Center(
                      child: Text(
                        "No snapshot",
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                    : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        snapUrl,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => const Center(
                              child: Text(
                                "โหลดรูปไม่ได้",
                                style: TextStyle(color: Colors.white54),
                              ),
                            ),
                      ),
                    ),
          ),

          const SizedBox(height: 16),

          // Clip
          Text(
            "Clip",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                (clipUrl == null)
                    ? const Center(
                      child: Text(
                        "No clip",
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                    : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: NetworkClipPlayer(url: clipUrl),
                    ),
          ),

          const SizedBox(height: 12),

          // debug URLs (ช่วย debug ตอนแรก)
          if (snapUrl != null)
            Text(
              "snap: $snapUrl",
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          if (clipUrl != null)
            Text(
              "clip: $clipUrl",
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
        ],
      ),
    );
  }
}
