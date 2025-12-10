// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:firebase_storage/firebase_storage.dart' as _i457;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import 'core/services/firebase_module.dart' as _i848;
import 'features/auth/domain/repositories/auth_repository.dart' as _i1015;
import 'features/auth/domain/repositories/auth_repository_impl.dart' as _i549;
import 'features/auth/domain/repositories/spot_repository.dart' as _i376;
import 'features/auth/domain/repositories/spot_repository_impl.dart' as _i659;
import 'features/auth/presentation/bloc/auth_bloc.dart' as _i363;
import 'features/auth/presentation/bloc/spots_bloc.dart' as _i741;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final firebaseModule = _$FirebaseModule();
    gh.lazySingleton<_i59.FirebaseAuth>(() => firebaseModule.firebaseAuth);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => firebaseModule.firestore);
    gh.lazySingleton<_i457.FirebaseStorage>(() => firebaseModule.storage);
    gh.lazySingleton<_i376.ISpotRepository>(
      () => _i659.SpotRepositoryImpl(
        gh<_i974.FirebaseFirestore>(),
        gh<_i457.FirebaseStorage>(),
      ),
    );
    gh.factory<_i741.SpotsBloc>(
      () => _i741.SpotsBloc(gh<_i376.ISpotRepository>()),
    );
    gh.lazySingleton<_i1015.IAuthRepository>(
      () => _i549.AuthRepositoryImpl(gh<_i59.FirebaseAuth>()),
    );
    gh.factory<_i363.AuthBloc>(
      () => _i363.AuthBloc(gh<_i1015.IAuthRepository>()),
    );
    return this;
  }
}

class _$FirebaseModule extends _i848.FirebaseModule {}
