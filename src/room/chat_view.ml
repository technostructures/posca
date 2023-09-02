open Room

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "formatted_body" with
  | Some x ->
      x
  | None -> (
    match Js.Dict.get content "body" with Some body -> body | None -> "" )

let message_view event =
  let matrix_event = event.Event.event in
  (* Js.log matrix_event; *)
  let open Tea.Html in
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     matrix_event##sender##rawDisplayName *)
  (*     matrix_event##event##content##body *)
  (* in *)
  let date = matrix_event##getDate () in
  let iso_date = Js.Date.toISOString date in
  div
    [class' "message block"; id (matrix_event##getId ())]
    [ span
        [class' "message-sender float-left mr-2 flex-auto font-bold"]
        [text matrix_event##sender##rawDisplayName]
    ; time
        [ class' "message-date float-right mr-2 font-light"
        ; Vdom.prop "datetime" iso_date ]
        [text (T.chat_message_date {date})]
    ; div
        [ class' "message-body"
        ; Vdom.prop "innerHTML" @@ message_body matrix_event ]
        [] ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "ml-4 mt-4 w-10/12 border bg-dominant-soft-light \
             dark:bg-dominant-dark dark:text-dominant-soft-light"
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
  let message_list =
    model.events |> Belt.Array.reverse
    |. Belt.Array.map message_view
    |> Belt.List.fromArray
  in
  let open Tea.Html in
  [ div ~unique:room##roomId
      [ id "message-list"
      ; class' "grow overflow-y-scroll pl-4"
      ; Scroll.on_scroll scrolled ]
      message_list
  ; ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [input_area model room##roomId]
      else noNode ) ]
