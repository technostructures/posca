open Timeline
open Tea.Html
open Tea.Html.Attributes

let message_view_sender ?(additional_classes = "") room event =
  match event##sender |> Js.Nullable.toOption with
  | None ->
      Tea.Html.noNode
  | Some sender ->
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
        [class' ("flex flex-row justify-between " ^ additional_classes)]
        [ div
            [class' "flex items-start gap-2"]
            [ div
                [class' "flex flex-col gap-2 md:flex-row md:items-center"]
                [user_name_view; user_id_view] ]
        ; div
            [class' "flex flex-col items-end md:flex-row md:items-start"]
            [ Common_view.time_view room event "min-w-[60px] text-right"
                "text-sm text-alternate-gray italic"
            ; Common_view.message_actions_dropdown room event
                "md:mr-auto md:hidden" ] ]

let thread_connector_classes ?(indented = false) ?(pointer = false) () =
  let base =
    "before:absolute before:border-l-dominant-contrast-light \
     dark:before:border-l-dominant-contrast-dark"
  in
  if pointer then
    base
    ^ " before:left-12 before:mt-17 before:h-0 before:w-0 before:border-y-8 \
       before:border-l-8 before:border-y-transparent before:md:left-17 \
       before:md:mt-19"
  else if indented then
    base
    ^ " relative pl-5 before:-top-15 before:bottom-5 before:left-12 \
       before:border-l-2 before:md:left-17"
  else
    base
    ^ " relative before:top-10 before:-bottom-10 before:left-7 before:z-1 \
       before:border-l-2 before:md:left-12"

let vote_view room event =
  let event_id = event##getId () in
  let vote_pill icon reaction =
    let key_prefix, msg, additional_classes =
      match Matrix.get_personal_reaction room event_id reaction with
      | Some reaction ->
          ( "unreact"
          , redactReaction reaction
          , "bg-dominant-light shadow-md dark:border-contrast-dark" )
      | None ->
          ( "react"
          , eventMsg event (React reaction)
          , "bg-dominant-soft-light dark:border-dominant-dark" )
    in
    let btn_classes =
      "text-xl text-center h-8 w-8 rounded-full border-2 cursor-pointer \
       dark:bg-dominant-soft-dark border-contrast-light " ^ additional_classes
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
  let content =
    [ vote_pill "+" "👍️"
    ; span
        [class' "py-1 pr-5 pl-2"]
        [text (string_of_int (Matrix.vote_count room event_id))]
    ; vote_pill "-" "👎️" ]
  in
  div
    [ class'
        "my-1 flex h-fit w-fit rounded-3xl bg-linear-to-r from-dominant-light \
         to-dominant-soft-light dark:from-dominant-dark \
         dark:to-dominant-soft-dark " ]
    content

let root_message_view ~room ~timeline ~event ~title =
  let event_id = event##getId () in
  let state = Event.get_state event in
  let is_focused = match state.show_children with All -> true | _ -> false in
  let sender_avatar_view ~is_focused event =
    match event##sender |> Js.Nullable.toOption with
    | None ->
        Tea.Html.noNode
    | Some sender ->
        let classes =
          "z-1 "
          ^
          if is_focused then "!bg-dominant-light dark:!bg-dominant-dark"
          else "!bg-dominant-soft-light dark:!bg-dominant-soft-dark"
        in
        Components.Avatar.circle ~classes ~size:ExtraLarge (RoomMember sender)
  in
  let message_layout =
    let message_body_view ?(should_remove_title = false) () =
      a ~key:event_id
        [ class' "cursor-pointer"
        ; Tea.Html.Events.onClick @@ eventMsg event Event.focus ]
        [Common_view.message_body event ~should_remove_title]
    in
    let body_sender_view body_content =
      div
        [class' "flex w-full flex-col md:gap-4"]
        [message_view_sender room event; div [class' "grow"] body_content]
    in
    let message_container content =
      div [class' "flex grow flex-row gap-2 p-2 md:gap-4"] content
    in
    let title_view = h1 [class' "text-3xl font-bold"] [text title] in
    [ message_container
        [ sender_avatar_view ~is_focused event
        ; body_sender_view [div [] [title_view]] ]
    ; div [class' "p-2"] [message_body_view ~should_remove_title:true ()] ]
  in
  let reply_box =
    if room##maySendMessage () && timeline.current_reply_box = Some event_id
    then Common_view.message_card_reply_box event state
    else noNode
  in
  div
    [class' "w-full"]
    [ div
        [ classList
            [ ("grow md:p-5", true)
            ; ( "bg-dominant-soft-light dark:bg-dominant-soft-dark \
                 dark:cut-corners-borders-dark"
              , is_focused )
            ; ("dark:bg-dominant-dark", not is_focused)
            ; ("ml-5", true)
            ; ("mr-5", true) ] ]
        (* [class' "min-w-full rounded-2xl dark:bg-dominant-soft-dark"] *)
        [ div
            [class' "group flex flex-row "]
            [ div
                [class' "flex grow flex-col"]
                [ div [class' "flex grow flex-col"] message_layout
                ; div
                    [class' "flex w-full flex-row justify-end gap-8"]
                    [ vote_view room event
                    ; Common_view.replies_count_view ~msg:(ReplyBoxUpdate event)
                        ~invert_colors:true room event ] ]
            ; Common_view.message_actions_dropdown room event
                "hidden group-hover:visible md:invisible md:mr-auto md:block" ]
        ; div [class' "md:ml-2"] [reply_box] ] ]

let message_view_inner ~room ~timeline ~event ~is_indented ~has_left_sibling
    ~has_right_sibling ~level () =
  let event_id = event##getId () in
  let state = Event.get_state event in
  let is_focused = match state.show_children with All -> true | _ -> false in
  let sender_avatar_view ~is_focused event =
    match event##sender |> Js.Nullable.toOption with
    | None ->
        Tea.Html.noNode
    | Some sender ->
        let classes =
          "z-1 "
          ^
          if is_focused then "!bg-dominant-light dark:!bg-dominant-dark"
          else "!bg-dominant-soft-light dark:!bg-dominant-soft-dark"
        in
        if Html.is_mobile () && is_indented then
          Components.Avatar.circle ~classes ~size:Medium (RoomMember sender)
        else Components.Avatar.circle ~classes ~size:Large (RoomMember sender)
  in
  let message_layout =
    let message_body_view ?(should_remove_title = false) () =
      a ~key:event_id
        [ class' "cursor-pointer"
        ; Tea.Html.Events.onClick @@ eventMsg event Event.focus ]
        [Common_view.message_body event ~should_remove_title]
    in
    let body_sender_view body_content =
      div
        [class' "flex w-full flex-col md:gap-4"]
        [message_view_sender room event; div [class' "grow"] body_content]
    in
    let message_container content =
      div
        [ classList
            [ ("flex grow flex-row gap-2 p-2 md:gap-4", true)
            ; ("pb-0 pl-11 md:pl-14", is_indented) ] ]
        content
    in
    if is_indented then
      [ message_container
          [sender_avatar_view ~is_focused event; body_sender_view []]
      ; div [class' "pr-2 pb-2 pl-13 md:pl-16"] [message_body_view ()] ]
    else
      [ message_container
          [ sender_avatar_view ~is_focused event
          ; body_sender_view [div [] [message_body_view ()]] ] ]
  in
  let reply_box =
    if room##maySendMessage () && timeline.current_reply_box = Some event_id
    then Common_view.message_card_reply_box event state
    else noNode
  in
  let shows_children =
    match state.show_children with None -> false | _ -> true
  in
  div
    [class' "w-full"]
    [ div
        [ classList
            [ ( "border-dominant-soft-light dark:border-dominant-soft-dark"
              , level = 0 )
            ; ("grow md:p-5", true)
            ; ( thread_connector_classes ()
              , shows_children && Belt.Set.String.size state.children != 0 )
            ; ( "bg-dominant-soft-light dark:bg-dominant-soft-dark \
                 dark:cut-corners-borders-dark"
              , is_focused )
            ; ("dark:bg-dominant-dark", not is_focused)
            ; ("ml-5", (not is_indented) && not has_left_sibling)
            ; ("mr-5", (not is_indented) && not has_right_sibling) ] ]
        (* [class' "min-w-full rounded-2xl dark:bg-dominant-soft-dark"] *)
        [ div
            [class' "group flex flex-row "]
            [ div
                [class' "flex grow flex-col"]
                [ div [class' "flex grow flex-col"] message_layout
                ; div
                    [class' "flex w-full flex-row justify-end gap-8"]
                    [ vote_view room event
                    ; Common_view.replies_count_view ~msg:(ReplyBoxUpdate event)
                        ~invert_colors:true room event ] ]
            ; Common_view.message_actions_dropdown room event
                "hidden group-hover:visible md:invisible md:mr-auto md:block" ]
        ; div [class' "md:ml-2"] [reply_box] ] ]

let arrow_button icon room key event =
  div
    [class' "flex w-5 flex-row items-center"]
    [ a ~key
        [ class' "cursor-pointer"
        ; Tea.Html.Events.onClick @@ goTo
          @@ Room (Id room##roomId, Some (event##getId ())) ]
        [Icons.icon ~class':"h-5 w-5" icon] ]

let container_view ~room ~timeline ~event ~children ~level ~is_indented
    ?left_sibling ?right_sibling () =
  (* let is_indented = level > 1 in *)
  let event_id = event##getId () in
  let state = Event.get_state event in
  (* Js.log @@ event##getContent () ; *)
  (* Js.log state ; *)
  (* let shows_children = *)
  (*   match state.show_children with None -> false | _ -> true *)
  (* in *)
  let arrow icon = function
    | Some e ->
        arrow_button icon room event_id e
    | None ->
        noNode
  in
  let children_view =
    match state.show_children with
    (* | _ when level = 0 -> *)
    (* | [] -> noNode *)
    (* | [child] -> div [noProp] [child] *)
    (* | children -> div [class' "mr-7 ml-10 md:ml-7 md:ml-14"] children *)
    | All ->
        div
          [ classList
              [ ("mr-5", true)
              ; ( thread_connector_classes ~indented:true ()
                , Belt.Set.String.size state.children != 0 ) ] ]
          children
    | One _ ->
        div [] children
    | None ->
        noNode
  in
  div
    ~unique:(event##getId ())
    [class' ""]
    [ div
        [ classList
            [ (thread_connector_classes ~pointer:true (), is_indented)
            ; (* ; ("relative block", event.level <= 1) *)
              ("block", level > 1)
            ; ("mt-2", level == 1) ]
        ; id event_id ]
        [ div
            [class' "flex flex-row items-stretch pb-2"]
            [ arrow "chevron-left" left_sibling
            ; message_view_inner ~room ~timeline ~event ~is_indented
                ~has_left_sibling:(Belt.Option.isSome left_sibling)
                ~has_right_sibling:(Belt.Option.isSome right_sibling)
                ~level ()
            ; arrow "chevron-right" right_sibling ]
        ; children_view ] ]

let message_view ~model ~timeline ~room ~event =
  Message_tree.message_tree ~model ~timeline ~room ~event ~container_view
    ~reverse:true ()

let reply_root_box timeline room =
  if room##maySendMessage () && timeline.send_editor.state != Closed then
    Editor.view
      ~container_classes:
        "border-t-2 border-dominant-soft-light dark:border-dominant-soft-dark"
      timeline.send_editor
    |> Vdom.map (fun msg -> editorMsg msg)
  else noNode

let thread_view model timeline room root_event root_title =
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
              [class' "mx-auto lg:max-w-[60vw]"]
              ( [ root_message_view ~timeline ~room ~event:root_event
                    ~title:root_title ]
              @ ( first_level_replies
                |. Belt.Array.map (fun event ->
                       message_view ~model ~timeline ~room ~event )
                |> Belt.List.fromArray ) ) ] ]
  ; reply_root_box timeline room ]

let view model timeline room event =
  match Forum_index_view.filter_post event with
  | Some (root_event, root_title) ->
      thread_view model timeline room root_event root_title
  | _ ->
      [ div [noProp]
          [ text
              "Thread is not a forum thread, use another display mode to see \
               it." ] ]
