/// تبدیل تاریخ میلادی به شمسی (الگوریتم استاندارد جلالی).
/// بدون وابستگی بیرونی تا آفلاین هم کار کند.
library;

const List<String> jalaliMonths = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

/// نام روز هفته بر اساس `DateTime.weekday` (1 = دوشنبه ... 7 = یکشنبه).
const Map<int, String> _weekdayNames = {
  1: 'دوشنبه',
  2: 'سه‌شنبه',
  3: 'چهارشنبه',
  4: 'پنجشنبه',
  5: 'جمعه',
  6: 'شنبه',
  7: 'یکشنبه',
};

const Map<int, String> _weekdayShortNames = {
  1: 'د',
  2: 'س',
  3: 'چ',
  4: 'پ',
  5: 'ج',
  6: 'ش',
  7: 'ی',
};

int _div(int a, int b) => a ~/ b;
int _mod(int a, int b) => a - _div(a, b) * b;

class JalaliDate {
  final int year;
  final int month;
  final int day;

  const JalaliDate(this.year, this.month, this.day);

  factory JalaliDate.fromDateTime(DateTime date) {
    final j = _d2j(_g2d(date.year, date.month, date.day));
    return JalaliDate(j[0], j[1], j[2]);
  }

  String get monthName => jalaliMonths[month - 1];

  /// مثال: «۲۶ آذر ۱۴۰۵»
  String get formatted => '$day $monthName $year';
}

List<int> _jalCal(int jy) {
  const breaks = [
    -61, 9, 38, 199, 426, 686, 756, 818, 1111, 1181, 1210, //
    1635, 2060, 2097, 2192, 2262, 2324, 2394, 2456, 3178,
  ];
  final gy = jy + 621;
  var leapJ = -14;
  var jp = breaks[0];
  var jump = 0;
  for (var i = 1; i < breaks.length; i++) {
    final jm = breaks[i];
    jump = jm - jp;
    if (jy < jm) break;
    leapJ = leapJ + _div(jump, 33) * 8 + _div(_mod(jump, 33), 4);
    jp = jm;
  }
  var n = jy - jp;
  leapJ = leapJ + _div(n, 33) * 8 + _div(_mod(n, 33) + 3, 4);
  if (_mod(jump, 33) == 4 && jump - n == 4) leapJ += 1;

  final leapG = _div(gy, 4) - _div((_div(gy, 100) + 1) * 3, 4) - 150;
  final march = 20 + leapJ - leapG;

  var leap = 0;
  if (jump - n < 6) n = n - jump + _div(jump + 4, 33) * 33;
  leap = _mod(_mod(n + 1, 33) - 1, 4);
  if (leap == -1) leap = 4;

  return [leap, gy, march];
}

int _g2d(int gy, int gm, int gd) {
  var d = _div((gy + _div(gm - 8, 6) + 100100) * 1461, 4) +
      _div(153 * _mod(gm + 9, 12) + 2, 5) +
      gd -
      34840408;
  d = d - _div(_div(gy + 100100 + _div(gm - 8, 6), 100) * 3, 4) + 752;
  return d;
}

List<int> _d2g(int jdn) {
  var j = 4 * jdn + 139361631;
  j = j + _div(_div(4 * jdn + 183187720, 146097) * 3, 4) * 4 - 3908;
  final i = _div(_mod(j, 1461), 4) * 5 + 308;
  final gd = _div(_mod(i, 153), 5) + 1;
  final gm = _mod(_div(i, 153), 12) + 1;
  final gy = _div(j, 1461) - 100100 + _div(8 - gm, 6);
  return [gy, gm, gd];
}

int _j2d(int jy, int jm, int jd) {
  final r = _jalCal(jy);
  return _g2d(r[1], 3, r[2]) + (jm - 1) * 31 - _div(jm, 7) * (jm - 7) + jd - 1;
}

List<int> _d2j(int jdn) {
  final gy = _d2g(jdn)[0];
  var jy = gy - 621;
  final r = _jalCal(jy);
  final jdn1f = _g2d(gy, 3, r[2]);
  var k = jdn - jdn1f;
  if (k >= 0) {
    if (k <= 185) {
      final jm = 1 + _div(k, 31);
      final jd = _mod(k, 31) + 1;
      return [jy, jm, jd];
    } else {
      k -= 186;
    }
  } else {
    jy -= 1;
    k += 179;
    if (r[0] == 1) k += 1;
  }
  final jm = 7 + _div(k, 30);
  final jd = _mod(k, 30) + 1;
  return [jy, jm, jd];
}

/// تاریخ شمسی به شکل «چهارشنبه ۲۶ آذر ۱۴۰۵» (با ارقام فارسی).
String formatJalaliDate(DateTime date, {bool withWeekday = true}) {
  final j = JalaliDate.fromDateTime(date);
  final week = withWeekday ? '${weekdayName(date)} ' : '';
  return '$week${j.day} ${j.monthName} ${j.year}'
      .replaceAllMapped(RegExp(r'[0-9]'), (m) {
    const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    return fa[int.parse(m.group(0)!)];
  });
}

String weekdayName(DateTime date) => _weekdayNames[date.weekday] ?? '';
String weekdayShortName(DateTime date) => _weekdayShortNames[date.weekday] ?? '';
