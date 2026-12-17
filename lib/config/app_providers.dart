// import 'package:flutter_bloc/flutter_bloc.dart';

// باید بعدا مثل این نمونه درستش کنم
// class AppProviders {
//   static List<BlocProvider> get providers {
//     return [
//       BlocProvider<AuthCubit>(
//         lazy: false,
//         create: (context) => AuthCubit(
//           authRepository: AuthRepository(dioService: DioService()),
//           appInfoRepository: AppInfoRepository(dioService: DioService()),
//         ),
//       ),
//       BlocProvider<UpdateBloc>(create: (_) => UpdateBloc()),
//       BlocProvider<UserInfoBloc>(
//         create: (_) => UserInfoBloc(
//           storage: GetStorage(),
//           repository: UserInfoRepository(dioService: DioService()),
//         ),
//       ),
//       BlocProvider<FilterBloc>(
//         lazy: false,
//         create: (_) => FilterBloc(
//           getStorage: GetStorage(),
//           repository: FilterRepository(dioService: DioService()),
//         ),
//       ),
//       BlocProvider<CalenderBloc>(
//         lazy: false,
//         create: (_) => CalenderBloc(
//           getStorage: GetStorage(),
//           repository: CalenderRepository(dioService: DioService()),
//         ),
//       ),
//       BlocProvider<SalesSummaryBloc>(
//         create: (context) => SalesSummaryBloc(
//           getStorage: GetStorage(),
//           repository: SalesSummaryRepository(dioService: DioService()),
//           filterBloc: context.read<FilterBloc>(),
//         ),
//       ),
//       BlocProvider<HrOverViewBloc>(
//         create: (context) => HrOverViewBloc(
//           getStorage: GetStorage(),
//           repository: HrOverviewRepository(dioService: DioService()),
//         ),
//       ),
//     ];
//   }
// }
