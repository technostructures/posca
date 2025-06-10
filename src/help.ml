type navigation_filter = {icon: string; icon_label: string; icon_classes: string}

type room_type = {color: string; room_label: string}

let sidebar_filters () =
  [ { icon= "filter-space"
    ; icon_label= T.help_filter_spaces ()
    ; icon_classes= "h-8 w-8" }
  ; { icon= "filter-room"
    ; icon_label= T.help_filter_rooms ()
    ; icon_classes= "h-8 w-8" }
  ; { icon= "filter-direct"
    ; icon_label= T.help_filter_direct_messages ()
    ; icon_classes= "h-8 w-8" }
  ; { icon= "filter-favourite"
    ; icon_label= T.help_filter_favorites ()
    ; icon_classes= "h-8 w-8" }
    (* ; {icon= "filter-new"; icon_label= "New messages"; icon_classes= "h-7 w-7"} *)
    (* ; {icon= "filter-unread"; icon_label= "Notifications"; icon_classes= "h-8 w-8"} *)
  ; { icon= "reset"
    ; icon_label= T.help_filter_reset ()
    ; icon_classes= "h-6 w-6 translate-x-1" } ]

let room_types () =
  [ { color= "bg-room-chat-light dark:bg-room-chat-dark"
    ; room_label= T.help_room_type_chat () }
  ; { color= "bg-room-forum-light dark:bg-room-forum-dark"
    ; room_label= T.help_room_type_forum () }
  ; { color= "bg-room-microblogging-light dark:bg-room-microblogging-dark"
    ; room_label= T.help_room_type_microblogging () }
  ; { color= "bg-room-media-light dark:bg-room-media-dark"
    ; room_label= T.help_room_type_media () } ]

let filters_section () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let filter_item {icon; icon_label; icon_classes} =
    li
      [class' "flex items-center py-2"]
      [ i
          [ class'
              "relative mr-2 w-[40px] fill-none stroke-contrast-light \
               dark:stroke-contrast-dark" ]
          [Icons.icon icon ~class':icon_classes]
      ; text icon_label ]
  in
  section
    [class' "py-4"]
    [ h1
        [class' "text-3xl font-semibold"]
        [text (T.help_sidebar_filters_title ())]
    ; ul
        [ class'
            "my-3 border-t-2 border-dominant-soft-light px-2 py-1 md:px-0 \
             dark:border-dominant-soft-dark" ]
        (List.map filter_item (sidebar_filters ()))
    ; p [class' "px-2 md:px-0"] [text (T.help_focus_space_instruction ())] ]

let room_type_section () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let room_type {color; room_label} =
    li
      [class' "flex items-center py-2"]
      [ span [class' (color ^ " my-2 mr-5 ml-2 h-4 w-4 rounded-full")] []
      ; text room_label ]
  in
  section
    [class' "py-4 "]
    [ h1 [class' "text-3xl font-semibold"] [text (T.help_room_types_title ())]
    ; ul
        [ class'
            "my-3 border-t-2 border-dominant-soft-light px-2 py-1 md:px-0 \
             dark:border-dominant-soft-dark" ]
        (List.map room_type (room_types ())) ]
