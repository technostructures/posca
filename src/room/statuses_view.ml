open Room

let input_area model room =
  let open Tea.Html in
  if room##maySendMessage () then
    Components.send_box ~additional_classes:"h-24" room##roomId
      model.new_message Html.on_ctrl_enter sendMessage saveMessage
  else noNode

let view model room =
  let open Tea.Html in
  let message_list =
    model.events
    |. Belt.Array.map (fun event -> Common_view.tree_of_cards model room event)
    |> Belt.List.fromArray
  in
  [ input_area model room
  ; div
      ~unique:(room##roomId ^ "statuses")
      [ id "message-list"
      ; class' "grow overflow-y-scroll"
      ; Scroll.on_scroll scrolled ]
      [div [class' ""] message_list] ]
