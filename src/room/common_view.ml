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
  Components.message_pill ~invert_colors (key_prefix ^ event_id) "reply"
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
