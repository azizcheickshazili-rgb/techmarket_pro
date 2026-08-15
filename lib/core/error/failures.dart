import 'package:equatable/equatable.dart';

/// Représentation "haut niveau" d'une erreur, exposée à la couche
/// presentation. Permet d'afficher des messages utilisateur clairs
/// sans divulguer les détails techniques.
abstract class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Le serveur a rencontré un problème. Réessaie plus tard.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Impossible de lire les données locales.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Pas de connexion internet. Affichage des données hors-ligne si disponibles.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Identifiants invalides.']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Session expirée, merci de te reconnecter.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Une erreur inattendue est survenue.']);
}
