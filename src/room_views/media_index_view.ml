open Timeline
open Tea.Html
open Tea.Html.Attributes

let sender_before_view room event =
  Common_view.message_card_sender ~is_focused:true
    ~layout:Common_view.sender_media_layout
    ~additional_classes:"flex p-2 md:hidden" room event

let sender_over_view room event =
  Common_view.message_card_sender ~is_focused:true
    ~layout:Common_view.sender_media_layout
    ~additional_classes:
      "message-sender absolute top-0 left-0 hidden w-full bg-dominant-light/85 \
       p-2 opacity-0 backdrop-blur-xs transition-opacity duration-300 \
       group-hover:opacity-100 md:flex dark:bg-dominant-dark/70"
    ~large:false room event

let pills_over_view room event event_id =
  div
    [class' "absolute right-0 bottom-0 left-0"]
    [ div
        [ class'
            "absolute bottom-2 hidden w-full justify-around opacity-0 \
             transition-opacity duration-300 group-hover:opacity-100 md:flex" ]
        [ Common_view.replies_count_view
            ~msg:(goTo (Room (Id room##roomId, Some event_id)))
            room event
        ; Common_view.likes_count_view room event ] ]

let pills_after_view room event event_id =
  div
    [ class'
        "mx-4 flex justify-around border-b-2 border-dominant-soft-light p-2 \
         md:hidden dark:border-dominant-soft-dark" ]
    [ Common_view.replies_count_view ~invert_colors:true
        ~msg:(goTo (Room (Id room##roomId, Some event_id)))
        room event
    ; Common_view.likes_count_view ~invert_colors:true room event ]

let thread_preview room event =
  match Matrix_event.parse_message event with
  | Redacted ->
      noNode
  | Text _ ->
      noNode
  | StateEvent _ ->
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
        [class' "flex grow snap-center snap-always flex-col"]
        [ sender_before_view room event
        ; div
            [ class' "group min-w-[20vh] grow md:relative md:m-2 md:h-[30vh]"
            ; id (event##getId ()) ]
            [ img_tag
            ; sender_over_view room event
            ; pills_over_view room event event_id ]
        ; pills_after_view room event event_id ]
  | Video video_params ->
      let event_id = event##getId () in
      let controls_enabled = if Html.is_mobile () then true else false in
      let play_on_hover = if Html.is_mobile () then false else true in
      let muted = if Html.is_mobile () then false else true in
      let fit = if Html.is_mobile () then "contain" else "cover" in
      let video_content =
        Media_components.video_to_html
          ~classes:
            "h-full max-h-[calc(100vh-18rem)] min-w-full align-bottom \
             md:max-h-full "
          ~controls_enabled ~play_on_hover ~muted ~fit video_params
      in
      let play_icon =
        div
          (* center arrow icon : *)
          (* top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 \ *)
          [ class'
              "absolute bottom-2 left-2 size-fit opacity-100 \
               mix-blend-exclusion invert transition-opacity duration-300 \
               group-hover:opacity-0 dark:invert-0" ]
          [Icons.icon ~class':"size-[7vh]!" "play-video"]
      in
      let video_tag =
        if Html.is_mobile () then video_content
        else
          Router.link ~key:event_id goTo
            (Room (Id room##roomId, Some event_id))
            [video_content; play_icon]
      in
      div ~unique:event_id
        [class' "flex grow snap-center snap-always flex-col"]
        [ sender_before_view room event
        ; div
            [ class' "group relative min-w-[20vh] grow md:m-2 md:h-[30vh]"
            ; id event_id ]
            [ video_tag
            ; sender_over_view room event
            ; pills_over_view room event event_id ]
        ; pills_after_view room event event_id ]
  | Audio audio_params ->
      let event_id = event##getId () in
      let controls_enabled = if Html.is_mobile () then true else false in
      let muted = if Html.is_mobile () then false else true in
      let audio_content =
        Media_components.audio_to_html
          ~classes:
            "h-full max-h-[calc(100vh-18rem)] w-full min-w-44 align-bottom \
             md:max-h-full "
          ~controls_enabled ~muted audio_params
      in
      let play_icon =
        div
          (* center arrow icon : *)
          (* top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 \ *)
          [ class'
              "absolute bottom-2 left-2 size-fit opacity-100 \
               mix-blend-exclusion invert transition-opacity duration-300 \
               group-hover:opacity-0 dark:mix-blend-normal dark:invert-0" ]
          [Icons.icon ~class':"size-[5vh]!" "play-video"]
      in
      let audio_placeholder =
        div
          [ class'
              "flex h-full items-center justify-center bg-dominant-soft-light \
               dark:bg-dominant-soft-dark" ]
          [ Icons.icon ~class':"ml-4 hidden size-[20vh]! dark:block" "sound"
          ; Icons.icon ~class':"ml-4 block size-[20vh]! dark:hidden"
              "sound-cafe" ]
      in
      let audio_tag =
        if Html.is_mobile () then audio_content
        else
          Router.link ~key:event_id goTo
            (Room (Id room##roomId, Some event_id))
            [audio_placeholder; (* audio_content;  *) play_icon]
      in
      div ~unique:event_id
        [class' "flex grow snap-center snap-always flex-col"]
        [ sender_before_view room event
        ; div
            [ class' "group relative min-w-[20vh] grow md:m-2 md:h-[30vh]"
            ; id event_id ]
            [ audio_tag
            ; sender_over_view room event
            ; pills_over_view room event event_id ]
        ; pills_after_view room event event_id ]

let view timeline room events =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  Event.sort events ;
  let message_list =
    Belt.Array.map events (thread_preview room) |> Belt.List.fromArray
  in
  [ div
      [class' "relative h-full"]
      [ Common_view.go_to_live_button room##roomId timeline.scroll `Up goToLive
          "top-8 right-8"
      ; div
          ~unique:(room##roomId ^ "media")
          ( class'
              "absolute flex h-full w-full snap-y snap-mandatory flex-wrap \
               overflow-x-hidden overflow-y-scroll md:snap-none"
          :: Scroll.scrolled_element_props room##roomId timeline.scroll scrolled
          )
          ( [ Common_view.end_timeline_spinner ~classes:"snap-start snap-always"
                timeline ]
          @ message_list
          @ [ Common_view.start_timeline_spinner ~classes:"snap-end snap-always"
                timeline ]
          @ [div [class' "grow-10"] []] ) ] ]
