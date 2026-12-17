/// ابزارهای قالب‌بندی اعداد و متن فارسی.
library;

const List<String> _faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// ارقام لاتین را به فارسی تبدیل می‌کند.
String toFa(Object? value) {
  final text = value?.toString() ?? '';
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    final code = rune - 48; // '0'
    if (code >= 0 && code <= 9) {
      buffer.write(_faDigits[code]);
    } else {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

/// ارقام فارسی/عربی و فاصله‌های اضافه را برای ورودی‌ها یکدست می‌کند.
String normalizeDigits(String input) {
  var result = input.trim();
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  const ar = '٠١٢٣٤٥٦٧٨٩';
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
  }
  return result;
}

/// مثال: ۸۵ => «۱ ساعت و ۲۵ دقیقه»
String formatMinutes(int minutes) {
  if (minutes <= 0) return '۰ دقیقه';
  if (minutes < 60) return '${toFa(minutes)} دقیقه';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (m == 0) return '${toFa(h)} ساعت';
  return '${toFa(h)} ساعت و ${toFa(m)} دقیقه';
}

/// مثال: 2.34 => «۲٫۳ کیلومتر»
String formatKm(double km) {
  if (km >= 100) return '${toFa(km.toStringAsFixed(0))} کیلومتر';
  if (km >= 10) return '${toFa(km.toStringAsFixed(1))} کیلومتر';
  return '${toFa(km.toStringAsFixed(1).replaceAll('.', '٫'))} کیلومتر';
}

/// مثال: «۰۸:۳۰»
String formatClock(DateTime time) {
  final h = time.hour.toString().padLeft(2, '0');
  final m = time.minute.toString().padLeft(2, '0');
  return toFa('$h:$m');
}

/// سلام مناسب ساعت روز.
String greetingFor(DateTime now) {
  final h = now.hour;
  if (h >= 5 && h < 12) return 'صبح بخیر';
  if (h >= 12 && h < 17) return 'وقت بخیر';
  if (h >= 17 && h < 21) return 'شب بخیر';
  return 'شب بخیر';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
