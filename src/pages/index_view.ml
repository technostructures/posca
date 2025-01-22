type navigation_filter = {icon: string; icon_label: string; icon_classes: string}

type room_type = {color: string; room_label: string}

let sidebar_filters =
  [ {icon= "filter-space"; icon_label= "Only spaces"; icon_classes= "h-8 w-8"}
  ; {icon= "filter-room"; icon_label= "Only rooms"; icon_classes= "h-8 w-8"}
  ; { icon= "filter-direct"
    ; icon_label= "Direct messages"
    ; icon_classes= "h-8 w-8" }
  ; {icon= "filter-favourite"; icon_label= "Favorites"; icon_classes= "h-8 w-8"}
  ; {icon= "filter-new"; icon_label= "New messages"; icon_classes= "h-7 w-7"}
  ; {icon= "filter-unread"; icon_label= "Notifications"; icon_classes= "h-8 w-8"}
  ; { icon= "reset"
    ; icon_label= "Reset all filters"
    ; icon_classes= "translate-x-1 h-6 w-6" }
  ; { icon= ""
    ; icon_label= "And enter a space by clicking on it !"
    ; icon_classes= "" } ]

let room_types =
  [ {color= "bg-room-chat"; room_label= "Chat"}
  ; {color= "bg-room-forum"; room_label= "Forum"}
  ; {color= "bg-room-statuses"; room_label= "Microblogging"}
  ; {color= "bg-room-media"; room_label= "Media sharing"} ]

let logged_in_index_view _model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* components *)
  let render_filter_item {icon; icon_label; icon_classes} =
    li
      [class' "flex items-center py-2"]
      [ i
          [class' "w-[40px] relative fill-none mr-2"]
          [Icons.icon icon ~class':icon_classes]
      ; text icon_label ]
  in
  let render_room_type {color; room_label} =
    li
      [class' "flex items-center py-2"]
      [span [class' (color ^ " w-4 h-4 m-2 rounded-full")] []; text room_label]
  in
  let render_filters_section =
    section
      [class' "p-4"]
      [ h1 [class' "text-3xl"] [text "Sidebar navigation"]
      ; ul
          [class' "my-3 py-1 border-t-2 border-dominant-soft-dark"]
          (List.map render_filter_item sidebar_filters) ]
  in
  let render_room_type_section =
    section
      [class' "p-4 "]
      [ h1 [class' "text-3xl"] [text "Room types"]
      ; ul
          [class' "my-3 py-1 border-t-2 border-dominant-soft-dark"]
          (List.map render_room_type room_types) ]
  in
  (* view *)
  div
    [ id "welcome-page"
    ; class' "h-full mx-auto md:mt-16 max-w-prose overflow-y-scroll" ]
    [ h1 [class' "text-3xl p-4"] [text (T.content_welcome ())]
    ; p
        [class' "p-4 border-t-2 border-dominant-soft-dark"]
        [ text
            "Posca is a social network which offers a new communication \
             approach. The central node of Posca is the communities which can \
             decide themselves of the shape of their space. Chat? Forum? \
             Microblogging? Image sharing? All of them? The community decides. \
             They're also autonomous in the choice of the moderation rules and \
             apply them." ]
    ; p
        [class' "p-4"]
        [text "On the top of all, Posca is decentralized and encrypted!"]
    ; div
        [class' "md:flex justify-between"]
        [render_filters_section; render_room_type_section] ]

let logged_out_index_view _model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' "mx-auto mt-16 max-w-prose"]
    [h3 [class' "text-center text-3xl"] [text (T.content_welcome ())]]

let view model =
  if Auth.is_logged_in () then logged_in_index_view model
  else logged_out_index_view model
