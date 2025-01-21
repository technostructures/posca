let logged_out_index_view _model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' "mx-auto mt-16 max-w-prose"]
    [h3 [class' "text-center text-3xl"] [text (T.content_welcome ())]]

let logged_in_index_view _model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [ id "welcome-page"
    ; class' "h-full mx-auto mt-16 max-w-prose overflow-y-scroll" ]
    [ h1 [class' "text-3xl p-4"] [text (T.content_welcome ())]
    ; p
        [class' "p-4"]
        [ text
            "Posca is a social network which offers a new communication \
             approach. The central node of Posca is the communities which can \
             decide themselves of the shape of their space. Chat? Forum ? \
             Microblogging? Image sharing? All of them? The community decides. \
             They're also autonomous in the choice of the moderation rules and \
             apply them.\n" ]
    ; p
        [class' "p-4"]
        [text "On the top of all, Posca is decentralized and encrypted!"]
    ; div
        [class' "md:flex"]
        [ div
            [class' "p-4"]
            [ h1 [class' "text-3xl"] [text "Sidebar navigation"]
            ; ul
                [class' "py-4"]
                (List.map
                   (fun (icon, label) ->
                     li
                       [class' "flex items-center py-2"]
                       [ i
                           [class' "fill-none mr-2"]
                           [Icons.icon icon ~class':"h-8 w-8"]
                       ; text label ] )
                   [ ("filter-space", "Only spaces")
                   ; ("filter-room", "Only rooms")
                   ; ("filter-direct", "Direct messages")
                   ; ("filter-favourite", "Favorites")
                   ; ("new-message", "New messages")
                   ; ("filter-unread", "Notifications")
                   ; ("reset", "Reset all filters")
                   ; ("", "And enter a space by clicking on it !") ] ) ]
        ; div
            [class' "p-4"]
            [ h1 [class' "text-3xl"] [text "Room types"]
            ; ul
                [class' "py-4"]
                (List.map
                   (fun (color, label) ->
                     li
                       [class' "flex items-center py-2"]
                       [ span [class' (color ^ " mr-2 w-4 h-4 rounded-full")] []
                       ; text label ] )
                   [ ("bg-room-chat", "Chat")
                   ; ("bg-room-forum", "Forum")
                   ; ("bg-room-statuses", "Microblogging")
                   ; ("bg-room-media", "Media sharing") ] ) ] ] ]

let view model =
  if Auth.is_logged_in () then logged_in_index_view model
  else logged_out_index_view model
