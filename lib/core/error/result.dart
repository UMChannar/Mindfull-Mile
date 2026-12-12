import 'package:mindful_mile/core/error/exceptions.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/utils/app_logger.dart';

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

Future<Result<T>> guard<T>(Future<T> Function() action) async {
  try {
    return Ok(await action());
  } on ValidationException catch (e, st) {
    AppLogger.error('Validation error', error: e, stackTrace: st);
    return Err(ValidationFailure(e.message));
  } on CacheException catch (e, st) {
    AppLogger.error('Cache error', error: e, stackTrace: st);
    return Err(CacheFailure(e.message));
  } on AudioException catch (e, st) {
    AppLogger.error('Audio error', error: e, stackTrace: st);
    return Err(AudioFailure(e.message));
  } catch (e, st) {
    AppLogger.error('Unexpected error', error: e, stackTrace: st);
    return const Err(
      UnexpectedFailure('Something went wrong. Please try again.'),
    );
  }
}
