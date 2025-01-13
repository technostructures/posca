open Timeline
open Tea.Html
open Tea.Html.Attributes

let message_view_sender ?(large = true) ?(additional_classes = "") room event =
  match event##sender |> Js.Nullable.toOption with
  | None ->
      Tea.Html.noNode
  | Some sender ->
      let event_id = event##getId () in
      let avatar_view =
        let homeserver_url = Matrix.client##getHomeserverUrl () in
        let img =
          match
            sender##getAvatarUrl homeserver_url 100 100 "scale"
            |> Js.Nullable.toOption
          with
          | Some url ->
              img
                [ class'
                    "h-10 w-10 rounded-full border-2 border-contrast-dark \
                     md:h-16 md:w-16"
                ; src url ]
                []
          | None ->
              noNode
        in
        div [class' "mr-2 h-10 w-10 shrink-0 md:h-16 md:w-16"] [img]
      in
      let user_name_view =
        div
          [class' "mr-2 flex-auto text-xl font-bold"]
          [text sender##rawDisplayName]
      in
      let user_id_view =
        div
          [class' "mr-2 flex-auto text-xs italic text-cardboard-gray/50"]
          [text sender##userId]
      in
      div
        [ class'
            ( "flex items-center md:flex-col md:items-start "
            ^ additional_classes ) ]
        [ avatar_view
        ; div [] [user_name_view; user_id_view]
        ; Common_view.time_view room event "my-2 ml-auto md:ml-0"
            "mr-2 text-sm italic text-alternate-gray" ]

let message_view_inner ?(large = true) ~room ~event ~parent ~is_indented ~left
    ~right ~level () =
  let event_id = event##getId () in
  let state = Event.get_state event in
  let is_focused = match state.show_children with All -> true | _ -> false in
  let message_body_view =
    div []
      [ a ~key:event_id
          [ class' "cursor-pointer"
          ; Tea.Html.Events.onClick @@ eventMsg event Event.focus ]
          [Common_view.message_body ~should_remove_title:(level = 0) event] ]
  in
  let reply_box =
    if room##maySendMessage () && state.reply_editor.state != Closed then
      Common_view.message_card_reply_box event state event_id state.new_reply
    else noNode
  in
  let shows_children =
    match state.show_children with None -> false | _ -> true
  in
  div
    [ classList
        [ ("border-t-4 border-dominant-soft-dark", level = 1)
        ; ("border-t-2 border-dominant-soft-dark", level > 1 && not is_indented)
        ; ("grow p-5 overflow-hidden", true)
        ; ( "relative before:absolute before:bottom-0  before:left-0 \
             before:top-0 before:border-l-4 before:border-l-dominant-soft-dark"
          , level >= 1 && shows_children
            && Belt.Set.String.size state.children != 0 )
        ; ("bg-dominant-soft-dark", is_focused)
        ; ("border-contrast-dark bg-dominant-dark", not is_focused)
        ; ("ml-4", (not is_indented) && left = noNode)
        ; ("md:ml-5", (not is_indented) && left = noNode && large)
        ; ("mr-4", (not is_indented) && right = noNode)
        ; ("md:mr-5", (not is_indented) && right = noNode && large) ] ]
    (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
    [ div
        [class' "flex grow flex-col md:flex-row"]
        [ div
            [class' "pr-5"] (* flex flex-col justify-between *)
            [ message_view_sender ~large room event
            ; div
                [class' "hidden md:block"]
                [ Common_view.likes_count_view ~invert_colors:true room event
                ; Common_view.replies_count_view ~invert_colors:true room event
                ] ]
        ; div [class' "grow"] [message_body_view]
        ; div []
            [ div
                [class' "flex flex-row justify-around md:hidden"]
                [ Common_view.likes_count_view ~invert_colors:true room event
                ; Common_view.replies_count_view ~invert_colors:true room event
                ] ] ]
    ; reply_box ]

let rec message_view ?(large = true) ~model ~timeline ~room ~event
    ?(parent = None) ?(is_indented = false) ?(left = Tea.Html.noNode)
    ?(right = Tea.Html.noNode) ?(level = 0) () =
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
                ; Tea.Html.Events.onClick @@ eventMsg event (Event.showChild e)
                ]
                [Icons.icon ~class':"h-5 w-5" icon] ]
      | None ->
          noNode
    in
    match (state.show_children, level) with
    | All, _ | _, 0 ->
        (* Js.log "ALL" ; *)
        (* Js.log room; *)
        div
          [ classList
              [ ("ml-5 mr-5", level > 0)
              ; ("md:ml-5", level > 0 && large)
              ; ( "relative before:absolute before:-top-5 before:bottom-0 \
                   before:border-l-4 before:border-l-dominant-soft-dark"
                , level >= 1 && shows_children
                  && Belt.Set.String.size state.children != 0 ) ] ]
          ( Belt.Set.String.toArray state.children
          |. Belt.Array.keepMap (fun child_id ->
                 match
                   room##findEventById child_id |> Js.Undefined.toOption
                 with
                 | Some child ->
                     Some child
                 | None ->
                     (* sometime we have knowledge of a event that eventually disappears *)
                     (* this is a dirty hack for that case until we know how to fix it *)
                     timeline.timeline_window##load
                       (Js.Undefined.return event_id)
                     |> ignore ;
                     None )
          |> Event.sort_reverse
          |. Belt.Array.map (fun child ->
                 message_view ~model ~timeline ~room ~event:child
                   ~parent:(Some event_id) ~is_indented:(level >= 1)
                   ~level:(level + 1) () )
          |> Belt.List.fromArray )
    | One child_id, _ ->
        let children =
          Belt.Set.String.toArray state.children
          |. Belt.Array.keepMap (fun child_id ->
                 match
                   room##findEventById child_id |> Js.Undefined.toOption
                 with
                 | Some child ->
                     Some child
                 | None ->
                     (* sometime we have knowledge of a event that eventually disappears *)
                     (* this is a dirty hack for that case until we know how to fix it *)
                     timeline.timeline_window##load
                       (Js.Undefined.return event_id)
                     |> ignore ;
                     None )
          |> Event.sort_reverse
        in
        let previous_child, next_child = Event.get_siblings children child_id in
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.map (fun e ->
               div []
                 [ message_view ~model ~timeline ~room ~event:e
                     ~parent:(Some event_id) ~is_indented:false
                     ~left:(maybe_sibling_button "chevron-left" previous_child)
                     ~right:(maybe_sibling_button "chevron-right" next_child)
                     ~level:(level + 1) () ] )
        |. Belt.Option.getWithDefault noNode
    | None, _ ->
        noNode
  in
  div
    ~unique:(event##getId ())
    [ classList
        [ ( "before:absolute before:left-[4px] before:mt-8 before:h-0 \
             before:w-0 before:border-y-[8px] before:border-l-[8px] \
             before:border-y-[transparent] before:border-l-dominant-soft-dark"
          , is_indented )
          (* ; ("relative block", event.level <= 1) *)
        ; ("block", level > 1) ]
    ; id event_id ]
    [ div
        [class' "flex flex-row items-stretch overflow-hidden"]
        [ left
        ; message_view_inner ~large ~room ~event ~parent ~is_indented ~left
            ~right ~level ()
        ; right ]
    ; replies_view ]

let reply_root_box model timeline room event key current_input =
  let state = Event.get_state event in
  if room##maySendMessage () && timeline.send_editor.state != Closed then
    Editor.view ~container_classes:"border-t-2 border-dominant-soft-dark"
      ~textarea_classes:"h-40" timeline.send_editor
    |> Vdom.map (fun msg -> editorMsg msg)
  else noNode

let thread_view (model : Room.model) timeline room events root_event root_title
    =
  let state = Event.get_state root_event in
  let reply_link =
    if room##maySendMessage () then
      let key_prefix, msg =
        if timeline.send_editor.state != Closed then ("hide", hideSendBox)
        else ("close", showSendBox)
      in
      (* TODO: use key_prefix for unique *)
      Components.button_link ~msg
        ~classes:
          "mr-20 w-fit cursor-pointer rounded-lg border px-8 py-2 \
           hover:bg-dominant-soft-dark"
        "Reply"
    else noNode
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  [ div
      [class' "mb-5 flex flex-row items-center"]
      [h1 [class' "mx-6 grow text-3xl font-bold"] [text root_title]; reply_link]
  ; div
      [class' "grow overflow-y-auto px-5"]
      [message_view ~model ~timeline ~room ~event:root_event ()]
  ; reply_root_box model timeline room root_event
      (root_event##getId ())
      (Event.get_state root_event).new_reply ]

let view (model : Room.model) timeline room event =
  match Forum_index_view.filter_post event with
  | Some (root_event, title) ->
      thread_view model timeline room event root_event title
  | _ ->
      [ div [noProp]
          [ text
              "Thread is not a forum thread, use another display mode to see \
               it." ] ]
