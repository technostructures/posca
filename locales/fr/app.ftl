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
    .username-label = Nom d'utilisateur
    .password-label = Mot de passe
    .submit = Envoyer
    .no-account-yet = Pas encore de compte ?
    .register-button = Créer un compte
    .not-connected = Non connecté·e

signup =
    .username-label = Nom d'utilisateur
    .password-label = Mot de passe
    .submit = Envoyer

content =
    .welcome = Bienvenue sur Posca !

sidebar =
    .new-chat = Nouvelle conversation
    .new-room = Nouvelle salle
    .new-space = Nouvel espace
    .new-subspace = Nouveau sous-espace
    .outside-groups = En-dehors des groupes
    .create-group = Créer un groupe
    .more = Plus
    .filter-as-name = Filtrer par nom
    .focus-on-space = Se concentrer sur l'espace
    .more-on-space = Plus dans le menu déroulant de l'espace
    .new-room = Nouvelle salle
    .new-subspace = Nouveau sous-espace dans le menu déroulant de l'espace
    .filter-space = Filtrer les espaces
    .filter-room = Filtrer les salles
    .filter-direct = Filtrer les messages directs
    .filter-favourite = Filtrer les favoris
#    .room-filter-tooltips = Filtrer les espaces, Trier par...

group =
    .links-title = Liens
    .chats-title = Conversations
    .events-title = Évènements
    .room-not-found = Salon introuvable

chat =
    .room-not-found = Salon introuvable
    .message-date = { DATETIME($date, day: "2-digit", month: "2-digit", year: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit") }

create-chat =
    .name-label = Nom
    .topic-label = Description
    .submit = Créer
    .room-type = Type de salle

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
    .undo = Annuler
    .redo = Rétablir
    .bold = Gras
    .italic = Italique
    .strikethrough = Barré
    .code = Code
    .link = Lien
    .close = Fermer

create-room =
    .create-room = Créer une salle
    .room-type = Type de salle
    .create-space = Créer un espace

forum-index =
    .new-thread = Nouveau fil

microblogging-index =
    .new-status = Nouveau statut
