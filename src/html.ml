let on_key ?(key = "") test_key msg =
  let open Tea.Html in
  onCB "keydown" key (fun ev ->
      match Js.Undefined.toOption ev##target with
      | None ->
          None
      | Some target -> (
        match Js.Undefined.toOption target##value with
        | None ->
            None
        | Some value ->
            if test_key ev then
              let () = ev##preventDefault () |> ignore in
              Some msg
            else None ) )

let on_key_value ?(key = "") test_key msg =
  let open Tea.Html in
  onCB "keydown" key (fun ev ->
      match Js.Undefined.toOption ev##target with
      | None ->
          None
      | Some target -> (
        match Js.Undefined.toOption target##value with
        | None ->
            None
        | Some value ->
            if test_key ev then
              let () = ev##preventDefault () |> ignore in
              Some (msg value)
            else None ) )

let on_enter ?(key = "") msg =
  on_key ~key
    (fun ev ->
      ev##keyCode = 13 && [%raw {|!ev.ctrlKey|}] && [%raw {|!ev.shiftKey|}] )
    msg

let on_enter_value ?(key = "") msg =
  on_key_value ~key
    (fun ev ->
      ev##keyCode = 13 && [%raw {|!ev.ctrlKey|}] && [%raw {|!ev.shiftKey|}] )
    msg

let on_ctrl_enter ?(key = "") msg =
  on_key ~key (fun ev -> ev##keyCode = 13 && [%raw {|ev.ctrlKey|}]) msg

let on_ctrl_enter_value ?(key = "") msg =
  on_key_value ~key (fun ev -> ev##keyCode = 13 && [%raw {|ev.ctrlKey|}]) msg
