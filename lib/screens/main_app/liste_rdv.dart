import 'package:flutter/material.dart';
import 'package:resachev_client/models/reservation.dart';
import 'package:resachev_client/services/api/gestionReserv/reservation_api.dart';
import 'package:resachev_client/widgets/reservation/card_reserv.dart';

// Écran affichant la liste des rendez-vous
class ListeRdv extends StatefulWidget {
  const ListeRdv({super.key});

  @override
  State<ListeRdv> createState() => _ListeRdvState();
}

class _ListeRdvState extends State<ListeRdv> {
  // Résultat (futur) de l'appel à l'API, utilisé par le FutureBuilder
  late Future<List<Reservation>> _futureReservations;

  // Filtre de date choisi : 0 = tous, 1 = aujourd'hui, 2 = à venir, 3 = passés
  int filtreRdv = 0;
  // Texte saisi dans le champ de recherche
  String rechercheAct = '';
  // Plage de dates choisie (null = pas de plage)
  DateTimeRange? plageDates;
  // Contrôleur du champ de recherche (permet de le vider lors de la réinitialisation)
  final TextEditingController _rechercheController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Appel à l'API dès l'ouverture de l'écran
    _futureReservations = ReservationApi.listerReservations();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  // Relance l'appel à l'API (tirer vers le bas ou bouton « Réessayer »)
  Future<void> _rafraichir() async {
    setState(() {
      _futureReservations = ReservationApi.listerReservations();
    });
    await _futureReservations;
  }

  // Applique les filtres (date, plage de dates, recherche) et renvoie une nouvelle liste
  List<Reservation> filtrageReservation(List<Reservation> reservations) {
    List<Reservation> reservationsFiltrees = [];
    final maintenant = DateTime.now();
    if (reservations.isEmpty) {
      return [];
    }
    if (reservations.isNotEmpty) {
      reservationsFiltrees = reservations.where((reservation) {
        final date = reservation.datedebut;

        if (date == null) return false;

        final dateOnly = DateTime(
          date.year,
          date.month,
          date.day,
        );

        final nowOnly = DateTime(
          maintenant.year,
          maintenant.month,
          maintenant.day,
        );

        final correspondRecherche = (reservation.prestation ?? '')
            .toLowerCase()
            .contains(rechercheAct.toLowerCase());

        bool correspondFiltreDate;

        switch (filtreRdv) {
          case 0:
            correspondFiltreDate = true;
            break;
          case 1:
            correspondFiltreDate = dateOnly == nowOnly;
            break;
          case 2:
            correspondFiltreDate = dateOnly.isAfter(nowOnly);
            break;
          case 3:
            correspondFiltreDate = dateOnly.isBefore(nowOnly);
            break;
          default:
            correspondFiltreDate = false;
        }

        // Plage de dates : la date doit être comprise entre le début et la fin (incluses)
        bool correspondPlage = true;
        if (plageDates != null) {
          correspondPlage = !dateOnly.isBefore(plageDates!.start) &&
              !dateOnly.isAfter(plageDates!.end);
        }

        return correspondFiltreDate && correspondRecherche && correspondPlage;
      }).toList();
    }

    return reservationsFiltrees;
  }

  // Ouvre le calendrier pour choisir une plage de dates
  Future<void> _choisirPlage() async {
    final maintenant = DateTime.now();
    final plage = await showDateRangePicker(
      context: context,
      firstDate: DateTime(maintenant.year - 1),
      lastDate: DateTime(maintenant.year + 2),
      initialDateRange: plageDates,
    );
    // null si l'utilisateur a annulé
    if (plage != null) {
      setState(() {
        plageDates = plage;
      });
    }
  }

  // Remet tous les filtres à leur valeur par défaut
  void _reinitialiserFiltres() {
    setState(() {
      filtreRdv = 0;
      rechercheAct = '';
      plageDates = null;
      _rechercheController.clear();
    });
  }

  // Formate une date au format "jj/mm"
  String _formatJourMois(DateTime date) {
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');
    return '$jour/$mois';
  }

  // Un bouton de filtre par date (ChoiceChip)
  Widget _choixDate(String libelle, int valeur) {
    return ChoiceChip(
      label: Text(libelle),
      selected: filtreRdv == valeur,
      onSelected: (_) {
        setState(() {
          filtreRdv = valeur;
        });
      },
    );
  }

  // Message affiché quand il n'y a rien à montrer (on peut quand même tirer pour recharger)
  Widget _messageVide(String message) {
    return RefreshIndicator(
      onRefresh: _rafraichir,
      child: ListView(
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.event_busy, size: 48),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Tous les rendez-vous',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          // Champ de recherche sur la prestation
          TextField(
            controller: _rechercheController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
              labelText: 'Rechercher une prestation',
            ),
            onChanged: (value) {
              setState(() {
                rechercheAct = value;
              });
            },
          ),
          const SizedBox(height: 8),
          // Boutons de filtre par date
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              _choixDate('Tous', 0),
              _choixDate('Aujourd\'hui', 1),
              _choixDate('À venir', 2),
              _choixDate('Passés', 3),
              // Plage de dates : sélectionné quand une plage est choisie
              ChoiceChip(
                label: Text(
                  plageDates == null
                      ? 'Plage de dates'
                      : 'Du ${_formatJourMois(plageDates!.start)} au ${_formatJourMois(plageDates!.end)}',
                ),
                selected: plageDates != null,
                onSelected: (_) {
                  _choisirPlage();
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: _reinitialiserFiltres,
            child: const Text('Réinitialiser les filtres'),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<Reservation>>(
              future: _futureReservations,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Erreur lors de l'appel à l'API : message + bouton pour recharger
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48),
                        const SizedBox(height: 12),
                        const Text(
                          'Impossible de charger les rendez-vous.',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _rafraichir,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  );
                }
                final toutesReservations = snapshot.data ?? [];
                // Aucun rendez-vous renvoyé par l'API
                if (toutesReservations.isEmpty) {
                  return _messageVide('Aucun rendez-vous pour le moment.');
                }
                final reservations = filtrageReservation(toutesReservations);
                // Des rendez-vous existent, mais aucun ne correspond aux filtres
                if (reservations.isEmpty) {
                  return _messageVide(
                    'Aucun rendez-vous ne correspond à vos filtres.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: _rafraichir,
                  child: ListView.builder(
                    itemCount: reservations.length,
                    itemBuilder: (context, index) {
                      return CardReserv(
                        reservationUser: reservations[index],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
