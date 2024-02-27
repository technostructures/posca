open Room

let message_body event =
  let matrix_event = event.Event.event in
  let open Tea.Html in
  match Matrix.parse_message matrix_event with
  | Text (Body body) ->
      noNode
  | Text (FormattedBody formatted_body) ->
      noNode
  | Image image_params ->
      let img_tag =
        Matrix.image_to_html
          ~classes:"max-h-full min-w-full object-cover align-bottom"
          image_params
      in
      let from_tag =
        span
          [ class'
              "message-sender absolute right-2 top-2 opacity-0 \
               transition-opacity duration-300 group-hover:opacity-100" ]
          [ text "from "
          ; span [class' "font-bold"] [text matrix_event##sender##rawDisplayName]
          ]
      in
      div
        [class' "group relative m-2 h-[30vh] grow"; id (matrix_event##getId ())]
        [img_tag; from_tag]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "ml-4 mt-4 w-10/12 border bg-cardboard-gray dark:bg-dominant-dark \
             dark:text-cardboard-gray"
        ; value (new_message_value model room_id)
        ; Html.on_ctrl_enter_value sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class' "float-right mr-8 mt-4 w-1/12 border p-4"
        ; type' "submit"
        ; onClick (sendMessage (new_message_value model room_id)) ]
        [text "Send"] ]

let view model room =
  let open Tea.Html in
  let message_list =
    model.events |> Belt.Array.reverse
    |. Belt.Array.map message_body
    |> Belt.List.fromArray
  in
  [ div ~unique:room##roomId
      [ id "message-grid"
      ; class' "flex flex-wrap overflow-y-scroll"
      ; Scroll.on_scroll scrolled ]
      (message_list @ [div [class' "grow-[10]"] []])
  ; ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [ (*
            FIXME: add upload form   
            input_area model room##roomId *) ]
      else noNode ) ]
