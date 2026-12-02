String? validateAuthPassword(String? value, {required bool isLogin}) {
  final password = value ?? '';
  if (password.isEmpty) {
    return 'Нууц үгээ оруулна уу';
  }
  if (isLogin) return null;
  if (password.length < 8) {
    return 'Нууц үг дор хаяж 8 тэмдэгт байх ёстой';
  }
  if (!RegExp(r'[A-Za-zА-Яа-яЁёӨөҮү]').hasMatch(password)) {
    return 'Нууц үг дор хаяж нэг үсэг агуулна';
  }
  if (!RegExp(r'[0-9]').hasMatch(password)) {
    return 'Нууц үг дор хаяж нэг тоо агуулна';
  }
  return null;
}
