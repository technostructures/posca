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
    ; icon_classes= "translate-x-1 h-6 w-6" } ]

let room_types =
  [ {color= "bg-room-chat"; room_label= "Chat"}
  ; {color= "bg-room-forum"; room_label= "Forum"}
  ; {color= "bg-room-statuses"; room_label= "Microblogging"}
  ; {color= "bg-room-media"; room_label= "Media sharing"} ]

let filters_section () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let filter_item {icon; icon_label; icon_classes} =
    li
      [class' "flex items-center py-2"]
      [ i
          [ class'
              "w-[40px] relative stroke-contrast-light \
               dark:stroke-contrast-dark fill-none mr-2" ]
          [Icons.icon icon ~class':icon_classes]
      ; text icon_label ]
  in
  section
    [class' "py-4"]
    [ h1 [class' "text-3xl font-semibold"] [text "Sidebar navigation"]
    ; ul
        [ class'
            "my-3 py-1 px-2 md:px-0 border-t-2 border-dominant-soft-light \
             dark:border-dominant-soft-dark" ]
        (List.map filter_item sidebar_filters)
    ; p [class' "px-2 md:px-0"] [text "And enter a space by clicking on it !"]
    ]

let room_type_section () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let room_type {color; room_label} =
    li
      [class' "flex items-center py-2"]
      [ span [class' (color ^ " w-4 h-4 my-2 ml-2 mr-5 rounded-full")] []
      ; text room_label ]
  in
  section
    [class' "py-4 "]
    [ h1 [class' "text-3xl font-semibold"] [text "Room types"]
    ; ul
        [ class'
            "my-3 py-1 px-2 md:px-0 border-t-2 border-dominant-soft-light \
             dark:border-dominant-soft-dark" ]
        (List.map room_type room_types) ]
