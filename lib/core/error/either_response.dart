import 'package:fpdart/fpdart.dart';
import 'app_failure.dart';

typedef EitherResponse<T> = Either<AppFailure, T>;
