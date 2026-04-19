import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/logout_repo.dart';
import 'logout_state.dart';


class LogoutCubit extends Cubit<LogoutState> {
  final LogoutRepo repo;

  LogoutCubit({required this.repo}) : super(LogoutInitial());

  Future<void> logout() async {
    try {
      emit(LogoutLoading());
      final response = await repo.logout();
      emit(LogoutSuccess(response));
    } catch (e) {
      emit(LogoutFailure(e.toString()));
    }
  }
}
