open Room

let display_selector model room =
  let room_id = room##roomId in
  let open Tea.Html in
  let current_display = model.display in
  (* Js.log current_display ; *)
  let is_current_display display =
    current_display = string_to_display display
  in
  let is_default_display display =
    Matrix.room_type room = string_to_display display
  in
  let radio_input display =
    input'
      [ type' "radio"
      ; class' "mr-2"
      ; name "display"
      ; value display
      ; onChange ~key:room_id changeDisplay
      ; checked (is_current_display display) ]
      []
  in
  let radio_and_label display input_value label_text =
    let full_label_text =
      if is_default_display input_value then label_text ^ " (default)"
      else label_text
    in
    label [class' "m-5"] [radio_input input_value; text full_label_text]
  in
  div
    [class' "p-5 bg-dominant-soft-dark w-fit rounded-2xl ml-5 mb-2"]
    [ radio_and_label Matrix.Chat "chat" "Chat"
    ; radio_and_label Matrix.Forum "forum" "Forum"
    ; radio_and_label Matrix.Statuses "statuses" "Statuses"
    ; radio_and_label Matrix.Media "media" "Media" ]

let dispatch_display model room = function
  | Matrix.Chat ->
      Chat_view.view model room
  | Statuses ->
      Statuses_view.view model room
  | Forum ->
      Forum_view.view model room
  | _ ->
      Chat_view.view model room

let view model room =
  let open Tea.Html in
  div ~unique:"chat"
    [class' "h-full flex flex-col"]
    ( [ div
          [class' "flex p-4 font-bold justify-between items-center"]
          [ h3 [class' "text-4xl mr-4 font-normal"] [text room##name]
          ; Icons.icon ~class':" h-5 w-5" "ellipsis-vertical" ]
      ; display_selector model room ]
    @ dispatch_display model room model.display )
