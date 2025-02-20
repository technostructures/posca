open Timeline

let view model timeline room root_event current_event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let tree =
    (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
    Common_view.tree_of_cards ~model ~timeline ~room ~event:root_event
      ~on_click:(fun room event ->
        goTo @@ Room (Id room##roomId, Some (event##getId ())) )
      ()
  in
  [ div
      ~unique:(room##roomId ^ "microblogging" ^ root_event##getId ())
      [ id "message-list"
      ; class' "gradient-fade-to-b grow overflow-y-scroll"
      ; Scroll.on_scroll
          ~key:(room##roomId ^ "scroll" ^ root_event##getId ())
          scrolled ]
      [ div [class' "gradient-fade-to-b absolute z-10 h-4 w-full"] []
      ; div
          [class' ""]
          [ Common_view.thread_buttons ~additional_classes:"md:flex!" room
              current_event
          ; tree ] ] ]
