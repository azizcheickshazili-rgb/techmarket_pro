import 'package:fpdart/fpdart.dart';
import '../error/failures.dart';

/// Alias pratique : soit un [Failure] (Left), soit une valeur de type [T] (Right).
/// Force le code appelant à traiter explicitement le cas d'échec plutôt que
/// de laisser filer des exceptions non gérées jusqu'à l'UI.
typedef Result<T> = Either<Failure, T>;
