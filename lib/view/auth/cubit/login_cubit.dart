import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'login_state.dart';

/// فرم ورود، ذخیرهٔ نشانی سرور و وضعیت ورود کاربر را مدیریت می‌کند.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController serverAddressController = TextEditingController();
  final storage = AppStorage.instance;

  /// فرم را با اطلاعات ذخیره‌شده روی دستگاه پر می‌کند.
  void init() {
    usernameController.text = storage.read(StorageKey.username) ?? '';
    passwordController.text = storage.read(StorageKey.password) ?? '';
    serverAddressController.text = storage.read(StorageKey.serverAddress) ?? '';
  }

  /// درخواست ورود را می‌فرستد؛ پس از پاسخ موفق، توکن و اطلاعات ورود را ذخیره می‌کند.
  Future<void> login() async {
    // اگر فیلدی خالی باشد، از اطلاعات ذخیره‌شده استفاده می‌کنیم.
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      final savedUsername = storage.read(StorageKey.username);
      final savedPassword = storage.read(StorageKey.password);

      if (savedUsername == null || savedPassword == null) {
        emit(LoginError('لطفا نام کاربری و رمز عبور را وارد کنید'));
        return;
      }

      // فیلدهای فرم را با اطلاعات ذخیره‌شده پر می‌کنیم.
      usernameController.text = savedUsername;
      passwordController.text = savedPassword;
    }

    emit(LoginLoading());

    try {
      final username = usernameController.text;
      final password = passwordController.text;
      final response = await DioService().postMetode({
        'username': username,
        'password': password,
      }, ApiUrlConstant.login);

      if (response.statusCode == 200) {
        await storage.writeAll({
          StorageKey.token: response.data['access_token'] as String,
          StorageKey.username: username,
          StorageKey.password: password,
        });
        emit(LoginSuccess());
      } else {
        emit(LoginError(response.statusMessage ?? 'خطای ناشناخته'));
      }
    } catch (e) {
      emit(LoginError(e.toString()));
    }
  }

  /// نشانی غیرخالی را ذخیره می‌کند تا درخواست‌ها به همان سرور فرستاده شوند.
  Future<void> saveServerAddress() async {
    final server = serverAddressController.text.trim();
    if (server.isEmpty) {
      emit(LoginError('لطفاً آدرس سرور را وارد کنید'));
      return;
    }
    try {
      await storage.write(StorageKey.serverAddress, server);
    } catch (_) {
      emit(LoginError('ذخیرهٔ آدرس سرور انجام نشد'));
    }
  }

  /// پیش از بستن کیوبیت، کنترلرهای فیلدهای ورود را آزاد می‌کند.
  @override
  Future<void> close() {
    usernameController.dispose();
    passwordController.dispose();
    serverAddressController.dispose();
    return super.close();
  }
}
