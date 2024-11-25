open Timeline

let input_area model timeline room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  if room##maySendMessage () then
    if timeline.send_editor.state != Closed then
      div
        [class' "flex flex-col items-center p-2"]
        [ Editor.view
            ~container_classes:
              "w-full max-w-screen-md items-center justify-center"
            ~textarea_classes:"h-24" timeline.send_editor
          |> Vdom.map editorMsg ]
    else
      div
        [class' "flex flex-col items-center"]
        [ Components.button_link ~msg:ShowSendBox
            ~classes:
              "mt-8 w-fit cursor-pointer rounded-lg border px-8 py-2 \
               hover:bg-dominant-soft-dark"
            "New status" ]
  else noNode

let view model timeline room events =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let message_list =
    events
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           Common_view.message_card ~room ~event
             ~on_click:(fun room event ->
               goTo @@ Room (Id room##roomId, Some (event##getId ())) )
             () )
    |> Belt.List.fromArray
  in
  [ input_area model timeline room
  ; div
      ~unique:(room##roomId ^ "statuses")
      [ id "message-list"
      ; class' "grow overflow-y-scroll mx-auto max-w-screen-md"
      ; Scroll.on_scroll scrolled ]
      [div [class' ""] message_list] ]
