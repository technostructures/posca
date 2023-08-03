open Room

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "body" with Some body -> body | None -> ""

let comment_view event =
  let matrix_event = event.Event.event in
  let open Tea.Html in
  let date = matrix_event##getDate () in
  let iso_date = Js.Date.toISOString date in
  div
    [class' "message block my-2"; id (matrix_event##getId ())]
    [ div
        [class' "message-sender font-bold flex-auto mr-2"]
        [text matrix_event##sender##rawDisplayName]
    ; div [class' "message-body"] [text @@ message_body matrix_event]
    ; time
        [class' "message-date font-light mr-2"; Vdom.prop "datetime" iso_date]
        [text (T.chat_message_date {date})]
      (* ; div [] *)
      (* (Belt.Array.map event.children comment_view *)
      (* |> Belt.List.fromArray) *) ]

let message_view event =
  let matrix_event = event.Event.event in
  (* Js.log @@ message_body matrix_event ; *)
  (* Js.log @@ matrix_event##getRelation () ; *)
  let open Tea.Html in
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     matrix_event##sender##rawDisplayName *)
  (*     matrix_event##event##content##body *)
  (* in *)
  let date = matrix_event##getDate () in
  let iso_date = Js.Date.toISOString date in
  let comment_part () =
    match Belt.Array.length event.children with
    | n when n > 0 ->
        if event.show_children then
          div []
            [ a [onClick Event.HideChildren] [text "hide replies"]
            ; div
                [class' "ml-5"]
                ( Belt.Array.map event.children comment_view
                |> Belt.List.fromArray ) ]
        else
          div []
            [ span [] [text ("there are " ^ string_of_int n ^ " replies / ")]
            ; a [onClick Event.ShowChildren] [text "show replies"] ]
    | _ ->
        div [] []
  in
  div
    [ class'
        "message block max-w-screen-md mx-auto m-5 p-5 border \
         border-coastal-fog/50"
    ; id (matrix_event##getId ()) ]
    [ div
        [class' "message-sender font-bold flex-auto mr-2"]
        [text matrix_event##sender##rawDisplayName]
    ; div [class' "message-body"] [text @@ message_body matrix_event]
    ; time
        [class' "message-date font-light mr-2"; Vdom.prop "datetime" iso_date]
        [text (T.chat_message_date {date})]
    ; comment_part () ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "w-10/12 ml-4 mt-4 border bg-cardboard-gray dark:bg-charcoal-gray \
             dark:text-cardboard-gray"
        ; value (new_message_value model room_id)
        ; Html.on_ctrl_enter sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class' "border p-4 mt-4 mr-8 float-right w-1/12"
        ; type' "submit"
        ; onClick (sendMessage (new_message_value model room_id)) ]
        [text "Send"] ]

let view model room =
  let message_list =
    model.events
    |. Belt.Array.map (fun event ->
           message_view event |> Vdom.map (eventMsg event.Event.event) )
    |> Belt.List.fromArray
  in
  let open Tea.Html in
  div []
    [ div ~unique:room##roomId
        [ id "message-list"
        ; class' "pl-4 grow overflow-y-scroll"
        ; Scroll.on_scroll_up scrolled ]
        message_list
    ; div ~unique:room##roomId
        [id "input-area"; class' "shrink-0"]
        (* [input_area model room##roomId] ] *)
        [] ]
