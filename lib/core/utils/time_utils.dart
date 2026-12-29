import 'package:intl/intl.dart';

DateTime parseServerTime(String? raw) {
  if (raw == null || raw.isEmpty) return DateTime.now();
  final hasZone = raw.endsWith('Z') ||
      raw.contains('+') ||
      RegExp(r'-\d{2}:\d{2}$').hasMatch(raw);
  return DateTime.parse(hasZone ? raw : '${raw}Z').toLocal();
}

String timeCheck(DateTime date) {
  final diff = DateTime.now().difference(date);

  if (diff.inMinutes < 1) return '방금 전';
  if (diff.inMinutes < 60) return '${diff.inMinutes}분 전';
  if (diff.inHours < 24) return '${diff.inHours}시간 전';
  if (diff.inDays < 7) return '${diff.inDays}일 전';
  if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}주 전';
  return '${(diff.inDays / 30).floor()}개월 전';
}

String brickTime(DateTime date){
  final format = DateFormat('yyyy-MM-dd-HH:mm').format(date);
  return format;
}