import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController serverAddressController = TextEditingController();
  final storage = AppStorage.instance;

  void init() {
    usernameController.text = storage.read(StorageKey.username) ?? '';
    passwordController.text = storage.read(StorageKey.password) ?? '';
    serverAddressController.text = storage.read(StorageKey.serverAddress) ?? '';
  }

  Future<void> login() async {
    // If controllers are empty, try to read from storage
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      final savedUsername = storage.read(StorageKey.username);
      final savedPassword = storage.read(StorageKey.password);

      if (savedUsername == null || savedPassword == null) {
        emit(LoginError('لطفا نام کاربری و رمز عبور را وارد کنید'));
        return;
      }

      // Use saved values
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

  @override
  Future<void> close() {
    usernameController.dispose();
    passwordController.dispose();
    serverAddressController.dispose();
    return super.close();
  }
}
