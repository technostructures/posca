external sanitize : string -> string = "sanitize"
[@@mel.module "dompurify"] [@@mel.scope "default"]

open Timeline

let message_body ?(should_remove_title = false) event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let text_color =
    if event##isSending () then "text-cardboard-gray/50"
    else "text-cardboard-gray"
  in
  match Matrix.parse_message event with
  | Text (Body body) ->
      let body =
        if should_remove_title then Matrix.remove_title body else body
      in
      div
        [ class'
            ( "prose max-w-screen-lg text-cardboard-gray dark:prose-invert "
            ^ text_color ) ]
        [p [class' "whitespace-pre-wrap"] [text body]]
  | Text (FormattedBody formatted_body) ->
      let formatted_body =
        if should_remove_title then Matrix.remove_title_formatted formatted_body
        else formatted_body
      in
      div
        [ class'
            ( "prose max-w-screen-lg text-cardboard-gray dark:prose-invert "
            ^ text_color )
        ; Vdom.prop "innerHTML" @@ sanitize formatted_body ]
        []
  | Image image_params ->
      Matrix.image_to_html image_params

let replies_count_view ?(invert_colors = false) room event =
  let event_id = event##getId () in
  let state = Event.get_state event in
  let count =
    match event##getThread () |> Js.Undefined.toOption with
    | None ->
        Belt.Set.String.size state.children
    | Some thread ->
        if thread##id = event_id then thread##length
        else Belt.Set.String.size state.children
  in
  let key_prefix, msg =
    if state.reply_editor.state != Closed then
      ("hide", eventMsg event HideReplyBox)
    else ("close", eventMsg event ShowReplyBox)
  in
  Components.message_pill ~invert_colors (key_prefix ^ event_id) "reply2" count
    false
    (if room##maySendMessage () then Some msg else None)

let all_replies_count_view ?(invert_colors = false) room event =
  let event_id = event##getId () in
  let rec reply_count e =
    Belt.Set.String.reduce (Event.get_state e).Event.children 0
      (fun acc child_id ->
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.map (fun child -> acc + 1 + reply_count child)
        |. Belt.Option.getWithDefault acc )
  in
  Components.message_pill ~invert_colors ("replies" ^ event_id) "reply2"
    (reply_count event) false None

let all_replies_count_view_thread ?(invert_colors = false) room event =
  let event_id = event##getId () in
  let maybe_thread = event##getThread () |> Js.Undefined.toOption in
  let reply_count =
    maybe_thread
    |. Belt.Option.map (fun thread -> thread##length)
    |. Belt.Option.getWithDefault 0
  in
  Components.message_pill ~invert_colors ("replies" ^ event_id) "reply2"
    reply_count false None

let likes_count_view ?(invert_colors = false) room event =
  let event_id = event##getId () in
  let personal_like = Matrix.personal_like room event_id in
  let key_prefix, msg =
    match personal_like with
    | Some reaction ->
        ("unlike", redact reaction)
    | None ->
        ("like", eventMsg event Like)
  in
  Components.message_pill ~invert_colors (key_prefix ^ event_id) "heart"
    (Matrix.like_count room event_id)
    (Belt.Option.isSome personal_like)
    (if room##maySendMessage () then Some msg else None)

let time_view room event link_classes time_classes =
  let event_id = event##getId () in
  let date = event##getDate () in
  let iso_date = Js.Date.toISOString date in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  Router.link ~key:event_id goTo
    ~props:[class' link_classes; title (T.chat_message_date {date})]
    (Room (Id room##roomId, Some event_id))
    [ time
        [class' time_classes; Vdom.prop "datetime" iso_date]
        [text (Time_ago.format date)] ]

let message_card_sender ?(large = true) ?(additional_classes = "") room event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let event_id = event##getId () in
  let avatar_view =
    let homeserver_url = Matrix.client##getHomeserverUrl () in
    let img =
      match
        event##sender##getAvatarUrl homeserver_url 100 100 "scale"
        |> Js.Nullable.toOption
      with
      | Some url ->
          img
            [ class' "h-10 w-10 rounded-full border-2 border-contrast-dark"
            ; src url ]
            []
      | None ->
          noNode
    in
    div [class' "mr-2 h-10 w-10 shrink-0"] [img]
  in
  let user_name_view =
    div
      [class' "flex-auto text-xl font-bold"]
      [text event##sender##rawDisplayName]
  in
  let user_id_view =
    div
      [class' "flex w-full flex-wrap items-center justify-between"]
      [ div
          [class' "mr-2 flex-auto text-base italic text-cardboard-gray/50"]
          [text event##sender##userId] ]
  in
  div
    [ classList
        [ ("flex items-center " ^ additional_classes, true)
        ; ("md:min-w-[430px]", large) ] ]
    [ avatar_view
    ; div [] [user_name_view; user_id_view]
    ; time_view room event "ml-auto"
        "whitespace-nowrap text-sm italic text-alternate-gray" ]

let message_card_reply_box event state key current_input =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' "p-2"]
    [ Editor.view ~container_classes:"border-t-2 border-dominant-soft-dark"
        ~textarea_classes:"h-24 !bg-dominant-dark" ~close_button:false
        state.Event.reply_editor
      |> Vdom.map (fun msg -> eventMsg event (Event.editorMsg msg)) ]

let message_card ?(large = true) ~room ~event ?(parent = None)
    ?(is_indented = false) ?(left = Tea.Html.noNode) ?(right = Tea.Html.noNode)
    ~on_click () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let event_id = event##getId () in
  let state = Event.get_state event in
  (* Js.log @@ event##getContent () ; *)
  (* Js.log state ; *)
  let is_focused = match state.show_children with All -> true | _ -> false in
  (* Js.log is_focused ; *)
  let message_body_view =
    div []
      [ a ~key:event_id
          [ class' "cursor-pointer"
          ; Tea.Html.Events.onClick @@ on_click room event ]
          [message_body event] ]
  in
  let reply_box =
    if room##maySendMessage () && state.reply_editor.state != Closed then
      message_card_reply_box event state event_id state.new_reply
    else noNode
  in
  div
    [ classList
        [ ("grow overflow-hidden p-5", true)
        ; ("cut-corners bg-dominant-soft-dark", not is_focused)
        ; ( "cut-corners-borders border-contrast-dark bg-dominant-dark"
          , is_focused )
        ; ("ml-4", (not is_indented) && left = noNode)
        ; ("md:ml-5", (not is_indented) && left = noNode && large)
        ; ("mr-4", (not is_indented) && right = noNode)
        ; ("md:mr-5", (not is_indented) && right = noNode && large) ] ]
    (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
    [ div
        [classList [("flex grow flex-col", true); ("md:flex-row", large)]]
        [ div
            [classList [("grow", true); ("md:mr-10", large)]]
            [ message_card_sender ~large room event
            ; div [class' "mt-2"] [message_body_view] ]
        ; div
            [ classList
                [("flex flex-row justify-around", true); ("md:flex-col", large)]
            ]
            [replies_count_view room event; likes_count_view room event] ]
    ; reply_box ]

let thread_buttons ?(additional_classes = "") (model : Room.model) room event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let state = Event.get_state event in
  let shows_children =
    match state.show_children with None -> false | _ -> true
  in
  let collapse_thread_button =
    match model.current_event with
    | None when shows_children && Belt.Set.String.size state.children != 0 ->
        Components.rpill_button ~icon_only:true
          (eventMsg event HideChildren)
          "chevron-left" "Collapse thread"
    | _ ->
        noNode
  in
  let back_to_room_button =
    match model.current_event with
    | Some _ ->
        Components.rpill_button ~icon_only:true
          (goTo (Room (Id room##roomId, None)))
          "arrow-left" "Back to room"
    | None ->
        noNode
  in
  let collapse_one_button =
    match state.traversal with
    | Breadth
      when shows_children
           && Belt.Set.String.some state.children (fun e ->
                  match state.show_children with None -> false | _ -> true ) ->
        Components.rpill_button ~icon_only:true
          (eventMsg event CollapseOne)
          "chevron-top" "Collapse one level"
    | _ ->
        noNode
  in
  let change_order_button =
    if shows_children && Belt.Set.String.size state.children != 0 then
      Components.rpill_button ~icon_only:true
        (eventMsg event (ChangeTraversal Depth))
        "heart" "Sort by likes (NOT IMPLEMENTED)"
    else noNode
  in
  let change_traversal_button =
    match state.traversal with
    | Breadth when shows_children && Belt.Set.String.size state.children != 0 ->
        Components.rpill_button (* ~key:("depth-" ^ event##getId ()) *)
          ~icon_only:true
          (eventMsg event (ChangeTraversal Depth))
          "arrow-bottom" "Linear mode"
    (* | Depth when shows_children && Belt.Array.length state.children != 0 -> *)
    (*     Components.rpill_button *)
    (*     (* ~key:("breadth-" ^ event##getId ()) *) *)
    (*       ~icon_only:true *)
    (*       (eventMsg event (ChangeTraversal Breadth)) *)
    (*       "room-menu" "traverse breadth-first" *)
    | _ ->
        noNode
  in
  div
    [ class' @@ "m-4 flex flex-row items-center justify-evenly "
      ^ additional_classes ]
    [ collapse_thread_button
    ; back_to_room_button
    ; collapse_one_button
    ; change_order_button
    ; change_traversal_button ]

let rec tree_of_cards ?(large = true) ~(model : Room.model) ~timeline ~room
    ~event ?(parent = None) ?(is_indented = false) ?(left = Tea.Html.noNode)
    ?(right = Tea.Html.noNode) ?(level = 0) ~on_click () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let event_id = event##getId () in
  let state = Event.get_state event in
  (* Js.log @@ Matrix.likes room event_id ; *)
  (* let () = Js.log event in *)
  (* Js.log @@ message_body event ; *)
  (* Js.log @@ event##getRelation () ; *)
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     event##sender##rawDisplayName *)
  (*     event##event##content##body *)
  (* in *)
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
    match state.show_children with
    | None ->
        noNode
    | One child_id ->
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
          |> Event.sort
        in
        let previous_child, next_child = Event.get_siblings children child_id in
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.map (fun e ->
               div [noProp]
                 [ tree_of_cards ~model ~timeline ~room ~event:e
                     ~parent:(Some event_id) ~is_indented:false
                     ~left:(maybe_sibling_button "chevron-left" previous_child)
                     ~right:(maybe_sibling_button "chevron-right" next_child)
                     ~on_click ~level:(level + 1) () ] )
        |. Belt.Option.getWithDefault noNode
    | All ->
        div
          [classList [("ml-10 mr-5", true); ("md:ml-14", large)]]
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
          |> Event.sort
          |. Belt.Array.map (fun child ->
                 (* comment_view child |> Vdom.map (eventMsg child) ) *)
                 tree_of_cards ~model ~timeline ~room ~event:child
                   ~parent:(Some event_id) ~is_indented:true ~on_click
                   ~level:(level + 1) () )
          |> Belt.List.fromArray )
  in
  div []
    [ div
        ~unique:(event##getId ())
        [ classList
            [ ("mx-auto max-w-screen-md", true)
            ; ("relative mb-8 block", level = 0)
            ; ( "before:absolute before:bottom-0 before:left-6 before:top-5 \
                 before:border-l-2"
              , level = 0 && shows_children
                && Belt.Set.String.size state.children != 0 )
            ; ( "before:absolute before:left-[25px] before:mt-8 before:h-0 \
                 before:w-0 before:border-y-[8px] before:border-l-[8px] \
                 before:border-y-[transparent] before:border-l-contrast-dark"
              , is_indented )
            ; ("my-5 block", level != 0) ]
        ; id event_id ]
        [ div
            [class' "flex flex-row items-stretch"]
            [ left
            ; message_card ~large ~room ~event ~parent ~is_indented ~left ~right
                ~on_click ()
            ; right ]
        ; replies_view ] ]
