open Timeline

let input_area timeline room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  if room##maySendMessage () then
    if timeline.send_editor.state != Closed then
      div
        [class' "flex flex-col items-center p-4"]
        [ Editor.view
            ~container_classes:
              "w-full max-w-(--breakpoint-md) items-center justify-center"
            ~textarea_classes:"h-24" timeline.send_editor
          |> Vdom.map editorMsg ]
    else
      div
        [class' "flex flex-col items-center p-4"]
        [ Components.button_link ~msg:ShowSendBox
            ~classes:
              "w-fit cursor-pointer rounded-lg border-2 bg-dominant-light px-8 \
               py-2 font-bold shadow hover:bg-dominant-soft-light \
               hover:shadow-md dark:bg-dominant-dark \
               dark:hover:bg-dominant-soft-dark"
            "New status" ]
  else noNode

let view timeline room events =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let message_list =
    events |> Event.sort
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           div
             [class' ""]
             [ div
                 [ class'
                     "absolute z-10 h-4 w-full bg-linear-to-b \
                      from-dominant-light to-transparent \
                      dark:from-dominant-dark" ]
                 []
             ; div
                 [class' "mx-auto max-w-(--breakpoint-md) pt-4"]
                 [ Common_view.message_card ~room ~event
                     ~on_click:(fun room event ->
                       goTo @@ Room (Id room##roomId, Some (event##getId ())) )
                     () ] ] )
    |> Belt.List.fromArray
  in
  [ input_area timeline room
  ; div
      ~unique:(room##roomId ^ "microblogging")
      [ id "message-list"
      ; class' "gradient-fade-to-b grow space-y-10 overflow-y-scroll pb-4"
      ; Scroll.on_scroll ~key:(room##roomId ^ "scroll") scrolled ]
      message_list ]
