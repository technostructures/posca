open Timeline

let thread_preview room event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match Matrix.parse_message event with
  | Text (Body body) ->
      noNode
  | Text (FormattedBody formatted_body) ->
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
            "message-sender absolute left-0 top-0 hidden w-full flex-wrap \n\
            \             bg-dominant-light/85 p-2 opacity-0 \
             transition-opacity duration-300 group-hover:opacity-100 \
             dark:bg-dominant-dark/50 md:flex"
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
              ~classes:
                "max-h-full min-w-full object-cover align-bottom \
                 transition-opacity duration-300 opacity-100 \
                 md:group-hover:opacity-40"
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
             bg-dominant-dark/50 p-2 opacity-0 transition-opacity duration-300 \
             group-hover:opacity-100 md:flex"
          ~large:false room event
      in
      let video_hover =
        div
          [ class'
              "absolute top-0 left-0 h-full w-full flex items-center \
               transition-opacity duration-300 opacity-0 \
               group-hover:opacity-100 justify-center hidden md:block" ]
          [ img
              [ class' "h-full min-w-full object-cover"
              ; src "public/fallback_thumbnail.png" ]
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
      (message_list @ [div [class' "grow-[10]"] []]) ]
