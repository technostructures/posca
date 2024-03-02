open Room

let message_body event =
  let open Tea.Html in
  match Matrix.parse_message event with
  | Text (Body body) ->
      div
        [class' "prose dark:prose-invert text-cardboard-gray"]
        [p [class' "whitespace-pre-wrap"] [text body]]
  | Text (FormattedBody formatted_body) ->
      div
        [ class' "prose dark:prose-invert text-cardboard-gray"
        ; Vdom.prop "innerHTML" @@ Matrix.remove_mx_reply formatted_body ]
        []
  | Image image_params ->
      Matrix.image_to_html image_params

let replies_count_view ?(invert_colors = false) room event =
  let matrix_event = event.Event.event in
  let event_id = matrix_event##getId () in
  let key_prefix, msg =
    if event.Event.show_reply_box then
      ("hide", eventMsg event.event HideReplyBox)
    else ("close", eventMsg event.event ShowReplyBox)
  in
  Components.message_pill ~invert_colors (key_prefix ^ event_id) "reply2"
    (Belt.Array.length event.children)
    false
    (if room##maySendMessage () then Some msg else None)

let likes_count_view ?(invert_colors = false) room event =
  let matrix_event = event.Event.event in
  let event_id = matrix_event##getId () in
  let personal_like = Matrix.personal_like room event_id in
  let key_prefix, msg =
    match personal_like with
    | Some reaction ->
        ("unlike", redact reaction)
    | None ->
        ("like", eventMsg event.event Like)
  in
  Components.message_pill ~invert_colors (key_prefix ^ event_id) "heart"
    (Matrix.like_count room event_id)
    (Belt.Option.isSome personal_like)
    (if room##maySendMessage () then Some msg else None)

let message_card_sender room event =
  let open Tea.Html in
  let matrix_event = event.Event.event in
  let event_id = matrix_event##getId () in
  let avatar_view =
    let homeserver_url = Matrix.client##getHomeserverUrl () in
    let img =
      match
        matrix_event##sender##getAvatarUrl homeserver_url 100 100 "scale"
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
      [class' "mr-2 flex-auto text-xl font-bold"]
      [text matrix_event##sender##rawDisplayName]
  in
  let user_id_view =
    div
      [class' "mr-2 flex-auto text-base italic text-cardboard-gray/50"]
      [text matrix_event##sender##userId]
  in
  let time_view =
    let date = matrix_event##getDate () in
    let iso_date = Js.Date.toISOString date in
    Router.link ~key:event_id goTo
      ~props:[class' "ml-auto"]
      (Room (Id room##roomId, Some event_id))
      [ time
          [ class' "mr-2 text-sm italic text-alternate-gray"
          ; Vdom.prop "datetime" iso_date ]
          [text (T.chat_message_date {date})] ]
  in
  div
    [class' "flex mb-4 items-center md:min-w-[430px]"]
    [avatar_view; div [] [user_name_view; user_id_view]; time_view]

let thread_buttons ?(additional_classes = "") model room event =
  let open Tea.Html in
  let shows_children =
    match event.Event.show_children with None -> false | _ -> true
  in
  let collapse_thread_button =
    match model.current_event with
    | None when shows_children && Belt.Array.length event.children != 0 ->
        Components.rpill_button ~icon_only:true
          (eventMsg event.event HideChildren)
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
    match event.traversal with
    | Breadth
      when shows_children
           && Belt.Array.some event.children (fun e ->
                  match e.show_children with None -> false | _ -> true ) ->
        Components.rpill_button ~icon_only:true
          (eventMsg event.event CollapseOne)
          "chevron-top" "Collapse one level"
    | _ ->
        noNode
  in
  let change_order_button =
    if shows_children && Belt.Array.length event.children != 0 then
      Components.rpill_button ~icon_only:true
        (eventMsg event.event (ChangeTraversal Depth))
        "heart" "Sort by likes (NOT IMPLEMENTED)"
    else noNode
  in
  let change_traversal_button =
    match event.traversal with
    | Breadth when shows_children && Belt.Array.length event.children != 0 ->
        Components.rpill_button (* ~key:("depth-" ^ matrix_event##getId ()) *)
          ~icon_only:true
          (eventMsg event.event (ChangeTraversal Depth))
          "arrow-bottom" "Linear mode"
    (* | Depth when shows_children && Belt.Array.length event.children != 0 -> *)
    (*     Components.rpill_button *)
    (*     (* ~key:("breadth-" ^ matrix_event##getId ()) *) *)
    (*       ~icon_only:true *)
    (*       (eventMsg event.event (ChangeTraversal Breadth)) *)
    (*       "room-menu" "traverse breadth-first" *)
    | _ ->
        noNode
  in
  if event.level = 0 then
    div
      [ class' @@ "sticky left-8 top-12 float-left flex flex-row "
        ^ additional_classes ]
      [ collapse_thread_button
      ; back_to_room_button
      ; collapse_one_button
      ; change_order_button
      ; change_traversal_button ]
  else noNode
