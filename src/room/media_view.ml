open Room

let media_view content =
  let message_mxc =
    match Js.Dict.get content "url" with Some x -> x | None -> ""
  in
  let open Tea.Html in
  (* let uri = matrix_event##get_http_uri_for_mxc (message_mxc matrix_event) in *)
  let base_url = Matrix.client##getHomeserverUrl () in
  let uri =
    Matrix_sdk.Client.get_http_uri_for_mxc base_url ~mxc:message_mxc ~width:100
      ~height:100 ~resize_method:"scale" ~allow_direct_links:true ()
  in
  img
    [ class' "max-h-full min-w-full object-cover align-bottom"
    ; src uri
    ; title (Matrix.message_text content) ]
    []

let message_view event =
  let matrix_event = event.Event.event in
  let content = matrix_event##getContent () in
  let open Tea.Html in
  let message_content_view =
    match Matrix.msgtype content with
    | "m.image" ->
        div
          [class' "message-body group relative"]
          [ media_view content
          ; span
              [ class'
                  "message-sender absolute top-[35vh] right-2 opacity-0 \
                   group-hover:opacity-100 duration-300 transition-opacity" ]
              [ text "from "
              ; span
                  [class' "font-bold"]
                  [text matrix_event##sender##rawDisplayName] ] ]
    | _ ->
        div
          [ class' "message-body"
          ; Vdom.prop "innerHTML" @@ Matrix.message_body content ]
          [ (* span
               [class' "message-sender"]
               [ text "from "
               ; span
                   [class' "font-bold"]
                   [text matrix_event##sender##rawDisplayName] ] *) ]
  in
  let date = matrix_event##getDate () in
  let iso_date = Js.Date.toISOString date in
  div
    [class' "message grow h-[40vh]"; id (matrix_event##getId ())]
    (* [class' "message grow h-[40vh] last:grow-[10]"; id (matrix_event##getId ())] *)
    [ (* ; time
          [ class' "message-date float-right font-light mr-2"
          ; Vdom.prop "datetime" iso_date ]
          [text (T.chat_message_date {date})] *)
      message_content_view ]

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
      [ id "message-grid"
      ; class' "grow overflow-y-scroll pl-4 flex flex-wrap"
      ; Scroll.on_scroll scrolled ]
      message_list
  ; ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [ (*
            FIXME: add upload form   
            input_area model room##roomId *) ]
      else noNode ) ]
