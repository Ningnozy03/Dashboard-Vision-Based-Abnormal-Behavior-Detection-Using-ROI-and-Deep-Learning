import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'package:gate_mobile/pages/event_detail_page.dart';

class EventTimeline extends StatefulWidget {
  const EventTimeline({super.key});

  @override
  State<EventTimeline> createState() => _EventTimelineState();
}

class _EventTimelineState extends State<EventTimeline> {
  // ✅ ตอนนี้ /events ส่งเป็น List<dict> ไม่ใช่ List<String>
  List<Map<String, dynamic>> events = [];
  Timer? _timer;

  // ✅ ถ้ารันบนมือถือ/emu ให้เปลี่ยนเป็น IP เครื่องพีซี เช่น 192.168.0.109
  final String eventsUrl = AppConfig.eventsUrl;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEvents();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _loadEvents());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadEvents() async {
    if (_loading) return;
    _loading = true;

    try {
      final res = await http.get(Uri.parse(eventsUrl));
      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);

        // data: List<dynamic> -> List<Map<String,dynamic>>
        final newEvents =
            data.map((e) => Map<String, dynamic>.from(e as Map)).toList();

        if (!mounted) return;

        // ลด rebuild ถ้าข้อมูลเหมือนเดิม (เทียบด้วย key สำคัญ)
        final sigOld = events
            .map((e) => "${e["timestamp"]}|${e["clip_path"]}")
            .join(",");
        final sigNew = newEvents
            .map((e) => "${e["timestamp"]}|${e["clip_path"]}")
            .join(",");
        if (sigOld == sigNew) {
          _error = null;
          _loading = false;
          return;
        }

        setState(() {
          events = newEvents;
          _error = null;
        });
      } else {
        if (!mounted) return;
        setState(() => _error = "HTTP ${res.statusCode}");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = "Load failed: $e");
    } finally {
      _loading = false;
    }
  }

  IconData _iconForCls(String cls) {
    final s = cls.toLowerCase();
    if (s.contains("person")) return Icons.person;
    if (s.contains("car") ||
        s.contains("vehicle") ||
        s.contains("truck") ||
        s.contains("bus")) {
      return Icons.directions_car;
    }
    return Icons.warning;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child:
          events.isEmpty
              ? Center(
                child: Text(
                  _error ?? "No events",
                  style: const TextStyle(color: Colors.white54),
                ),
              )
              : ListView.separated(
                itemCount: events.length,
                separatorBuilder:
                    (_, __) => const Divider(height: 1, color: Colors.white12),
                itemBuilder: (context, i) {
                  final e = events[i];

                  final ts = (e["timestamp"] ?? "").toString();
                  final cls = (e["class"] ?? e["cls"] ?? "unknown").toString();
                  final elapsed =
                      (e["elapsed_sec"] ?? e["duration_sec"] ?? "").toString();
                  final clip = (e["clip_path"] ?? "").toString();
                  final snap =
                      (e["snapshot_path"] ?? e["image_path"] ?? "").toString();

                  final title = [
                    ts,
                    cls,
                    elapsed.isNotEmpty ? "${elapsed}s" : null,
                  ].whereType<String>().where((x) => x.isNotEmpty).join(" | ");

                  return ListTile(
                    leading: Icon(_iconForCls(cls), color: Colors.orange),
                    title: Text(
                      title,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      (e["clip_path"] ?? e["snapshot_path"] ?? "").toString(),
                      style: const TextStyle(color: Colors.white54),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailPage(event: e),
                        ),
                      );
                    },
                  );
                },
              ),
    );
  }
}
