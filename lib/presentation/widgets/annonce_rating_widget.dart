import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mips/common/common.dart';
import 'package:mips/domain/domain.dart';
import 'package:mips/presentation/configurations/colors_list.dart';
import 'package:mips/presentation/configurations/extension_for_localization.dart';
import 'package:mips/presentation/presentation.dart';
import 'package:mips/presentation/routes/route.dart';
import 'package:mips/presentation/widgets/message_displayer_utils.dart';

/// Étoiles d'une annonce dans l'écran de détail :
/// moyenne (ex: ★★★★☆ 4,5 (12)) et bouton « Donner une note ».
///
/// Toucher le bouton ouvre une petite feuille avec 5 étoiles à choisir puis
/// « Confirmer ». La note est envoyée via [RateAnnonceEvent].
class AnnonceRatingWidget extends StatelessWidget {
  final Annonce annonce;

  const AnnonceRatingWidget({super.key, required this.annonce});

  Future<void> _onRate(BuildContext context) async {
    final appState = context.read<AppBloc>().state;
    if (!appState.isLogged) {
      MessageDisplayerUtils.showAuthRequiredDialog(
        context,
        GoRouterState.of(context).uri.toString().startsWith(RoutesNames.login),
      );
      return;
    }

    final annonceBloc = context.read<AnnonceBloc>();
    final int? note = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _RatingSheet(initial: annonce.rating.myNote ?? 0),
    );
    if (note != null) {
      annonceBloc.add(RateAnnonceEvent(id: annonce.id, note: note));
    }
  }

  @override
  Widget build(BuildContext context) {
    final rating = annonce.rating;
    final appState = context.read<AppBloc>().state;
    final bool isOwner =
        appState.isLogged &&
        appState.user != null &&
        appState.user!.id == annonce.authorID;
    final String average = NumberFormat(
      '0.0',
      Localizations.localeOf(context).toString(),
    ).format(rating.average);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: smallPadding,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Stars(value: rating.average, size: 20),
            const SizedBox(width: mediumPadding),
            if (rating.hasVotes)
              Text.rich(
                TextSpan(
                  text: average,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  children: [
                    TextSpan(
                      text: '  (${rating.count})',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                context.appLoc.no_rating_yet,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
          ],
        ),
        if (!isOwner)
          TextButton.icon(
            onPressed: () => _onRate(context),
            style: TextButton.styleFrom(
              foregroundColor: tertiaryColor,
              visualDensity: VisualDensity.compact,
            ),
            icon: Icon(
              rating.myNote != null ? Icons.star : Icons.star_outline,
              size: 18,
            ),
            label: Text(
              context.appLoc.rate_annonce,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

/// Cinq étoiles en lecture seule (étoile pleine, demi ou vide).
class _Stars extends StatelessWidget {
  final double value;
  final double size;

  const _Stars({required this.value, required this.size});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final int position = index + 1;
        final IconData icon = value >= position
            ? Icons.star
            : (value >= position - 0.5 ? Icons.star_half : Icons.star_border);
        return Icon(icon, size: size, color: tertiaryColor);
      }),
    );
  }
}

/// Feuille de notation : 5 grosses étoiles, puis « Confirmer ».
class _RatingSheet extends StatefulWidget {
  final int initial;

  const _RatingSheet({required this.initial});

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  late int _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          largePadding,
          0,
          largePadding,
          largePadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.appLoc.your_rating,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: largePadding),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final int position = index + 1;
                return IconButton(
                  onPressed: () => setState(() => _selected = position),
                  iconSize: 42,
                  icon: Icon(
                    _selected >= position ? Icons.star : Icons.star_border,
                    color: tertiaryColor,
                  ),
                );
              }),
            ),
            const SizedBox(height: largePadding),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selected == 0
                    ? null
                    : () => Navigator.of(context).pop(_selected),
                style: FilledButton.styleFrom(backgroundColor: tertiaryColor),
                child: Text(context.appLoc.confirm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
