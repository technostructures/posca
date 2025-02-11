open Timeline
open Tea.Html
open Tea.Html.Attributes

let sender_before_view room event =
  Common_view.message_card_sender ~additional_classes:"flex p-4 md:hidden" room
    event

let sender_over_view room event =
  Common_view.message_card_sender
    ~additional_classes:
      "message-sender absolute left-0 top-0 hidden w-full flex-wrap \
       bg-dominant-light/85 p-2 opacity-0 transition-opacity duration-300 \
       group-hover:opacity-100 dark:bg-dominant-dark/70 md:flex"
    ~large:false room event

let pills_over_view room event =
  div
    [ class'
        "absolute bottom-2 hidden w-full justify-around opacity-0 \
         transition-opacity duration-300 group-hover:opacity-100 md:flex" ]
    [ Common_view.replies_count_view room event
    ; Common_view.likes_count_view room event ]

let pills_after_view room event =
  div
    [ class'
        "flex justify-around p-2 mx-4 border-b-2 border-dominant-light \
         dark:border-dominant-soft-dark md:hidden" ]
    [ Common_view.replies_count_view ~invert_colors:true room event
    ; Common_view.likes_count_view ~invert_colors:true room event ]

let thread_preview room event =
  match Matrix.parse_message event with
  | Text _ ->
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
      div
        ~unique:(event##getId ())
        [class' "flex grow flex-col"]
        [ sender_before_view room event
        ; div
            [ class' "group relative grow md:m-2 md:h-[30vh]"
            ; id (event##getId ()) ]
            [img_tag; sender_over_view room event; pills_over_view room event]
        ; pills_after_view room event ]
  | Video video_params ->
      let event_id = event##getId () in
      let controls_enabled = if Html.is_mobile () then true else false in
      let play_on_hover = if Html.is_mobile () then false else true in
      let muted = if Html.is_mobile () then false else true in
      let video_content =
        Matrix.video_to_html ~fit:"cover"
          ~classes:"md:max-h-full min-w-full h-full align-bottom max-h-[80vh] "
          ~controls_enabled ~play_on_hover ~muted video_params
      in
      let pills_content =
        Router.link ~key:event_id goTo
          (Room (Id room##roomId, Some event_id))
          [ div
              [class' "absolute bottom-0 left-0 right-0"]
              [pills_over_view room event] ]
      in
      let pills_after =
        Router.link ~key:(event_id ^ "_after") goTo
          (Room (Id room##roomId, Some event_id))
          [pills_after_view room event]
      in
      (* let video_tag =
           Router.link ~key:event_id goTo
             (Room (Id room##roomId, Some event_id))
             [ Matrix.video_to_html ~fit:"cover"
                 ~classes:
                   "md:max-h-full min-w-full h-full align-bottom max-h-[80vh]"
                 ~controls_enabled ~play_on_hover ~muted video_params ]
         in *)

      (* let video_hover = *)
      (*   div *)
      (*     [ class' *)
      (* "absolute left-0 top-0 flex h-full w-full items-center \ *)
         (*          justify-center opacity-0 mix-blend-exclusion grayscale \ *)
         (*          transition-opacity duration-300 group-hover:opacity-100 \ *)
         (*          md:block" ] *)
      (*     [ img *)
      (*         [ class' "h-full min-w-full object-cover" *)
      (*         ; src "fallback_thumbnail.png" ] *)
      (*         [] ] *)
      (* in *)
      div
        ~unique:(event##getId ())
        [class' "flex grow flex-col"]
        [ sender_before_view room event
        ; div
            [ class' "group relative grow md:m-2 md:h-[30vh]"
            ; id (event##getId ()) ]
            [ (* video_hover *)
              video_content
            ; sender_over_view room event
            ; pills_content ]
        ; pills_after ]

let view room events =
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
