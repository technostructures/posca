open Room

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "formatted_body" with
  | Some x ->
      x
  | None -> (
    match Js.Dict.get content "body" with Some body -> body | None -> "" )

let message_mxc matrix_event =
      let content = matrix_event##getContent () in
      match Js.Dict.get content "mxc" with
      | Some x ->
          x
      | None ->  ""
    
let message_media matrix_event =
  let open Tea.Html in
  (* let uri = matrix_event##get_http_uri_for_mxc (message_mxc matrix_event) in *)
  let uri = Matrix.client##getHttpUriForMxc (message_mxc matrix_event) in
  img [src uri] []


(* let media_view event = *)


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
        [class' "message-sender font-bold float-left flex-auto mr-2"]
        [text matrix_event##sender##rawDisplayName]
    (* ; time
        [ class' "message-date float-right font-light mr-2"
        ; Vdom.prop "datetime" iso_date ]
        [text (T.chat_message_date {date})] *)
    ; div
        [ class' "message-media" ]
        [ message_media matrix_event]
    ; div
        [ class' "message-body"
        ; Vdom.prop "innerHTML" @@ message_body matrix_event ]
        []
        ]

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
  let message_list =
    model.events |> Belt.Array.reverse
    |. Belt.Array.map message_view
    |> Belt.List.fromArray
  in
  let open Tea.Html in
  [ div ~unique:room##roomId
      [ id "message-list"
      ; class' "pl-4 grow overflow-y-scroll"
      ; Scroll.on_scroll scrolled ]
      message_list
  ; ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [input_area model room##roomId]
      else noNode ) ]
