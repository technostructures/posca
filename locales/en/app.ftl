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
    .homeserver-error = Homeserver error
    .invalid-credentials = Invalid username or password
    .homeserver = Homeserver
    .processing = Processing...
    .homeserver-prefix = Homeserver: 
    .change = change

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
    .new-subspace = New subspace
    .filter-space = Filter spaces
    .filter-room = Filter rooms
    .filter-direct = Filter direct messages
    .filter-favourite = Filter favorites

group =
    .links-title = Links
    .chats-title = Chats
    .events-title = Events
    .room-not-found = Room not found

chat =
    .room-not-found = Room not found
    .message-date = {DATETIME($date, day: "2-digit", month: "2-digit", year: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit")}
    .reply-not-found = Reply not found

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
    .undo = Undo (Ctrl+Z)
    .redo = Redo (Ctrl+Y)
    .bold = Bold
    .italic = Italic
    .strikethrough = Strikethrough
    .code = Code
    .link = Link
    .close = Close
    .heading-level-1 = Heading level 1 (Ctrl+Alt+1)
    .heading-level-2 = Heading level 2 (Ctrl+Alt+2)
    .heading-level-3 = Heading level 3 (Ctrl+Alt+3)
    .heading-level-4 = Heading level 4 (Ctrl+Alt+4)
    .heading-level-5 = Heading level 5 (Ctrl+Alt+5)
    .heading-level-6 = Heading level 6 (Ctrl+Alt+6)
    .quote = Quote (Ctrl+Shift+B)
    .code-block = Code block (Ctrl+Alt+C)
    .ordered-list = Ordered list (Ctrl+Shift+7)
    .bullet-list = Bullet list (Ctrl+Shift+8)
    .task-list = Task list (Ctrl+Shift+9)
    .sink-list-item = Sink list item (Tab)
    .lift-list-item = Lift list item (Tab)
    .separator = Separator

create-room =
    .create-room = Create room
    .room-type = Room type
    .create-space = Create space

forum-index =
    .new-thread = New thread

microblogging-index =
    .new-status = New status

room =
    .change-display = Change display
    .display-as-default = display as { $display_type } (default)
    .display-as = display as { $display_type }
    .coming-soon = Coming soon
    .coming-soon-message = This feature is not implemented yet, try again later!
    .leave-room = Leave room
    .leave-room-confirm = Are you sure you want to leave { $room } ?
    .leave = Leave
    .delete-message = Delete message
    .delete-message-confirm = Are you sure you want to delete this message ?
    .delete = Delete
    .close = Close
    .back-to-room = Back to room
    .edit = Edit
    .share = Share
    .report = Report
    .collapse-one-level = Collapse one level

room-type =
    .chat = Chat
    .forum = Forum
    .microblogging = Microblogging
    .media = Media
    .space = Space

register =
    .title = Register
    .homeserver-error = Homeserver error
    .username-in-use = Username already in use
    .invalid-username = Invalid username
    .password-empty = Password cannot be empty
    .passwords-dont-match = Passwords don't match
    .email-in-use = Email already in use
    .needs-email = Email is required
    .unknown-error = An unknown error occurred
    .homeserver = Homeserver
    .processing = Processing...
    .homeserver-prefix = Homeserver: 
    .change = change
    .username = Username
    .password = Password
    .confirm-password = Confirm password
    .email = Email
    .submit = Register
    .terms-accept = I accept the terms and conditions
    .terms-error = You must accept the terms and conditions

common =
    .message-deleted = Message deleted
    .more = More
    .message-date = Message date: { $date }