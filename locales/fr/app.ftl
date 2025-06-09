# title =
#     .index = Posca
#     .login = Posca – Login
#     .signup = Posca – Register
#     .logout = Posca – Logout
#     .create-group = Posca – New group
#     .create-chat = Posca – New chat
#     .chat = Posca – Chat
#     .group = Posca – Group

router =
    .title =
        { $page ->
           *[index] Posca
            [login] Connexion – Posca
            [signup] Nouveau compte – Posca
            [logout] Déconnexion – Posca
            [create-group] Nouveau groupe – Posca
            [create-chat] Nouvelle conversation – Posca
            [chat] Chat – Posca
            [group] Groupe – Posca
        }

header =
    .settings = Paramètres
    .profile = Profil
    .login = Connexion
    .logout = Déconnexion
    .dark-mode = Mode nuit
    .light-mode = Mode jour
    .toggle-menu = Afficher le menu

login =
    .username-label = Nom d'utilisateur·ice
    .password-label = Mot de passe
    .submit = Connexion
    .no-account-yet = Pas encore de compte ?
    .register-button = S'inscrire
    .not-connected = Non connecté
    .homeserver-error = Erreur du serveur Matrix
    .invalid-credentials = Nom d'utilisateur·ice ou mot de passe invalide
    .homeserver = Serveur Matrix
    .processing = Traitement en cours...
    .homeserver-prefix = Serveur Matrix : 
    .change = changer

signup =
    .username-label = Nom d'utilisateur·ice
    .password-label = Mot de passe
    .submit = Envoyer

content =
    .welcome = Bienvenue sur Posca !

sidebar =
    .new-chat = Nouvelle conversation
    .new-room = Nouveau salon
    .new-space = Nouvel espace
    .outside-groups = Groupes externes
    .create-group = Créer un groupe
    .more = Plus
    .filter-as-name = Filtrer par nom
    .focus-on-space = Se concentrer sur l'espace
    .new-room = Nouveau salon
    .new-subspace = Nouveau sous-espace
    .filter-space = Filtrer les espaces
    .filter-room = Filtrer les salons
    .filter-direct = Filtrer les messages directs
    .filter-favourite = Filtrer les favoris
    .unfocus-on-space = Ne plus se concentrer sur l'espace
    .sort-by-recent = Trier par plus récent
    .sort-by-alphabetical = Trier par ordre alphabétique
    .reset = Réinitialiser
#    .room-filter-tooltips = Filtrer les espaces, Trier par...

group =
    .links-title = Liens
    .chats-title = Conversations
    .events-title = Évènements
    .room-not-found = Salon introuvable

chat =
    .room-not-found = Salon introuvable
    .message-date = {DATETIME($date, day: "2-digit", month: "2-digit", year: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit")}
    .reply-not-found = Réponse introuvable

create-chat =
    .name-label = Nom
    .topic-label = Description
    .submit = Créer
    .room-type = Type de salon

settings =
    .settings = Paramètres
    .interface-language = Langue de l'interface
    .color-scheme = Thème de couleur
    .automatic = Automatique
    
index =
    .title = Un réseau social pour les communautés
    .description-posca = Posca est un réseau social qui propose une nouvelle approche de la communication.
    .description-communities = Les communautés peuvent décider elles-mêmes de la forme de leur espace. \
             Chat ? Forum ? Microblogging ? Partage de médias ? Tout ça ? La communauté décide.
    .description-autonomous = Elles sont également autonomes dans leurs décisions de modération.
    .built-on-prefix = Construit sur 
    .built-on-suffix = , c'est décentralisé et (bientôt) chiffré.
    .ts_project = Un projet Technostructures
    .presentation = Présentation
    .code = Code

help =
    .sidebar-filters-title = Filtres de la barre latérale
    .focus-space-instruction = Zoomez sur un espace en cliquant dessus.
    .room-types-title = Types de salons
    .filter-spaces = Espaces
    .filter-rooms = Salons
    .filter-direct-messages = Messages directs
    .filter-favorites = Favoris
    .filter-reset = Réinitialiser les filtres
    .room-type-chat = Discussion
    .room-type-forum = Forum
    .room-type-microblogging = Microblogging
    .room-type-media = Partage de médias

editor =
    .set-link = "Indiquer l'URL du lien"
    .undo = Annuler (Ctrl+Z)
    .redo = Rétablir (Ctrl+Y)
    .bold = Gras
    .italic = Italique
    .strikethrough = Barré
    .code = Code
    .link = Lien
    .close = Fermer
    .heading-level-1 = Titre niveau 1 (Ctrl+Alt+1)
    .heading-level-2 = Titre niveau 2 (Ctrl+Alt+2)
    .heading-level-3 = Titre niveau 3 (Ctrl+Alt+3)
    .heading-level-4 = Titre niveau 4 (Ctrl+Alt+4)
    .heading-level-5 = Titre niveau 5 (Ctrl+Alt+5)
    .heading-level-6 = Titre niveau 6 (Ctrl+Alt+6)
    .quote = Citation (Ctrl+Shift+B)
    .code-block = Bloc de code (Ctrl+Alt+C)
    .ordered-list = Liste numérotée (Ctrl+Shift+7)
    .bullet-list = Liste à puces (Ctrl+Shift+8)
    .task-list = Liste de tâches (Ctrl+Shift+9)
    .sink-list-item = Enfoncer l'élément (Tab)
    .lift-list-item = Remonter l'élément (Tab)
    .separator = Séparateur

create-room =
    .create-room = Créer un salon
    .room-type = Type de salon
    .create-space = Créer un espace

forum-index =
    .new-thread = Nouveau fil

microblogging-index =
    .new-status = Nouveau statut

room =
    .change-display = Changer l'affichage
    .display-as-default = afficher comme { $display_type } (par défaut)
    .display-as = afficher comme { $display_type }
    .coming-soon = Bientôt disponible
    .coming-soon-message = Cette fonctionnalité n'est pas encore implémentée, réessayez plus tard !
    .leave-room = Quitter le salon
    .leave-room-confirm = Êtes-vous sûr·e de vouloir quitter { $room } ?
    .leave = Quitter
    .delete-message = Supprimer le message
    .delete-message-confirm = Êtes-vous sûr·e de vouloir supprimer ce message ?
    .delete = Supprimer
    .close = Fermer
    .back-to-room = Retour au salon
    .edit = Modifier
    .share = Partager
    .report = Signaler
    .collapse-one-level = Réduire d'un niveau

room-type =
    .chat = Conversation
    .forum = Forum
    .microblogging = Microblog
    .media = Média
    .space = Espace

register =
    .title = Inscription
    .homeserver-error = Erreur du serveur Matrix
    .username-in-use = Nom d'utilisateur·ice déjà utilisé
    .invalid-username = Nom d'utilisateur·ice invalide
    .password-empty = Le mot de passe ne peut pas être vide
    .passwords-dont-match = Les mots de passe ne correspondent pas
    .email-in-use = Email déjà utilisé
    .needs-email = L'email est requis
    .unknown-error = Une erreur inconnue s'est produite
    .homeserver = Serveur Matrix
    .processing = Traitement en cours...
    .homeserver-prefix = Serveur Matrix : 
    .change = changer
    .username = Nom d'utilisateur·ice
    .password = Mot de passe
    .confirm-password = Confirmer le mot de passe
    .email = Email
    .submit = S'inscrire
    .terms-accept = J'accepte les conditions d'utilisation
    .terms-error = Vous devez accepter les conditions d'utilisation

common =
    .message-deleted = Message supprimé
    .more = Plus
    .message-date = Date du message : { $date }
