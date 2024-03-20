external show_modal_unsafe : Web_node.t Js.nullable -> unit = "showModal"
[@@bs.send]

external close_modal_unsafe : Web_node.t Js.nullable -> unit = "close"
[@@bs.send]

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

let registerGlobal name key tagger =
  let open Vdom in
  let enableCall callbacks_base =
    let callbacks = ref callbacks_base in
    let fn ev = Some (tagger ev) in
    let handler = EventHandlerCallback (key, fn) in
    let elem = Web_node.document_node in
    let cache = eventHandler_Register callbacks elem name handler in
    fun () ->
      let _ = eventHandler_Unregister elem name cache in
      ()
  in
  Tea_sub.registration key enableCall

external window_width : int = "innerWidth" [@@bs.scope "window"]

let is_mobile () = window_width < 768
