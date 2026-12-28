/// مذهب حساب وقت العصر.
enum AsrMadhab {
  /// الجمهور (الشافعية والمالكية والحنابلة): ظل الشيء مثله بعد ظل الزوال.
  standard(shadowLength: 1),

  /// الحنفية: ظل الشيء مثليه بعد ظل الزوال.
  hanafi(shadowLength: 2);

  const AsrMadhab({required this.shadowLength});

  /// طول الظل منسوبًا إلى طول الشيء.
  final double shadowLength;
}
