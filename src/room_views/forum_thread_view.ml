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
          [class' "mr-2 flex-auto text-xl font-bold line-clamp-1"]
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
                [class' "flex flex-col md:flex-row md:items-center gap-2"]
                [user_name_view; user_id_view] ]
        ; div
            [class' "flex flex-col items-end md:flex-row md:items-start"]
            [ Common_view.time_view room event "min-w-[60px] text-right"
                "text-sm text-alternate-gray italic"
            ; Common_view.message_actions_dropdown room event
                "md:mr-auto md:hidden" ] ]

let message_view_inner ~room ~timeline ~event ~is_indented ~left ~right ~level
    () =
  let event_id = event##getId () in
  let state = Event.get_state event in
  let is_focused = match state.show_children with All -> true | _ -> false in
  let message_body_view =
    if level == 0 then
      match Forum_index_view.filter_post event with
      | Some (_, root_title) ->
          div [] [h1 [class' "text-3xl font-bold"] [text root_title]]
      | _ ->
          noNode
    else if level >= 1 && is_indented then noNode
    else
      div []
        [ a ~key:event_id
            [ class' "cursor-pointer"
            ; Tea.Html.Events.onClick @@ eventMsg event Event.focus ]
            [Common_view.message_body event] ]
  in
  let exception_message_body_view =
    if level == 0 then
      div
        [class' "p-2"]
        [ a ~key:event_id
            [ class' "cursor-pointer"
            ; Tea.Html.Events.onClick @@ eventMsg event Event.focus ]
            [Common_view.message_body event ~should_remove_title:true] ]
    else if level >= 1 && is_indented then
      div
        [class' "pl-13 md:pl-16 pr-2 pb-2"]
        [ a ~key:event_id
            [ class' "cursor-pointer"
            ; Tea.Html.Events.onClick @@ eventMsg event Event.focus ]
            [Common_view.message_body event ~should_remove_title:true] ]
    else noNode
  in
  let sender_avatar_view ~is_focused event level =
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
        if level == 0 then
          Components.Avatar.circle ~classes ~size:ExtraLarge (RoomMember sender)
        else if Html.is_mobile () && is_indented then
          Components.Avatar.circle ~classes ~size:Medium (RoomMember sender)
        else Components.Avatar.circle ~classes ~size:Large (RoomMember sender)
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
    [ classList
        [ ( "border-dominant-soft-light dark:border-dominant-soft-dark"
          , level = 1 )
        ; ("grow md:p-5", true)
        ; ( "before:border-l-dominant-contrast-light \
             dark:before:border-l-dominant-contrast-dark relative \
             before:absolute before:top-10 before:-bottom-10 before:left-7 \
             before:md:left-12 before:border-l-2 before:z-1"
          , level >= 1 && shows_children
            && Belt.Set.String.size state.children != 0 )
        ; ( "bg-dominant-soft-light dark:bg-dominant-soft-dark \
             dark:cut-corners-borders-dark"
          , is_focused )
        ; ("dark:bg-dominant-dark", not is_focused)
        ; ("ml-5", (not is_indented) && left = noNode)
        ; ("mr-5", (not is_indented) && right = noNode) ] ]
    (* [class' "min-w-full rounded-2xl dark:bg-dominant-soft-dark"] *)
    [ div
        [class' "group flex flex-row "]
        [ div
            [class' "flex grow flex-col"]
            [ div
                [ classList
                    [ ("flex grow flex-row p-2 gap-2 md:gap-4", level >= 0)
                    ; ("pl-11 md:pl-14 pb-0", level >= 1 && is_indented) ] ]
                [ sender_avatar_view ~is_focused event level
                ; div
                    [class' "flex w-full flex-col md:gap-4"]
                    [ message_view_sender room event
                    ; div [class' "grow"] [message_body_view] ] ]
            ; exception_message_body_view
            ; div
                [class' "w-full flex flex-row justify-end gap-8"]
                [ Common_view.likes_count_view ~invert_colors:true room event
                ; Common_view.replies_count_view ~msg:(ReplyBoxUpdate event)
                    ~invert_colors:true room event ] ]
        ; Common_view.message_actions_dropdown room event
            "hidden group-hover:visible md:invisible md:block md:mr-auto" ]
    ; reply_box ]

let rec message_view ~model ~timeline ~room ~event ?(is_indented = false)
    ?(left = Tea.Html.noNode) ?(right = Tea.Html.noNode) ?(level = 0) () =
  let event_id = event##getId () in
  let state = Event.get_state event in
  (* Js.log @@ event##getContent () ; *)
  (* Js.log state ; *)
  let shows_children =
    match state.show_children with None -> false | _ -> true
  in
  let replies_view =
    let maybe_sibling_button icon = function
      | Some e ->
          div
            [class' "flex w-5 flex-row items-center"]
            [ a ~key:event_id
                [ class' "cursor-pointer"
                ; Tea.Html.Events.onClick @@ goTo
                  @@ Room (Id room##roomId, Some (e##getId ())) ]
                [Icons.icon ~class':"h-5 w-5" icon] ]
      | None ->
          noNode
    in
    match (state.show_children, level) with
    | All, _ | _, 0 ->
        (* Js.log "ALL" ; *)
        (* Js.log room; *)
        let l =
          let events =
            Event.get_children_sorted ~reverse:true state room
              timeline.timeline_window
          in
          Belt.Array.map events (fun child ->
              message_view ~model ~timeline ~room ~event:child
                ~is_indented:(level >= 1) ~level:(level + 1) () )
          |> Belt.List.fromArray
        in
        div
          [ classList
              [ ("mr-5", level > 0)
              ; ( "before:border-l-dominant-contrast-light \
                   dark:before:border-l-dominant-contrast-dark relative \
                   before:absolute before:-top-5 before:bottom-5 \
                   before:left-12 before:md:left-17 before:border-l-2 pl-5"
                , level >= 1 && shows_children
                  && Belt.Set.String.size state.children != 0 ) ] ]
          l
    | One child_id, _ ->
        let events =
          Event.get_children_sorted ~reverse:true state room
            timeline.timeline_window
        in
        let previous_child, next_child = Event.get_siblings events child_id in
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.map (fun e ->
               div []
                 [ message_view ~model ~timeline ~room ~event:e
                     ~is_indented:false
                     ~left:(maybe_sibling_button "chevron-left" previous_child)
                     ~right:(maybe_sibling_button "chevron-right" next_child)
                     ~level:(level + 1) () ] )
        |. Belt.Option.getWithDefault noNode
    | None, _ ->
        noNode
  in
  div
    ~unique:(event##getId ())
    [class' "lg:max-w-[60vw] mx-auto"]
    [ div
        [ classList
            [ ( "before:border-l-dominant-contrast-light \
                 dark:before:border-l-dominant-contrast-dark before:absolute \
                 before:left-12 before:md:left-17 before:md:mt-19 before:mt-17 \
                 before:h-0 before:w-0 before:border-y-8 before:border-l-8 \
                 before:border-y-transparent"
              , is_indented )
              (* ; ("relative block", event.level <= 1) *)
            ; ("block", level > 1)
            ; ("mt-2", level == 1) ]
        ; id event_id ]
        [ div
            [class' "flex flex-row items-stretch pb-2"]
            [ left
            ; message_view_inner ~room ~timeline ~event ~is_indented ~left
                ~right ~level ()
            ; right ]
        ; replies_view ] ]

let reply_root_box timeline room =
  if room##maySendMessage () && timeline.send_editor.state != Closed then
    Editor.view
      ~container_classes:
        "border-t-2 border-dominant-soft-light dark:border-dominant-soft-dark"
      timeline.send_editor
    |> Vdom.map (fun msg -> editorMsg msg)
  else noNode

let thread_view model timeline room root_event =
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
          [message_view ~model ~timeline ~room ~event:root_event ()] ]
  ; reply_root_box timeline room ]

let view model timeline room event =
  match Forum_index_view.filter_post event with
  | Some (root_event, _) ->
      thread_view model timeline room root_event
  | _ ->
      [ div [noProp]
          [ text
              "Thread is not a forum thread, use another display mode to see \
               it." ] ]
