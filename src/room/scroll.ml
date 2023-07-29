type scroll_position = Up | Middle | Down

let scrolled_position_element element =
  match element##scrollTop with
  | 0 ->
      Up
  | n when n = element##scrollHeight - element##clientHeight ->
      Down
  | _ ->
      Middle

let on_scroll_up ?(key = "") msg =
  let open Tea.Html in
  onCB "scroll" key (fun ev ->
      match Js.Undefined.toOption ev##target with
      | None ->
          None
      | Some target -> (
        match scrolled_position_element (Obj.magic target) with
        | Down ->
            Some (msg Down)
        | Middle ->
            Some (msg Middle)
        | Up ->
            Some (msg Up) ) )
