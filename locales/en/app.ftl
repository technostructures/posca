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
    .title = {$page ->
    *[index] Posca
    [login] Login – Posca
    [signup] Register – Posca
    [logout] Logout – Posca
    [create-group] New group – Posca
    [create-chat] New chat – Posca
    [chat] Chat – Posca
    [group] Group – Posca
    }

header =
    .settings = Settings
    .profile = Profile
    .login = Login
    .logout = Logout
    .dark-mode = Dark mode
    .light-mode = Light mode
    .toggle-menu = Toggle menu

login =
    .username-label = Username
    .password-label = Password
    .submit = Login
    .no-account-yet = No account yet?
    .register-button = Register
    .not-connected = Not connected

signup =
    .username-label = Username
    .password-label = Password
    .submit = Register

content =
    .welcome = Welcome on Posca!

sidebar =
    .new-chat = New chat
    .new-room = New room
    .new-space = New space
    .outside-groups = Outside groups
    .create-group = Create group
    .more = More
    .filter-as-name = Filter as name
    .focus-on-space = Focus on space
    .more-on-space = More on space dropdown
    .new-room = New room
    .new-subspace = New subspace in space dropdown
    .filter-space = Filter spaces
    .filter-room = Filter rooms
    .filter-direct = Filter direct messages
    .filter-favourite = Filter favorites
#    .room-filter-tooltips = Filter spaces, Sort by...

group =
    .links-title = Links
    .chats-title = Chats
    .events-title = Events
    .room-not-found = Room not found

chat =
    .room-not-found = Room not found
    .message-date = {DATETIME($date, day: "2-digit", month: "2-digit", year: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit")}

create-chat =
    .name-label = Name
    .topic-label = Topic
    .submit = Create
    .room-type = Room type

settings =
    .settings = Settings
    .interface-language = Interface language
    .color-scheme = Color scheme
    .automatic = Automatic

index =
    .title = A social network for communities
    .description-posca = Posca is a social network that offers a new communication approach.
    .description-communities = Communities can decide themselves of the shape of their space. \
             Chat? Forum? Microblogging? Media sharing? All of them? The community decides.
    .description-autonomous = They are also autonomous in moderation decisions.
    .built-on-prefix = Built on top of 
    .built-on-suffix = , it is decentralized and (soon) encrypted.
    .ts-project = A Technostructures project
    .presentation = Presentation
    .code = Code

help =
    .sidebar-filters-title = Sidebar filters
    .focus-space-instruction = Focus on a space by clicking on it.
    .room-types-title = Room types
    .filter-spaces = Spaces
    .filter-rooms = Rooms
    .filter-direct-messages = Direct messages
    .filter-favorites = Favorites
    .filter-reset = Reset all filters
    .room-type-chat = Chat
    .room-type-forum = Forum
    .room-type-microblogging = Microblogging
    .room-type-media = Media sharing

editor =
    .set-link = "Set a link URL"
    .undo = Undo
    .redo = Redo
    .bold = Bold
    .italic = Italic
    .strikethrough = Strikethrough
    .code = Code
    .link = Link
    .close = Close

create-room =
    .create-room = Create room
    .room-type = Room type
    .create-space = Create space

forum-index =
    .new-thread = New thread

microblogging-index =
    .new-status = New status