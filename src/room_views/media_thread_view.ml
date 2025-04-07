open Timeline
open Tea.Html
open Tea.Html.Attributes

let pills_after_view room root_event =
  div
    [class' "hidden justify-end gap-8 px-5 md:flex"]
    [ Common_view.replies_count_view ~invert_colors:true room root_event
    ; Common_view.likes_count_view ~invert_colors:true room root_event ]

let comments_part_view model room timeline root_event =
  let message_list =
    Belt.Set.String.toArray (Event.get_state root_event).children
    |. Belt.Array.keepMap (fun child_id ->
           room##findEventById child_id |> Js.Undefined.toOption )
    |> Event.sort
    |. Belt.Array.map (fun event ->
           Common_view.tree_of_cards ~large:false ~timeline ~model ~room ~event
             ~on_click:(fun room event ->
               goTo @@ Room (Id room##roomId, Some (event##getId ())) )
             () )
    |> Belt.List.fromArray
  in
  div [class' ""] message_list

let sender_before_view room root_event =
  let sender_before_custom_layout room event ~avatar_view ~user_name_view
      ~user_id_view ~large ~additional_classes =
    let open Tea.Html in
    let open Tea.Html.Attributes in
    let message_dropdown dropdown_classes =
      Components.ClickDropdown.element
        ("font-light " ^ dropdown_classes)
        ~items:
          [ Components.button_link ~icon:"edit" "Edit"
          ; Components.button_link ~icon:"delete" "Delete"
              ~msg:showDeleteMessageModal ]
        ~button_icon:"room-menu" ~button_label:"More"
    in
    div
      [ classList
          [ ( "@container z-40 flex w-full md:items-start justify-between \
               md:gap-4 " ^ additional_classes
            , true )
          ; ("md:min-w-[400px]", large) ] ]
      [ div
          [class' "flex max-w-2/3 items-center"]
          [avatar_view; div [] [user_name_view; user_id_view]]
      ; div
          [class' "flex flex-wrap w-1/3 justify-end "]
          [ Common_view.time_view room event ""
              "md:@max-[350px]:hidden whitespace-nowrap text-sm italic \
               text-contrast-light/70 dark:text-contrast-dark/70"
          ; message_dropdown "" ] ]
  in
  div
    [class' "flex p-4 w-full md:hidden "]
    [ Common_view.message_card_sender room root_event
        ~layout:sender_before_custom_layout ]

let thread_view (model : Room.model) room timeline root_event current_event =
  match Matrix_event.parse_message root_event with
  | Redacted ->
      div
        [ class'
            "flex flex-row items-center text-contrast-light/50 \
             dark:text-contrast-dark/50" ]
        [Icons.icon "trash"; span [class' "ml-2"] [text "Message deleted"]]
  | Text _ ->
      div []
        [ text
            "Thread is not an image thread, use another display mode to see it."
        ]
  | Image image_params ->
      let state = Event.get_state root_event in
      let img_tag =
        Media_components.image_to_html
          ~classes:"max-h-full max-w-full shadow-lg" ~width:None ~height:None
          ~resize_method:None image_params
      in
      let reply_box =
        if room##maySendMessage () && state.reply_editor.state != Closed then
          Common_view.message_card_reply_box root_event state
        else noNode
      in
      div
        ~unique:(root_event##getId ())
        [class' "flex grow flex-col overflow-auto md:flex-row"]
        [ sender_before_view room root_event
        ; div
            [ class' "mb-4 flex grow items-center justify-center"
            ; id (root_event##getId ()) ]
            [img_tag]
          (* bg-dominant-soft-light dark:bg-dominant-soft-dark *)
        ; div
            [class' ""]
            [ div
                [ class'
                    "max-h-full overflow-y-auto overflow-x-hidden md:w-[500px]"
                ]
                [ div
                    [class' "flex"]
                    [ Common_view.message_card_sender
                        ~layout:Common_view.sender_media_layout
                        ~additional_classes:
                          "m-4 hidden md:block md:flex md:justify-between" room
                        root_event
                      (* ; Common_view.message_dropdown "mt-6 hidden md:block" *)
                    ; Common_view.delete_message_modal current_event ]
                ; pills_after_view room root_event
                ; reply_box
                ; Common_view.thread_buttons
                    ~additional_classes:
                      "bg-transparent !left-8 !top-0 z-50 !float-none \
                       justify-center py-2 "
                    room current_event
                ; comments_part_view model room timeline root_event ] ] ]
  | Video video_params ->
      let video_tag =
        Media_components.video_to_html
          ~classes:"md:absolute top-0 left-0 w-full h-full max-h-[80vh]"
          ~autoplay_enabled:true ~controls_enabled:true video_params
      in
      div
        ~unique:(root_event##getId ())
        [class' "flex grow flex-col overflow-auto md:flex-row"]
        [ sender_before_view room root_event
        ; div
            [ class' "md:m-4 flex grow items-center justify-center relative"
            ; id (root_event##getId ()) ]
            [video_tag]
          (* bg-dominant-soft-dark *)
        ; div
            [class' ""]
            [ div
                [ class'
                    "max-h-full overflow-x-hidden overflow-y-auto md:w-[500px]"
                ]
                [ div
                    [class' "flex"]
                    [ Common_view.message_card_sender
                        ~layout:Common_view.sender_media_layout
                        ~additional_classes:
                          "m-4 hidden md:block md:flex md:justify-between" room
                        root_event
                      (* ; Common_view.message_dropdown "mt-6 hidden md:block" *)
                    ; Common_view.delete_message_modal current_event ]
                ; pills_after_view room root_event
                ; Common_view.thread_buttons
                    ~additional_classes:
                      "bg-transparent !left-8 !top-0 z-50 !float-none \
                       justify-center py-2 "
                    room current_event
                ; comments_part_view model room timeline root_event ] ] ]
  | Audio audio_params ->
      let audio_tag =
        Media_components.audio_to_html ~classes:"w-full " ~autoplay_enabled:true
          audio_params
      in
      div
        ~unique:(root_event##getId ())
        [class' "flex grow flex-col overflow-auto md:flex-row"]
        [ sender_before_view room root_event
        ; div
            [ class' "md:m-4 flex grow items-center justify-center relative"
            ; id (root_event##getId ()) ]
            [audio_tag]
          (* bg-dominant-soft-dark *)
        ; div
            [class' ""]
            [ div
                [class' "max-h-full overflow-y-auto md:w-[500px]"]
                [ Common_view.message_card_sender
                    ~layout:Common_view.sender_media_layout
                    ~additional_classes:
                      "p-4 hidden md:block md:flex md:justify-between" room
                    root_event
                ; pills_after_view room root_event
                ; Common_view.thread_buttons
                    ~additional_classes:
                      "bg-transparent !left-8 !top-0 z-50 !float-none \
                       justify-center py-2 "
                    room current_event
                ; comments_part_view model room timeline root_event ] ] ]

let view (model : Room.model) timeline room root_event current_event =
  [ thread_view model room timeline root_event current_event
  ; Common_view.delete_message_modal root_event ]
