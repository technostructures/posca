type arrowkey = Up | Left | Down | Right

type pressed_arrowkey = arrowkey option

(* type html_element =
   < scrollTop: int [@bs.set] ; clientHeight: int ; scrollHeight: int > Js.t *)
(* < current_message: int [@bs.set] ; clientHeight: int ; scrollHeight: int > Js.t *)

(* let navigated_from_element element =
   (* match element##scrollTop with *)
   match element##scrollTop with
   | 0 ->
       Up
   | n when n = element##scrollHeight - element##clientHeight ->
       Down
   | _ ->
       Right
   | _ ->
       Left *)

let on_pressed_arrowkey ?(key = "") msg =
  let open Tea.Html in
  onCB "keydown" key (fun ev ->
      match ev##keyCode with
      (* left = 37
         up = 38
         right = 39
         down = 40 *)

      (* | 38 -> GoTo
         (Room (Id room##roomId, Some (matrix_event##getId ()))) *)
      | 38 ->
          None
      (* Room.navigate_up_cmd *)
      (* Room.navigate_up_cmd (room, Some status) *)
      (* FIXME: *)
      (* | 38 -> Some navigate_up_cmd *)
      | keycode ->
          Js.log "Got key code:" ; Js.log keycode ; None )
(* Arrowkeys.on_pressed_arrowkey) *)

(* match Js.Undefined.toOption ev##target with
   | None ->
       None
   | Some target -> ( *)
(* FIXME: *)
(* match navigated (Obj.magic target) with
       | Down ->

   left = 37
   up = 38
   right = 39
   down = 40

           Some (msg Down)
       | Middle ->
           Some (msg Middle)
       | Up -> *)
(* Some (msg Up) ) ) *)

(* match Js.Undefined.toOption target##value with
   | None ->
       None
   | Some value ->
       if ev##keyCode = 38
          (* && [%raw {|ev.ctrlKey|}] *)
       (* FIXME: send "Up" arrowkey event *)
             then Some (msg value)
       else None ) ) *)

(* external get_element_by_id : string -> html_element Js.Nullable.t
     = "getElementById"
   [@@bs.scope "document"] [@@bs.val] *)

(* let scroll_down_cmd = *)
(*   Js.log "scrolling_down"; *)
(*   Tea.Cmd.none *)

(* let current_height () =
   match get_element_by_id "message-list" |> Js.Nullable.toOption with
   | Some elm ->
       Some elm##scrollHeight
   | None ->
       None *)

let navigate_down_element ?(offset = None) element =
  match offset with
  | None ->
      element ## scrollTop #= (element##scrollHeight - element##clientHeight)
  | Some o ->
      element ## scrollTop #= (element##scrollHeight - o)

let navigate_down_cmd = Js.log "scrolling_down" ; Tea.Cmd.none

(* let timeout_scroll_down ?(offset = None) ?(time = 100.0) () =
   Web.Window.setTimeout
     (fun () ->
       let () =
         match get_element_by_id "message-list" |> Js.Nullable.toOption with
         | Some elm ->
             navigate_down_element ~offset elm
         | None ->
             ()
       in
       () )
     time *)

(* index =
   match Belt.Array.get event.children index with
   | Some e ->
       div
         [class' "flex flex-row items-center w-5"]
         [ a
             [ class' "cursor-pointer"
             ; onClick @@ eventMsg event.event (Event.showChild index) ]
             [Icons.icon ~class':"h-5 w-5" icon] ]
   | None -> *)
