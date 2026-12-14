import 'package:flutter/widgets.dart';

/// Looks up interface copy using the nearest locale with an English fallback.
extension CadensprigUiStrings on BuildContext {
  String ui(String english) {
    final translations = _translations[english];
    return switch (Localizations.localeOf(this).languageCode) {
      'de' => translations?.$1 ?? english,
      'fr' => translations?.$2 ?? english,
      'es' => translations?.$3 ?? english,
      _ => english,
    };
  }
}

/// Renders a translated interface string without changing provider metadata.
class UiText extends StatelessWidget {
  const UiText(
    this.message, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String message;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => Text(
    context.ui(message),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
  );
}

const _translations = <String, (String, String, String)>{
  "Listen": ("Hören", "Écouter", "Escuchar"),
  "Search": ("Suche", "Rechercher", "Buscar"),
  "Library": ("Mediathek", "Bibliothèque", "Biblioteca"),
  "Profile": ("Profil", "Profil", "Perfil"),
  "Notifications": ("Mitteilungen", "Notifications", "Notificaciones"),
  'Loading': ('Wird geladen', 'Chargement', 'Cargando'),
  'Loading artwork': (
    'Cover wird geladen',
    'Chargement de la pochette',
    'Cargando portada',
  ),
  'Loading listening history': (
    'Hörverlauf wird geladen',
    'Chargement de l’historique d’écoute',
    'Cargando el historial de reproducción',
  ),
  'Searching music': (
    'Musik wird gesucht',
    'Recherche de musique',
    'Buscando música',
  ),
  "Loading podcast episodes": (
    "Episoden werden geladen",
    "Chargement des épisodes",
    "Cargando episodios",
  ),
  "Couldn’t load the podcasts. Check your connection and retry.": (
    "Podcasts konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.",
    "Impossible de charger les podcasts. Vérifiez votre connexion et réessayez.",
    "No se pudieron cargar los pódcasts. Comprueba tu conexión e inténtalo de nuevo.",
  ),
  "Retry feed": ("Feed neu laden", "Recharger le flux", "Recargar el canal"),
  "No playable episodes are available.": (
    "Keine abspielbaren Episoden verfügbar.",
    "Aucun épisode disponible à la lecture.",
    "No hay episodios disponibles para reproducir.",
  ),
  "Music": ("Musik", "Musique", "Música"),
  "Latest episodes": (
    "Neueste Episoden",
    "Derniers épisodes",
    "Últimos episodios",
  ),
  "Shows": ("Sendungen", "Émissions", "Programas"),
  "Featured podcast": (
    "Podcast-Empfehlung",
    "Podcast à la une",
    "Pódcast destacado",
  ),
  "Play episode": (
    "Episode abspielen",
    "Écouter l’épisode",
    "Reproducir episodio",
  ),
  "Open player": ("Player öffnen", "Ouvrir le lecteur", "Abrir reproductor"),
  "Song": ("Titel", "Morceau", "Canción"),
  "Episode": ("Episode", "Épisode", "Episodio"),
  "Podcast": ("Podcast", "Podcast", "Pódcast"),
  "Artist": ("Künstler", "Artiste", "Artista"),
  "Album": ("Album", "Album", "Álbum"),
  "Playlist": ("Wiedergabeliste", "Playlist", "Lista de reproducción"),
  "Chart": ("Charts", "Classement", "Clasificación"),
  "Audio is unavailable for this item.": (
    "Für diesen Eintrag ist kein Audio verfügbar.",
    "Aucun fichier audio disponible pour cet élément.",
    "No hay audio disponible para este elemento.",
  ),
  "Episodes": ("Episoden", "Épisodes", "Episodios"),
  "Related": ("Ähnliche Inhalte", "Contenu associé", "Contenido relacionado"),
  "Unfollow": ("Nicht mehr folgen", "Ne plus suivre", "Dejar de seguir"),
  "Follow": ("Folgen", "Suivre", "Seguir"),
  "Remove from saved": (
    "Aus der Merkliste entfernen",
    "Retirer des favoris",
    "Quitar de guardados",
  ),
  "Save": ("Speichern", "Enregistrer", "Guardar"),
  "Add to playlist": (
    "Zur Wiedergabeliste hinzufügen",
    "Ajouter à une playlist",
    "Añadir a una lista",
  ),
  "View queue": (
    "Warteschlange anzeigen",
    "Voir la file d’attente",
    "Ver cola",
  ),
  "Add to queue": (
    "Zur Warteschlange hinzufügen",
    "Ajouter à la file d’attente",
    "Añadir a la cola",
  ),
  "Couldn’t update the library. Try again.": (
    "Die Mediathek konnte nicht aktualisiert werden. Versuche es erneut.",
    "Impossible de mettre à jour la bibliothèque. Réessayez.",
    "No se pudo actualizar la biblioteca. Inténtalo de nuevo.",
  ),
  "Saved items are temporarily unavailable.": (
    "Gespeicherte Einträge sind vorübergehend nicht verfügbar.",
    "Les favoris sont temporairement indisponibles.",
    "Los elementos guardados no están disponibles temporalmente.",
  ),
  "Replay episode": (
    "Episode erneut abspielen",
    "Réécouter l’épisode",
    "Volver a reproducir",
  ),
  "Pause episode": ("Episode pausieren", "Mettre en pause", "Pausar episodio"),
  "Now playing": (
    "Aktuelle Wiedergabe",
    "En cours de lecture",
    "En reproducción",
  ),
  "Loading episode": (
    "Episode wird geladen",
    "Chargement de l’épisode",
    "Cargando episodio",
  ),
  "Couldn’t load or play the audio. Check your connection and retry.": (
    "Audio konnte nicht geladen oder abgespielt werden. Prüfe deine Verbindung und versuche es erneut.",
    "Impossible de charger ou de lire l’audio. Vérifiez votre connexion et réessayez.",
    "No se pudo cargar o reproducir el audio. Comprueba tu conexión e inténtalo de nuevo.",
  ),
  "Retry audio": ("Audio neu laden", "Recharger l’audio", "Recargar audio"),
  "Episode position": (
    "Wiedergabeposition",
    "Position de lecture",
    "Posición del episodio",
  ),
  "Back 10 seconds": (
    "10 Sekunden zurück",
    "Reculer de 10 secondes",
    "Retroceder 10 segundos",
  ),
  "Forward 30 seconds": (
    "30 Sekunden vor",
    "Avancer de 30 secondes",
    "Avanzar 30 segundos",
  ),
  "Use device setting": (
    "Geräteeinstellung verwenden",
    "Utiliser le réglage de l’appareil",
    "Usar el ajuste del dispositivo",
  ),
  "Light": ("Hell", "Clair", "Claro"),
  "Dark": ("Dunkel", "Sombre", "Oscuro"),
  "Browsing as a guest": (
    "Du bist als Gast angemeldet",
    "Mode invité",
    "Modo invitado",
  ),
  "Saved items and playlists stay on this device.": (
    "Gespeicherte Inhalte und Wiedergabelisten bleiben auf diesem Gerät.",
    "Les favoris et playlists restent sur cet appareil.",
    "Los elementos guardados y las listas se quedan en este dispositivo.",
  ),
  "Account": ("Konto", "Compte", "Cuenta"),
  "Sign-in availability": (
    "Verfügbarkeit der Anmeldung",
    "Disponibilité de la connexion",
    "Disponibilidad del inicio de sesión",
  ),
  "You can listen and build a local library as a guest.": (
    "Du kannst als Gast hören und eine lokale Mediathek anlegen.",
    "Vous pouvez écouter et créer une bibliothèque locale en mode invité.",
    "Puedes escuchar y crear una biblioteca local como invitado.",
  ),
  "Topics and delivery preferences": (
    "Themen und Zustelloptionen",
    "Thèmes et modes d’envoi",
    "Temas y preferencias de envío",
  ),
  "Playback": ("Wiedergabe", "Lecture", "Reproducción"),
  "Autoplay and audio quality": (
    "Automatische Wiedergabe und Audioqualität",
    "Lecture automatique et qualité audio",
    "Reproducción automática y calidad de audio",
  ),
  "Downloads & storage": (
    "Downloads und Speicher",
    "Téléchargements et stockage",
    "Descargas y almacenamiento",
  ),
  "Data saver and Wi-Fi preferences": (
    "Datensparmodus und WLAN-Optionen",
    "Économie de données et réglages Wi-Fi",
    "Ahorro de datos y ajustes de Wi-Fi",
  ),
  "Appearance": ("Darstellung", "Apparence", "Apariencia"),
  "Language": ("Sprache", "Langue", "Idioma"),
  "Security": ("Sicherheit", "Sécurité", "Seguridad"),
  "Password, PIN and biometrics": (
    "Passwort, PIN und Biometrie",
    "Mot de passe, code PIN et biométrie",
    "Contraseña, PIN y biometría",
  ),
  "Password, PIN and biometric settings require a connected account. This device is using a guest session.":
      (
        "Für Passwort, PIN und Biometrie brauchst du ein Konto. Du nutzt gerade den Gastmodus.",
        "Un compte connecté est nécessaire pour gérer le mot de passe, le code PIN et la biométrie. Vous êtes en mode invité.",
        "Necesitas una cuenta conectada para gestionar la contraseña, el PIN y la biometría. Estás en modo invitado.",
      ),
  "Premium": ("Premium", "Premium", "Premium"),
  "Subscription availability": (
    "Verfügbarkeit von Abos",
    "Disponibilité des abonnements",
    "Disponibilidad de suscripciones",
  ),
  "Subscriptions and payments are unavailable.": (
    "Abos und Zahlungen sind nicht verfügbar.",
    "Les abonnements et paiements sont indisponibles.",
    "Las suscripciones y los pagos no están disponibles.",
  ),
  "Couldn’t load or update your appearance setting.": (
    "Die Darstellungseinstellung konnte nicht geladen oder gespeichert werden.",
    "Impossible de charger ou de modifier l’apparence.",
    "No se pudo cargar o actualizar el ajuste de apariencia.",
  ),
  "Couldn’t load or save your language setting.": (
    "Die Spracheinstellung konnte nicht geladen oder gespeichert werden.",
    "Impossible de charger ou d’enregistrer la langue.",
    "No se pudo cargar o guardar el idioma.",
  ),
  "Try again": ("Erneut versuchen", "Réessayer", "Volver a intentar"),
  "All": ("Alle", "Tout", "Todo"),
  "Podcasts": ("Podcasts", "Podcasts", "Pódcasts"),
  "You’re all caught up": (
    "Keine neuen Mitteilungen",
    "Vous êtes à jour",
    "Estás al día",
  ),
  "No music updates": (
    "Keine Musik-Updates",
    "Aucune actualité musicale",
    "No hay novedades de música",
  ),
  "No podcast updates": (
    "Keine Podcast-Updates",
    "Aucune actualité de podcasts",
    "No hay novedades de pódcasts",
  ),
  "Live updates require a connected account.": (
    "Für aktuelle Meldungen brauchst du ein Konto.",
    "Un compte connecté est nécessaire pour recevoir les actualités.",
    "Necesitas una cuenta conectada para recibir novedades.",
  ),
  "Notification settings": (
    "Mitteilungseinstellungen",
    "Paramètres de notification",
    "Ajustes de notificaciones",
  ),
  "Automatic": ("Automatisch", "Automatique", "Automática"),
  "Standard": ("Standard", "Standard", "Estándar"),
  "High": ("Hoch", "Élevée", "Alta"),
  "No downloads": (
    "Keine Downloads",
    "Aucun téléchargement",
    "No hay descargas",
  ),
  "Offline downloads are not available.": (
    "Offline-Downloads sind nicht verfügbar.",
    "Le téléchargement hors ligne est indisponible.",
    "Las descargas sin conexión no están disponibles.",
  ),
  "Data saver": ("Datensparmodus", "Économie de données", "Ahorro de datos"),
  "Download over Wi-Fi only": (
    "Nur über WLAN herunterladen",
    "Télécharger uniquement en Wi-Fi",
    "Descargar solo por Wi-Fi",
  ),
  "These preferences are saved on this device.": (
    "Diese Einstellungen werden auf diesem Gerät gespeichert.",
    "Ces réglages sont enregistrés sur cet appareil.",
    "Estos ajustes se guardan en este dispositivo.",
  ),
  "Autoplay": (
    "Automatische Wiedergabe",
    "Lecture automatique",
    "Reproducción automática",
  ),
  "Continue to the next item in your queue": (
    "Nächsten Eintrag der Warteschlange abspielen",
    "Passer à l’élément suivant dans la file",
    "Continuar con el siguiente elemento de la cola",
  ),
  "Audio quality": ("Audioqualität", "Qualité audio", "Calidad de audio"),
  "Couldn’t load or update listening preferences.": (
    "Wiedergabeeinstellungen konnten nicht geladen oder gespeichert werden.",
    "Impossible de charger ou de modifier les réglages de lecture.",
    "No se pudieron cargar o actualizar los ajustes de reproducción.",
  ),
  "New music": ("Neue Musik", "Nouveautés musicales", "Música nueva"),
  "New episodes": ("Neue Episoden", "Nouveaux épisodes", "Episodios nuevos"),
  "Playlist updates": (
    "Wiedergabelisten-Updates",
    "Mises à jour des playlists",
    "Novedades de listas",
  ),
  "Artist updates": (
    "Künstler-Updates",
    "Actualités des artistes",
    "Novedades de artistas",
  ),
  "Recommendations": ("Empfehlungen", "Recommandations", "Recomendaciones"),
  "Live events": (
    "Live-Veranstaltungen",
    "Événements en direct",
    "Eventos en directo",
  ),
  "Product news": (
    "Produktneuigkeiten",
    "Actualités de l’application",
    "Novedades de la aplicación",
  ),
  "Offers": ("Angebote", "Offres", "Ofertas"),
  "Push": ("Push", "Push", "Push"),
  "Email": ("E-Mail", "E-mail", "Correo electrónico"),
  "Preferences are saved on this device. Delivery requires a connected account.":
      (
        "Die Einstellungen bleiben auf diesem Gerät. Für den Empfang brauchst du ein Konto.",
        "Les réglages restent sur cet appareil. Un compte connecté est nécessaire pour recevoir les notifications.",
        "Los ajustes se guardan en este dispositivo. Necesitas una cuenta conectada para recibir notificaciones.",
      ),
  "Couldn’t load or update notification settings.": (
    "Mitteilungen konnten nicht geladen oder gespeichert werden.",
    "Impossible de charger ou de modifier les notifications.",
    "No se pudieron cargar o actualizar las notificaciones.",
  ),
  "Off": ("Aus", "Désactivé", "Desactivado"),
  "Songs": ("Titel", "Morceaux", "Canciones"),
  "Artists": ("Künstler", "Artistes", "Artistas"),
  "Albums": ("Alben", "Albums", "Álbumes"),
  "Playlists": ("Wiedergabelisten", "Playlists", "Listas de reproducción"),
  "Profiles": ("Profile", "Profils", "Perfiles"),
  "Charts": ("Charts", "Classements", "Clasificaciones"),
  "Search the catalog": (
    "Katalog durchsuchen",
    "Rechercher dans le catalogue",
    "Buscar en el catálogo",
  ),
  "Podcasts and episodes": (
    "Podcasts und Episoden",
    "Podcasts et épisodes",
    "Pódcasts y episodios",
  ),
  "Clear search": ("Suche löschen", "Effacer la recherche", "Borrar búsqueda"),
  "Recent searches": (
    "Letzte Suchen",
    "Recherches récentes",
    "Búsquedas recientes",
  ),
  "Clear history": (
    "Verlauf löschen",
    "Effacer l’historique",
    "Borrar historial",
  ),
  "Browse": ("Entdecken", "Parcourir", "Explorar"),
  "1 result": ("1 Ergebnis", "1 résultat", "1 resultado"),
  "{count} results": (
    "{count} Ergebnisse",
    "{count} résultats",
    "{count} resultados",
  ),
  "Try a different search or pick another category.": (
    "Versuche eine andere Suche oder wähle eine andere Kategorie.",
    "Essayez une autre recherche ou choisissez une autre catégorie.",
    "Prueba otra búsqueda o elige otra categoría.",
  ),
  "Queue": ("Warteschlange", "File d’attente", "Cola"),
  "1 item": ("1 Eintrag", "1 élément", "1 elemento"),
  "{count} items": (
    "{count} Einträge",
    "{count} éléments",
    "{count} elementos",
  ),
  "Downloads": ("Downloads", "Téléchargements", "Descargas"),
  'You’re offline. Search and streaming need an internet connection.': (
    'Du bist offline. Suche und Streaming benötigen eine Internetverbindung.',
    'Vous êtes hors ligne. La recherche et la lecture nécessitent une connexion Internet.',
    'Estás sin conexión. La búsqueda y la reproducción necesitan internet.',
  ),
  'Podcasts, episodes, songs, or genres': (
    'Podcasts, Folgen, Titel oder Genres',
    'Podcasts, épisodes, titres ou genres',
    'Podcasts, episodios, canciones o géneros',
  ),
  'Music search is unavailable.': (
    'Die Musiksuche ist derzeit nicht verfügbar.',
    'La recherche de musique est indisponible.',
    'La búsqueda de música no está disponible.',
  ),
  'Search Audius by song, artist, or genre.': (
    'Suche auf Audius nach Titeln, Künstlern oder Genres.',
    'Recherchez sur Audius par titre, artiste ou genre.',
    'Busca en Audius por canción, artista o género.',
  ),
  'Play track': ('Titel abspielen', 'Lire le titre', 'Reproducir canción'),
  'Pause track': (
    'Titel pausieren',
    'Mettre le titre en pause',
    'Pausar canción',
  ),
  'Replay track': (
    'Titel erneut abspielen',
    'Relire le titre',
    'Repetir canción',
  ),
  'Loading track': (
    'Titel wird geladen',
    'Chargement du titre',
    'Cargando canción',
  ),
  'Track position': (
    'Wiedergabeposition',
    'Position dans le titre',
    'Posición en la canción',
  ),
  "Listening history": (
    "Wiedergabeverlauf",
    "Historique de lecture",
    "Historial de reproducción",
  ),
  'Episodes and tracks you play will appear here.': (
    'Abgespielte Folgen und Titel erscheinen hier.',
    'Les épisodes et titres que vous écoutez apparaîtront ici.',
    'Los episodios y las canciones que escuches aparecerán aquí.',
  ),
  "New playlist": ("Neue Wiedergabeliste", "Nouvelle playlist", "Nueva lista"),
  "Saved": ("Gespeichert", "Favoris", "Guardados"),
  "Loading saved media": (
    "Gespeicherte Inhalte werden geladen",
    "Chargement des favoris",
    "Cargando elementos guardados",
  ),
  "Saved items couldn’t be loaded.": (
    "Gespeicherte Einträge konnten nicht geladen werden.",
    "Impossible de charger les favoris.",
    "No se pudieron cargar los elementos guardados.",
  ),
  "Your saved items will appear here.": (
    "Hier erscheinen deine gespeicherten Inhalte.",
    "Vos favoris apparaîtront ici.",
    "Tus elementos guardados aparecerán aquí.",
  ),
  "Save songs, episodes and collections from their detail pages.": (
    "Speichere Titel, Episoden und Sammlungen auf ihren Detailseiten.",
    "Enregistrez des morceaux, épisodes et collections depuis leur fiche.",
    "Guarda canciones, episodios y colecciones desde su página de detalles.",
  ),
  "Browse the catalog": (
    "Katalog entdecken",
    "Parcourir le catalogue",
    "Explorar el catálogo",
  ),
  "Following": ("Gefolgt", "Abonnements", "Siguiendo"),
  "Artists, podcasts and profiles you follow appear here.": (
    "Hier erscheinen Künstler, Podcasts und Profile, denen du folgst.",
    "Les artistes, podcasts et profils suivis apparaissent ici.",
    "Aquí aparecen los artistas, pódcasts y perfiles que sigues.",
  ),
  "Enter a name.": (
    "Gib einen Namen ein.",
    "Saisissez un nom.",
    "Introduce un nombre.",
  ),
  "A playlist with that name already exists.": (
    "Eine Wiedergabeliste mit diesem Namen gibt es bereits.",
    "Une playlist porte déjà ce nom.",
    "Ya existe una lista con ese nombre.",
  ),
  "Add a song or episode from its detail page.": (
    "Füge Titel oder Episoden auf ihrer Detailseite hinzu.",
    "Ajoutez un morceau ou un épisode depuis sa fiche.",
    "Añade una canción o un episodio desde su página de detalles.",
  ),
  "Couldn’t update the queue. Try again.": (
    "Die Warteschlange konnte nicht aktualisiert werden. Versuche es erneut.",
    "Impossible de mettre à jour la file d’attente. Réessayez.",
    "No se pudo actualizar la cola. Inténtalo de nuevo.",
  ),
  "Queue actions for {title}": (
    "Warteschlangenaktionen für {title}",
    "Actions de la file pour {title}",
    "Acciones de la cola para {title}",
  ),
  "Move up": ("Nach oben verschieben", "Déplacer vers le haut", "Subir"),
  "Remove from queue": (
    "Aus der Warteschlange entfernen",
    "Retirer de la file d’attente",
    "Quitar de la cola",
  ),
  "Playlist name": (
    "Name der Wiedergabeliste",
    "Nom de la playlist",
    "Nombre de la lista",
  ),
  "Cancel": ("Abbrechen", "Annuler", "Cancelar"),
  "Create": ("Erstellen", "Créer", "Crear"),
  "Already added": ("Bereits hinzugefügt", "Déjà ajouté", "Ya añadido"),
  "Added to {name}": (
    "Zu {name} hinzugefügt",
    "Ajouté à {name}",
    "Añadido a {name}",
  ),
  "Add songs and episodes from their detail pages.": (
    "Füge Titel und Episoden auf ihren Detailseiten hinzu.",
    "Ajoutez des morceaux et des épisodes depuis leur fiche.",
    "Añade canciones y episodios desde sus páginas de detalles.",
  ),
  "Couldn’t update this playlist. Try again.": (
    "Die Wiedergabeliste konnte nicht aktualisiert werden. Versuche es erneut.",
    "Impossible de modifier cette playlist. Réessayez.",
    "No se pudo actualizar esta lista. Inténtalo de nuevo.",
  ),
  "Remove {title} from playlist": (
    "{title} aus der Wiedergabeliste entfernen",
    "Retirer {title} de la playlist",
    "Quitar {title} de la lista",
  ),
};
