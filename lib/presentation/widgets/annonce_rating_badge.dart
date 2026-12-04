import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mips/domain/domain.dart';
import 'package:mips/presentation/configurations/colors_list.dart';

/// Note compacte pour les cartes de liste : `★ 4,5 (12)`.
///
/// Sans vote, l'étoile est vide et grisée (`☆ 0`), pour que la place de la
/// note reste identique d'une carte à l'autre.
class AnnonceRatingBadge extends StatelessWidget {
  final AnnonceRating rating;
  final double fontSize;

  const AnnonceRatingBadge({
    super.key,
    required this.rating,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasVotes = rating.hasVotes;
    final Color color = hasVotes ? tertiaryColor : Colors.grey.shade500;
    final String average = NumberFormat(
      '0.0',
      Localizations.localeOf(context).toString(),
    ).format(rating.average);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          hasVotes ? Icons.star : Icons.star_border,
          size: fontSize + 3,
          color: color,
        ),
        const SizedBox(width: 2),
        Text(
          hasVotes ? average : '0',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: hasVotes ? FontWeight.w700 : FontWeight.w500,
            color: hasVotes ? Colors.black87 : Colors.grey.shade600,
          ),
        ),
        if (hasVotes)
          Text(
            ' (${rating.count})',
            style: TextStyle(
              fontSize: fontSize - 1,
              color: Colors.grey.shade600,
            ),
          ),
      ],
    );
  }
}
