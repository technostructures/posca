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
