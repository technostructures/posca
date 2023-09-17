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
  img [src uri; title (Matrix.message_text content)] []

let id_color_hash id =
  let char_code_sum =
    Js.String.split "" id
    |. Belt.Array.reduce 0 (fun acc char ->
           acc + int_of_float (Js.String.charCodeAt 0 char) )
  in
  (char_code_sum mod 8) + 1

let username_color user_id =
  match id_color_hash user_id with
  | 1 ->
      "text-username-1"
  | 2 ->
      "text-username-2"
  | 3 ->
      "text-username-3"
  | 4 ->
      "text-username-4"
  | 5 ->
      "text-username-5"
  | 6 ->
      "text-username-6"
  | 7 ->
      "text-username-7"
  | 8 ->
      "text-username-8"
  | _ ->
      ""

let reply_border_color user_id =
  match id_color_hash user_id with
  | 1 ->
      "border-username-1"
  | 2 ->
      "border-username-2"
  | 3 ->
      "border-username-3"
  | 4 ->
      "border-username-4"
  | 5 ->
      "border-username-5"
  | 6 ->
      "border-username-6"
  | 7 ->
      "border-username-7"
  | 8 ->
      "border-username-8"
  | _ ->
      ""

let remove_mx_reply formatted_body =
  let regex =
    Js.Re.fromStringWithFlags ~flags:"s" "^<mx-reply>.+<\\/mx-reply>"
  in
  Js.String.replaceByRe regex "" formatted_body

let message_body content =
  let open Tea.Html in
  match Js.Dict.get content "formatted_body" with
  | Some formatted_body ->
      div [Vdom.prop "innerHTML" @@ remove_mx_reply formatted_body] []
  | None -> (
    match Matrix.msgtype content with
    | "m.image" ->
        div [class' "message-body"] [media_view content]
    | _ -> (
      match Js.Dict.get content "body" with
      | Some body ->
          div [] [text body]
      | None ->
          noNode ) )

let reply_view matrix_event =
  let open Tea.Html in
  let sender = matrix_event##sender in
  let user_id = sender##userId in
  let sender_view =
    let avatar_view =
      let homeserver_url = Matrix.client##getHomeserverUrl () in
      match
        matrix_event##sender##getAvatarUrl homeserver_url 100 100 "scale"
        |> Js.Nullable.toOption
      with
      | Some url ->
          img
            [ class'
                "h-6 w-6 mr-2 inline-block rounded-full border-[0.1em] \
                 border-dominant-soft-dark text-right"
            ; src url ]
            []
      | None ->
          noNode
    in
    let username_view =
      span
        [ class' @@ "mr-2 font-bold "
          ^ username_color matrix_event##sender##userId ]
        [text matrix_event##sender##rawDisplayName]
    in
    div [class' ""] [avatar_view; username_view]
  in
  div
    [class' @@ "border-l-4 pl-4 opacity-60 mb-2 " ^ reply_border_color user_id]
    [sender_view; div [] [message_body @@ matrix_event##getContent ()]]

let message_content room matrix_event =
  let open Tea.Html in
  (* Js.log matrix_event ; *)
  let content = matrix_event##getContent () in
  let own_body = message_body content in
  let reply =
    match matrix_event##replyEventId |> Js.Undefined.toOption with
    | None ->
        noNode
    | Some event_id -> (
      match room##findEventById event_id |> Js.Undefined.toOption with
      | None ->
          div [] [text "Reply not found"]
      | Some event ->
          reply_view event )
  in
  div [] [reply; own_body]

let message_view room event =
  let open Tea.Html in
  let matrix_event = event.Event.event in
  let sender_view =
    let avatar_view =
      let homeserver_url = Matrix.client##getHomeserverUrl () in
      match
        matrix_event##sender##getAvatarUrl homeserver_url 100 100 "scale"
        |> Js.Nullable.toOption
      with
      | Some url ->
          img
            [ class'
                "h-6 w-6 mr-2 inline-block rounded-full border-[0.1em] \
                 border-dominant-soft-dark text-right"
            ; src url ]
            []
      | None ->
          noNode
    in
    let username_view =
      span
        [ class' @@ "mr-2 font-bold "
          ^ username_color matrix_event##sender##userId ]
        [text matrix_event##sender##rawDisplayName]
    in
    div [class' "w-[14%] mr-[3%] p-1 text-right"] [avatar_view; username_view]
  in
  let content_view =
    div
      [class' "w-[65%] p-1 rounded-lg group-hover:bg-dominant-soft-dark"]
      [message_content room matrix_event]
  in
  let time_view =
    let date = matrix_event##getDate () in
    let iso_date = Js.Date.toISOString date in
    time
      [ class' "w-[14%] ml-[4%] p-1 font-light invisible group-hover:visible"
      ; Vdom.prop "datetime" iso_date ]
      [text (T.chat_message_date {date})]
  in
  div
    [class' "mt-2 flex flex-row block group"; id (matrix_event##getId ())]
    [sender_view; content_view; time_view]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "m-4 w-[calc(81%)] h-12 p-2 border rounded-lg \
             dark:bg-dominant-dark dark:text-cardboard-gray"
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
    |. Belt.Array.map (message_view room)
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
          [ id "input-area"
          ; class' "shrink-0 mx-4 m-t-2 border-t-2 border-dominant-soft-dark" ]
          [input_area model room##roomId]
      else noNode ) ]
