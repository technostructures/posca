open Timeline

let thread_preview room event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match Matrix.parse_message event with
  | Text {body; formatted_body= None} ->
      noNode
  | Text {body; formatted_body= Some formatted_body} ->
      noNode
  | Image image_params ->
      let event_id = event##getId () in
      let img_tag =
        Router.link ~key:event_id goTo
          (Room (Id room##roomId, Some event_id))
          [ Matrix.image_to_html
              ~classes:
                "max-h-full min-w-full object-cover align-bottom shadow-lg"
              image_params ]
      in
      let sender_before =
        Common_view.message_card_sender ~additional_classes:"flex p-4 md:hidden"
          room event
      in
      let sender_over =
        Common_view.message_card_sender
          ~additional_classes:
            "message-sender absolute left-0 top-0 hidden w-full flex-wrap \
             bg-dominant-light/85 p-2 opacity-0 transition-opacity \
             duration-300 group-hover:opacity-100 dark:bg-dominant-dark/70 \
             md:flex"
          ~large:false room event
      in
      let pills_over =
        div
          [ class'
              "absolute bottom-2 hidden w-full justify-around opacity-0 \
               transition-opacity duration-300 group-hover:opacity-100 md:flex"
          ]
          [ Common_view.replies_count_view room event
          ; Common_view.likes_count_view room event ]
      in
      let pills_after =
        div
          [class' "flex justify-around p-2 md:hidden"]
          [ Common_view.replies_count_view ~invert_colors:true room event
          ; Common_view.likes_count_view ~invert_colors:true room event ]
      in
      div
        ~unique:(event##getId ())
        [class' "flex grow flex-col"]
        [ sender_before
        ; div
            [ class' "group relative grow md:m-2 md:h-[30vh]"
            ; id (event##getId ()) ]
            [img_tag; sender_over; pills_over]
        ; pills_after ]
  | Video video_params ->
      let event_id = event##getId () in
      let controls_enabled = if Html.is_mobile () then true else false in
      let autoplay_enabled = if Html.is_mobile () then false else false in
      let video_tag =
        Router.link ~key:event_id goTo
          (Room (Id room##roomId, Some event_id))
          [ Matrix.video_to_html
              ~classes:"max-h-full min-w-full object-cover align-bottom "
              ~autoplay_enabled ~controls_enabled video_params ]
      in
      let sender_before =
        Common_view.message_card_sender ~additional_classes:"flex p-4 md:hidden"
          room event
      in
      let sender_over =
        Common_view.message_card_sender
          ~additional_classes:
            "message-sender absolute left-0 top-0 hidden w-full flex-wrap \
             bg-dominant-soft-light/85 p-2 opacity-0 transition-opacity \
             duration-300 group-hover:opacity-100 dark:bg-dominant-dark/70 \
             md:flex"
          ~large:false room event
      in
      let video_hover =
        div
          [ class'
              "absolute left-0 top-0 flex h-full w-full items-center \
               justify-center opacity-0 mix-blend-exclusion grayscale \
               transition-opacity duration-300 group-hover:opacity-100 \
               md:block" ]
          [ img
              [ class' "h-full min-w-full object-cover"
              ; src "fallback_thumbnail.png" ]
              [] ]
      in
      let pills_over =
        div
          [ class'
              "absolute bottom-2 hidden w-full justify-around opacity-0 \
               transition-opacity duration-300 group-hover:opacity-100 md:flex"
          ]
          [ Common_view.replies_count_view room event
          ; Common_view.likes_count_view room event ]
      in
      let pills_after =
        div
          [class' "flex justify-around p-2 md:hidden"]
          [ Common_view.replies_count_view ~invert_colors:true room event
          ; Common_view.likes_count_view ~invert_colors:true room event ]
      in
      div
        ~unique:(event##getId ())
        [class' "flex grow flex-col"]
        [ sender_before
        ; div
            [ class' "group relative grow md:m-2 md:h-[30vh]"
            ; id (event##getId ()) ]
            [video_hover; video_tag; sender_over; pills_over]
        ; pills_after ]

let view (model : Room.model) timeline room events =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let message_list =
    events |> Event.sort
    |. Belt.Array.map (thread_preview room)
    |> Belt.List.fromArray
  in
  [ div
      ~unique:(room##roomId ^ "media")
      [ id "message-grid"
      ; class' "flex flex-wrap overflow-y-scroll"
      ; Scroll.on_scroll scrolled ]
      (message_list @ [div [class' "grow-10"] []]) ]
