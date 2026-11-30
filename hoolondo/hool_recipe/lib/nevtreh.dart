import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart';
import 'package:lottie/lottie.dart';
import 'main.dart';
import 'zagvar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'ogogdol.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool showPassword = false;
  bool isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  // Rive Controller болон Inputs
  StateMachineController? _controller;
  SMIInput<bool>? _isFocus;
  SMIInput<bool>? _isPrivateField;
  SMIInput<double>? _numLook;
  SMIInput<bool>? _successTrigger;
  SMIInput<bool>? _failTrigger;

  final String stateMachineName = "Login Machine";

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Rive файл ачаалагдах үед input-уудыг холбох
  void _onRiveInit(Artboard artboard) {
    final controller =
        StateMachineController.fromArtboard(artboard, stateMachineName);
    if (controller != null) {
      artboard.addController(controller);
      _controller = controller;
      _isFocus = controller.findInput<bool>('isFocus');
      _isPrivateField = controller.findInput<bool>('isPrivateField');
      _numLook = controller.findInput<double>('numLook');
      _successTrigger = controller.findInput<bool>('successTrigger');
      _failTrigger = controller.findInput<bool>('failTrigger');
    }
  }

  void _onFocusChanged(bool hasFocus, {bool isPassword = false}) {
    _isFocus?.value = hasFocus;
    _isPrivateField?.value = isPassword;
  }

  void _onTextChanged(String value, {bool isPassword = false}) {
    if (isPassword) {
      _isPrivateField?.value = true;
    } else {
      _numLook?.value = value.length.toDouble() * 2;
    }
  }

  // Товч дарахад ажиллах логик
  void submit() async {
    if (!_formKey.currentState!.validate()) {
      _failTrigger?.value = true; // Алдаа гарвал уурлах анимаци
      return;
    }

    final phone = phoneController.text.trim().replaceAll(' ', '');
    final password = passwordController.text;

    bool ok;
    String error;
    if (isLogin) {
      // Lottie-г зөвхөн нэвтрэх хүсэлт явж буй үед харуулна
      setState(() => isLoading = true);
      ok = await ApiService.login(phone, password);
      error = 'Дугаар эсвэл нууц үг буруу байна';
    } else {
      // Backend username, email, password хүлээдэг тул дугаараас имэйл үүсгэнэ
      ok = await ApiService.register(
        phone,
        '$phone@amttai.app',
        password,
      );
      error = 'Бүртгэл үүсгэж чадсангүй. Энэ дугаар бүртгэлтэй байж магадгүй';
    }

    if (!mounted) return;

    if (!ok) {
      setState(() => isLoading = false);
      // Rive дахин ачаалагдсаны дараа уурлах анимаци
      Future.delayed(const Duration(milliseconds: 400), () {
        _failTrigger?.value = true;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    if (!isLogin) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', nameController.text);

      _successTrigger?.value = true;
      setState(() {
        isLoading = false;
        isLogin = true;
        showPassword = false;
        passwordController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Бүртгэл амжилттай үүслээ. Одоо нэвтэрнэ үү.')),
      );
      return;
    }

    // Нэр, дугаарыг утсанд хадгална
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_phone', phone);
    await MockStore.loadPersisted(phone);

    _successTrigger?.value = true;
    await Future.delayed(const Duration(milliseconds: 1500));

    // Үндсэн хуудас руу шилжих
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Shell()),
    );
  }

  // Lottie ачаалах анимаци харуулах функц
  Widget buildLoading() {
    return Center(
      child: Lottie.asset(
        'assets/animation/Spoon_Loader.json',
        width: 150,
        height: 150,
        fit: BoxFit.fill,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Буцах',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 25),
            child: isLoading
                ? buildLoading()
                : Column(
                    children: [
                      // --- RIVE ТЕДДИ АНИМАЦИ ---
                      SizedBox(
                        height: 200,
                        child: RiveAnimation.asset(
                          'assets/13321-25212-auth-teddy.riv',
                          onInit: _onRiveInit,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Form card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(23),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 20,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isLogin ? 'Тавтай морил!' : 'Бүртгэл үүсгэх',
                                style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.ink),
                              ),
                              const SizedBox(height: 20),

                              // Хэрэв бүртгүүлэх горимд байвал "Нэр" хэсэг гарч ирнэ
                              if (!isLogin) ...[
                                TextFormField(
                                  controller: nameController,
                                  decoration: InputDecoration(
                                    hintText: 'Таны нэр',
                                    prefixIcon:
                                        const Icon(Icons.person_outline),
                                    filled: true,
                                    fillColor: AppColors.bg,
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(15),
                                        borderSide: BorderSide.none),
                                  ),
                                  validator: (v) =>
                                      (!isLogin && (v == null || v.isEmpty))
                                          ? 'Нэрээ оруулна уу'
                                          : null,
                                ),
                                const SizedBox(height: 18),
                              ],

                              // Утасны дугаар input
                              Focus(
                                onFocusChange: (hasFocus) => _onFocusChanged(
                                    hasFocus,
                                    isPassword: false),
                                child: TextFormField(
                                  controller: phoneController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(8),
                                  ],
                                  onChanged: (v) =>
                                      _onTextChanged(v, isPassword: false),
                                  decoration: InputDecoration(
                                    hintText: 'Утасны дугаар',
                                    prefixIcon:
                                        const Icon(Icons.phone_outlined),
                                    filled: true,
                                    fillColor: AppColors.bg,
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(15),
                                        borderSide: BorderSide.none),
                                  ),
                                  validator: (v) {
                                    final digits = v?.replaceAll(' ', '') ?? '';
                                    if (digits.isEmpty) {
                                      return 'Дугаараа оруулна уу';
                                    }
                                    if (digits.length != 8) {
                                      return 'Утасны дугаар 8 оронтой байх ёстой';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Нууц үг input
                              Focus(
                                onFocusChange: (hasFocus) =>
                                    _onFocusChanged(hasFocus, isPassword: true),
                                child: TextFormField(
                                  controller: passwordController,
                                  obscureText: !showPassword,
                                  keyboardType: TextInputType.visiblePassword,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(64),
                                  ],
                                  onChanged: (v) =>
                                      _onTextChanged(v, isPassword: true),
                                  decoration: InputDecoration(
                                    hintText: 'Нууц үг',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      icon: Icon(showPassword
                                          ? Icons.visibility
                                          : Icons.visibility_off),
                                      onPressed: () => setState(
                                          () => showPassword = !showPassword),
                                    ),
                                    filled: true,
                                    fillColor: AppColors.bg,
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(15),
                                        borderSide: BorderSide.none),
                                  ),
                                  validator: (v) {
                                    final password = v ?? '';
                                    if (password.length < 6) {
                                      return 'Нууц үг дор хаяж 6 тэмдэгт байх ёстой';
                                    }
                                    final allowedPassword = RegExp(
                                        r'''^[A-Za-zА-Яа-яЁёӨөҮү0-9 !@#\$%\^&*()_+\-=\[\]\{\};:'",.<>/?\\|`~]+$''');
                                    if (!allowedPassword.hasMatch(password)) {
                                      return 'Нууц үг англи/монгол үсэг, тоо, тусгай тэмдэгт агуулна';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 25),

                              // Нэвтрэх / Бүртгүүлэх үндсэн товч
                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: FilledButton(
                                  onPressed: submit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15)),
                                  ),
                                  child: Text(
                                      isLogin ? 'Нэвтрэх' : 'Бүртгүүлэх',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800)),
                                ),
                              ),
                              const SizedBox(height: 15),

                              // Нэвтрэх болон Бүртгүүлэх хооронд шилжүүлэх товч
                              Center(
                                child: TextButton(
                                  onPressed: () {
                                    setState(() {
                                      isLogin = !isLogin;
                                    });
                                  },
                                  child: Text(
                                    isLogin
                                        ? 'Бүртгэлгүй юу? Бүртгүүлэх'
                                        : 'Аль хэдийн бүртгэлтэй юу? Нэвтрэх',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
