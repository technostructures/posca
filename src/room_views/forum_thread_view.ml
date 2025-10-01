open Timeline
open Tea.Html
open Tea.Html.Attributes

let sender_name_view sender =
  let user_name_view =
    div
      [class' "mr-2 line-clamp-1 flex-auto text-xl font-bold"]
      [text sender##rawDisplayName]
  in
  let user_id_view =
    div
      [ class'
          "mr-2 flex-auto text-xs text-contrast-light/50 italic \
           dark:text-contrast-dark/50" ]
      [text sender##userId]
  in
  div
    [class' "flex items-start gap-2"]
    [ div
        [class' "flex flex-col gap-2 md:flex-row md:items-center"]
        [user_name_view; user_id_view] ]

let thread_connector_common =
  "before:border-l-dominant-contrast-light \
   dark:before:border-l-dominant-contrast-dark before:absolute"

let thread_connector_indented_arrow =
  "before:left-12 before:mt-17 before:h-0 before:w-0 before:border-y-8 \
   before:border-l-8 before:border-y-transparent before:md:left-17 \
   before:md:mt-19 " ^ thread_connector_common

let thread_connector_children =
  "relative before:-top-15 before:bottom-5 before:left-12 before:border-l-2 \
   before:md:left-17 " ^ thread_connector_common

let thread_connector_ancestor =
  "relative before:top-10 before:-bottom-10 before:left-7 before:z-1 \
   before:border-l-2 before:md:left-12 " ^ thread_connector_common

let score_view room event =
  let event_id = event##getId () in
  let score_button icon reaction msg =
    let key_prefix, msg, additional_classes =
      match reaction with
      | Some reaction ->
          ( "unreact"
          , redactReaction reaction
          , "bg-dominant-light shadow-md dark:border-contrast-dark" )
      | None ->
          ( "react"
          , eventMsg event msg
          , "bg-dominant-soft-light dark:border-dominant-dark" )
    in
    let btn_classes =
      "h-8 w-8 cursor-pointer rounded-full border-2 border-contrast-light \
       text-center text-xl dark:bg-dominant-soft-dark " ^ additional_classes
    in
    let maybe_link = if room##maySendMessage () then Some msg else None in
    match maybe_link with
    | Some msg ->
        a ~unique:(key_prefix ^ event_id)
          ([class' btn_classes] @ [Tea.Html.Events.onClick msg])
          [text icon]
    | None ->
        span [class' btn_classes] [text icon]
  in
  let upvote_button =
    score_button "+" (Matrix.personal_upvote room event_id) Upvote
  in
  let downvote_button =
    score_button "-" (Matrix.personal_downvote room event_id) Downvote
  in
  div
    [ class'
        "my-1 flex h-fit w-fit rounded-3xl bg-linear-to-r from-dominant-light \
         to-dominant-soft-light dark:from-dominant-dark \
         dark:to-dominant-soft-dark " ]
    [ upvote_button
    ; span
        [class' "py-1 pr-5 pl-2"]
        [text (string_of_int (Matrix.score room event_id))]
    ; downvote_button ]

let sender_avatar_view ~is_focused ~size sender =
  let classes =
    "z-1 "
    ^
    if is_focused then "!bg-dominant-light dark:!bg-dominant-dark"
    else "!bg-dominant-soft-light dark:!bg-dominant-soft-dark"
  in
  Components.Avatar.circle ~classes ~size (RoomMember sender)

let reply_box ~room ~timeline ~event ~state =
  let event_id = event##getId () in
  if room##maySendMessage () && timeline.current_reply_box = Some event_id then
    Common_view.message_card_reply_box event state
  else noNode

let message_layout ~avatar_size ~is_focused ~room ~timeline ~event ~state
    ?(right_part = noNode) ?(bottom_part = noNode) ?(top_part_class = "")
    ~class_prop () =
  let sender_avatar_view =
    match event##sender |> Js.Nullable.toOption with
    | None ->
        Tea.Html.noNode
    | Some sender ->
        sender_avatar_view ~is_focused ~size:avatar_size sender
  in
  let sender_name_view =
    match event##sender |> Js.Nullable.toOption with
    | None ->
        Tea.Html.noNode
    | Some sender ->
        sender_name_view sender
  in
  let top_part =
    div
      [class' ("flex grow flex-row gap-2 p-2 md:gap-4 " ^ top_part_class)]
      [ sender_avatar_view
      ; div
          [class' "flex w-full flex-col md:gap-4"]
          [ (* message_view_sender room event *)
            div
              [class' "flex flex-row justify-between"]
              [ sender_name_view
              ; div
                  [class' "flex flex-col items-end md:flex-row md:items-start"]
                  [ Common_view.time_view room event "min-w-[60px] text-right"
                      "text-sm text-alternate-gray italic"
                  ; Common_view.message_actions_dropdown room event
                      "md:mr-auto md:hidden" ] ]
          ; div [class' "grow"] [right_part] ] ]
  in
  div
    [class' "w-full"]
    [ div [class_prop]
        (* [class' "min-w-full rounded-2xl dark:bg-dominant-soft-dark"] *)
        [ div
            [class' "group flex flex-row "]
            [ div
                [class' "flex grow flex-col"]
                [ div [class' "flex grow flex-col"] [top_part; bottom_part]
                ; div
                    [class' "flex w-full flex-row justify-end gap-8"]
                    [ score_view room event
                    ; Common_view.replies_count_view ~msg:(ReplyBoxUpdate event)
                        ~invert_colors:true room event ] ]
            ; Common_view.message_actions_dropdown room event
                "hidden group-hover:visible md:invisible md:mr-auto md:block" ]
        ; div [class' "md:ml-2"] [reply_box ~room ~timeline ~event ~state] ] ]

let message_body_view ?(should_remove_title = false) room event message =
  let event_id = event##getId () in
  a ~key:event_id
    [ class' "cursor-pointer"
    ; Tea.Html.Events.onClick @@ goTo @@ Room (Id room##roomId, Some event_id)
    ]
    [Common_view.message_body event message ~should_remove_title]

let message_bg_classes is_focused =
  if is_focused then "bg-dominant-soft-light dark:bg-dominant-soft-dark"
  else "bg-dominant-light dark:bg-dominant-dark"

let root_message_view ~room ~timeline ~event ~message ~title =
  let state = Event.get_state event in
  let is_focused = match state.show_children with All -> true | _ -> false in
  let class_prop =
    class' ("mr-5 ml-5 grow md:p-5 " ^ message_bg_classes is_focused)
  in
  let right_part = h1 [class' "text-3xl font-bold"] [text title] in
  let bottom_part =
    div
      [class' "r-2"]
      [message_body_view ~should_remove_title:true room event message]
  in
  message_layout ~avatar_size:ExtraLarge ~is_focused ~room ~timeline ~event
    ~state ~right_part ~bottom_part ~class_prop ()

let message_view_inner ~room ~timeline ~event ~message ~has_left_sibling
    ~has_right_sibling =
  let state = Event.get_state event in
  let is_focused = match state.show_children with All -> true | _ -> false in
  let shows_children =
    match state.show_children with None -> false | _ -> true
  in
  let class_prop =
    classList
      [ ("grow md:p-5 " ^ message_bg_classes is_focused, true)
      ; ( thread_connector_ancestor
        , shows_children && Belt.Set.String.size state.children != 0 )
      ; ("ml-5", not has_left_sibling)
      ; ("mr-5", not has_right_sibling) ]
  in
  let right_part = div [] [message_body_view room event message] in
  message_layout ~avatar_size:Large ~is_focused ~room ~timeline ~event ~state
    ~right_part ~class_prop ()

let message_view_inner_indented ~room ~timeline ~event ~message =
  let state = Event.get_state event in
  let class_prop = class' ("grow md:p-5 " ^ message_bg_classes false) in
  let bottom_part =
    div
      [class' "pr-2 pb-2 pl-13 md:pl-16"]
      [message_body_view room event message]
  in
  let avatar_size =
    if Html.is_mobile () then Components.Avatar.Medium else Large
  in
  let top_part_class = "pb-0 pl-11 md:pl-14" in
  message_layout ~avatar_size ~is_focused:false ~top_part_class ~room ~timeline
    ~event ~state ~bottom_part ~class_prop ()

let arrow_button icon room key event =
  div
    [class' "flex w-5 flex-row items-center"]
    [ a ~key
        [ class' "cursor-pointer"
        ; Tea.Html.Events.onClick @@ goTo
          @@ Room (Id room##roomId, Some (event##getId ())) ]
        [Icons.icon ~class':"h-5 w-5" icon] ]

let container_view ~room ~timeline ~event ~message ~children ~level ~is_indented
    ~opts ?left_sibling ?right_sibling () =
  let _ = level in
  let () = opts in
  let event_id = event##getId () in
  let state = Event.get_state event in
  let arrow icon = function
    | Some e ->
        arrow_button icon room event_id e
    | None ->
        noNode
  in
  let children_view =
    match state.show_children with
    | All ->
        div
          [ classList
              [ ("mr-5 pl-5", true)
              ; ( thread_connector_children
                , Belt.Set.String.size state.children != 0 ) ] ]
          children
    | One _ ->
        div [noProp] children
    | None ->
        noNode
  in
  let message_view_inner =
    if is_indented then
      message_view_inner_indented ~room ~timeline ~event ~message
    else
      message_view_inner ~room ~timeline ~event ~message
        ~has_left_sibling:(Belt.Option.isSome left_sibling)
        ~has_right_sibling:(Belt.Option.isSome right_sibling)
  in
  div
    ~unique:(event##getId ())
    [class' ""]
    [ div
        [classList [(thread_connector_indented_arrow, is_indented)]; id event_id]
        [ div
            [class' "flex flex-row items-stretch pb-2"]
            [ arrow "chevron-left" left_sibling
            ; message_view_inner
            ; arrow "chevron-right" right_sibling ]
        ; children_view ] ]

let message_view ~model ~timeline ~room ~event ~message =
  message_tree ~model ~timeline ~room ~event ~message ~container_view ~opts:()
    ~reverse:true ()

let reply_root_box timeline room =
  if room##maySendMessage () && timeline.send_editor.state != Closed then
    Editor.view
      ~container_classes:
        "border-t-2 border-dominant-soft-light dark:border-dominant-soft-dark"
      timeline.send_editor
    |> Vdom.map (fun msg -> editorMsg msg)
  else noNode

let thread_view model timeline room root_event root_title root_message =
  (* let reply_link =
    if room##maySendMessage () then
      let _key_prefix, msg =
        if timeline.send_editor.state != Closed then ("hide", hideSendBox)
        else ("close", showSendBox)
      in
      (* TODO: use key_prefix for unique *)
      Components.button_link ~msg
        ~classes:
          "mr-20 w-fit cursor-pointer rounded-lg border-2 bg-dominant-light \
           px-8 py-2 font-bold hover:bg-dominant-soft-light \
           dark:bg-dominant-dark dark:hover:bg-dominant-soft-dark"
        "Reply"
    else noNode
  in *)
  let first_level_replies =
    Event.get_state root_event
    |. Event.get_children_sorted ~reverse:true room timeline.timeline_window
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  [ (*div [class' "mb-5 flex flex-row items-center"]
      [h1 [class' "mx-6 grow text-3xl font-bold"] [text root_title]; reply_link]
  ;  *)
    div
      [class' "gradient-fade-to-b relative h-full"]
      [ Common_view.go_to_live_button
          (room##roomId ^ root_event##getId ())
          timeline.scroll `Down goToLive "right-8 bottom-8"
      ; div
          ( class'
              "absolute h-full w-full grow overflow-x-hidden overflow-y-scroll \
               py-5"
          :: Scroll.scrolled_element_props
               (room##roomId ^ root_event##getId ())
               timeline.scroll scrolled )
          [ div
              [class' "mx-auto space-y-4 lg:max-w-[60vw]"]
              ( [ root_message_view ~timeline ~room ~event:root_event
                    ~message:root_message ~title:root_title ]
              @ ( first_level_replies
                |. Belt.Array.map (fun event ->
                       match Matrix.Event.parse_event event with
                       | Message message ->
                           message_view ~model ~timeline ~room ~event ~message
                       | _ ->
                           Tea.Html.noNode )
                |> Belt.List.fromArray ) ) ] ]
  ; reply_root_box timeline room ]

let view model timeline room event =
  match
    (Matrix.Event.parse_event event, Forum_index_view.filter_post event)
  with
  | Message message, Some (root_event, title) ->
      thread_view model timeline room root_event title message
  | _ ->
      [ div [noProp]
          [ text
              "Thread is not a forum thread, use another display mode to see \
               it." ] ]
