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
      div
        [class' "message grow h-[20vh]"; id (matrix_event##getId ())]
        [ div
            [class' "message-body group relative"]
            [ img_tag
            ; span
                [ class'
                    "message-sender absolute top-2 right-2 opacity-0 \
                     group-hover:opacity-100 duration-300 transition-opacity" ]
                [ text "from "
                ; span
                    [class' "font-bold"]
                    [text matrix_event##sender##rawDisplayName] ] ] ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "w-10/12 ml-4 mt-4 border bg-cardboard-gray dark:bg-dominant-dark \
             dark:text-cardboard-gray"
        ; value (new_message_value model room_id)
        ; Html.on_ctrl_enter_value sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class' "border p-4 mt-4 mr-8 float-right w-1/12"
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
      ; class' "grow overflow-y-scroll flex flex-wrap"
      ; Scroll.on_scroll scrolled ]
      (message_list @ [div [class' "grow-[10]"] []])
  ; ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [ (*
            FIXME: add upload form   
            input_area model room##roomId *) ]
      else noNode ) ]
