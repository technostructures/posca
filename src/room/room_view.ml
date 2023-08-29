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

let display_to_icon = function
  | Matrix.Space ->
      "plus"
  | Chat ->
      "plus"
  | Forum ->
      "plus"
  | Statuses ->
      "plus"
  | Media ->
      "plus"

let display_selectorr model room =
  let room_id = room##roomId in
  (* let open Tea.Html in *)
  let current_display = model.display in
  Js.log current_display ;
  let is_current_display display =
    current_display = string_to_display display
  in
  let default_display = Matrix.room_type room in
  let other_displays =
    Tablecloth.List.filter [Matrix.Chat; Forum; Statuses; Media]
      ~f:(fun display -> display != current_display )
  in
  let button_text =
    if current_display = default_display then display_to_string current_display
    else
      display_to_string default_display
      ^ " displayed as "
      ^ display_to_string current_display
  in
  let other_buttons =
    Tablecloth.List.map other_displays ~f:(fun display ->
        ( None
        , Some (ChangeDisplay (display_to_string display))
        , display_to_icon display
        , ( if default_display = display then
              "display as " ^ display_to_string display ^ " (as intended)"
            else "display as " ^ display_to_string display )
        , if default_display = display then "font-bold" else "" ) )
  in
  Components.ClickDropdown.element "text-lg font-light mr-2"
    ~items:other_buttons
    ~button_text:(display_to_string current_display)
    ~button_label:(display_to_string current_display)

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
          [ class'
              "flex pt-4 pb-2 mx-4 mb-2 border-b-2 border-dominant-soft-dark \
               font-bold justify-between items-center" ]
          [ h3 [class' "text-4xl mr-4 font-normal"] [text room##name]
          ; display_selectorr model room
          ; Icons.icon ~class':" h-5 w-5" "room-menu" ] ]
    @ dispatch_display model room model.display )
