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

let pills_after room event event_id =
  Router.link ~key:(event_id ^ "_after") goTo
    (Room (Id room##roomId, Some event_id))
    [pills_after_view room event]

let pills_over room event event_id =
  div
    [class' "absolute bottom-0 left-0 right-0"]
    [ ( if Html.is_mobile () then
          Router.link ~key:event_id goTo
            (Room (Id room##roomId, Some event_id))
            [pills_over_view room event]
        else pills_over_view room event ) ]

let thread_preview room event =
  match Matrix_event.parse_message event with
  | Text _ ->
      noNode
  | Image image_params ->
      let event_id = event##getId () in
      let img_tag =
        Router.link ~key:event_id goTo
          (Room (Id room##roomId, Some event_id))
          [ Media_components.image_to_html
              ~classes:
                "max-h-full min-w-full object-cover align-bottom shadow-lg"
              image_params ]
      in
      div
        ~unique:(event##getId ())
        [class' "flex grow flex-col snap-center snap-always"]
        [ sender_before_view room event
        ; div
            [ class' "group relative grow md:m-2 md:h-[30vh]"
            ; id (event##getId ()) ]
            [ img_tag
            ; sender_over_view room event
            ; pills_over room event event_id ]
        ; pills_after room event event_id ]
  | Video video_params ->
      let event_id = event##getId () in
      let controls_enabled = if Html.is_mobile () then true else false in
      let play_on_hover = if Html.is_mobile () then false else true in
      let muted = if Html.is_mobile () then false else true in
      let fit = if Html.is_mobile () then "contain" else "cover" in
      let video_content =
        Media_components.video_to_html ~fit
          ~classes:
            "md:max-h-full min-w-full h-full align-bottom \
             max-h-[calc(100vh-18rem)] "
          ~controls_enabled ~play_on_hover ~muted video_params
      in
      let play_icon =
        div
          (* center arrow icon : *)
          (* top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 \ *)
          [ class'
              "absolute bottom-2 left-2 size-fit opacity-100 invert \
               dark:invert-0 mix-blend-exclusion transition-opacity \
               duration-300 group-hover:opacity-0" ]
          [Icons.icon ~class':"!size-[7vh]" "play-video"]
      in
      (* let video_hover =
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
         in *)
      let video_tag =
        if Html.is_mobile () then video_content
        else
          Router.link ~key:event_id goTo
            (Room (Id room##roomId, Some event_id))
            [video_content; play_icon]
      in
      div ~unique:event_id
        [class' "flex grow flex-col snap-center snap-always"]
        [ sender_before_view room event
        ; div
            [class' "group relative grow md:m-2 md:h-[30vh]"; id event_id]
            [ video_tag
            ; sender_over_view room event
            ; pills_over room event event_id ]
        ; pills_after room event event_id ]
  | Audio audio_params ->
      let event_id = event##getId () in
      let controls_enabled = if Html.is_mobile () then true else false in
      let muted = if Html.is_mobile () then false else true in
      let audio_content =
        Media_components.audio_to_html
          ~classes:
            "md:max-h-full min-w-44 w-full h-full align-bottom \
             max-h-[calc(100vh-18rem)] "
          ~controls_enabled ~muted audio_params
      in
      let play_icon =
        div
          (* center arrow icon : *)
          (* top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 \ *)
          [ class'
              "absolute bottom-2 left-2 size-fit opacity-100 invert \
               dark:invert-0 mix-blend-exclusion transition-opacity \
               duration-300 group-hover:opacity-0" ]
          [Icons.icon ~class':"!size-[7vh]" "play-video"]
      in
      let audio_tag =
        if Html.is_mobile () then audio_content
        else
          Router.link ~key:event_id goTo
            (Room (Id room##roomId, Some event_id))
            [audio_content; play_icon]
      in
      div ~unique:event_id
        [class' "flex grow flex-col snap-center snap-always"]
        [ sender_before_view room event
        ; div
            [class' "group relative grow md:m-2 md:h-[30vh]"; id event_id]
            [ audio_tag
            ; sender_over_view room event
            ; pills_over room event event_id ]
        ; pills_after room event event_id ]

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
      ; class'
          "flex flex-wrap overflow-y-scroll snap-y snap-mandatory md:snap-none"
      ; Scroll.on_scroll scrolled ]
      (message_list @ [div [class' "grow-10"] []]) ]
