import 'package:equatable/equatable.dart';

/// Résumé des étoiles (1 à 5) d'une annonce.
///
/// - [average] : moyenne des notes (0 si personne n'a encore noté) ;
/// - [count] : nombre de votes ;
/// - [myNote] : note donnée par l'utilisateur connecté (`null` s'il n'a pas voté).
class AnnonceRating extends Equatable {
  final double average;
  final int count;
  final int? myNote;

  const AnnonceRating({this.average = 0, this.count = 0, this.myNote});

  static const AnnonceRating empty = AnnonceRating();

  /// Vrai si au moins un utilisateur a noté l'annonce.
  bool get hasVotes => count > 0 || average > 0;

  @override
  List<Object?> get props => [average, count, myNote];
}
