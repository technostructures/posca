type html_element =
  < scrollTop: int [@mel.set]
  ; clientHeight: int
  ; scrollHeight: int
  ; offsetTop: int
  ; lastChild: html_element Js.Nullable.t
  ; scrollIntoView: bool -> unit [@mel.meth] >
  Js.t

external get_element_by_id : string -> html_element Js.Nullable.t
  = "getElementById"
[@@mel.scope "document"]

(* Free: distance to top, distance to bottom *)
type scroll_type = Top | Bottom | Free of int * int | Event of string

let scrolled_position_in_element element =
  match element##scrollTop with
  | 0 ->
      Top
  | n when n = element##scrollHeight - element##clientHeight ->
      Bottom
  | n ->
      Free (n, element##scrollHeight - n)

let on_scroll ?(key = "") msg =
  Tea.Html.Events.onCB "scroll" ~key (fun event ->
      let target = Webapi.Dom.Event.target event in
      match scrolled_position_in_element (Obj.magic target) with
      | Bottom ->
          Some (msg Bottom)
      | Free (n1, n2) ->
          (* Js.log n ; *)
          Some (msg (Free (n1, n2)))
      | Top ->
          Some (msg Top)
      | Event _ ->
          failwith "gated" )

(* let scrolled_down_element element = *)
(*   element##scrollTop + element##clientHeight = element##scrollHeight *)

let scroll_to_bottom_of_element ?(offset = None) element =
  let scroll () =
    match offset with
    | None ->
        (* Js.log "set bottom"; *)
        (* element ## scrollTop #= (element##scrollHeight) *)
        element ## scrollTop #= (element##scrollHeight - element##clientHeight)
    | Some o ->
        element ## scrollTop #= (element##scrollHeight - o)
  in
  scroll () ;
  Js.Global.setTimeout ~f:(fun () -> scroll ()) 200 |> ignore

(* let scroll_to_bottom_of_element element = *)
(*   match element##lastChild |> Js.Nullable.toOption with *)
(*   | None -> *)
(*       () *)
(*   | Some child -> *)
(*       child##scrollIntoView false *)

let scroll_to_position_in_element position element =
  (* Js.log element ; *)
  (* Js.log element##scrollTop ; *)
  (* Js.log position ; *)
  element ## scrollTop #= position

let scroll_to_position_from_bottom_in_element position_from_bottom element =
  (* Js.log element ; *)
  (* Js.log element##scrollTop ; *)
  (* Js.log element##scrollHeight ; *)
  (* Js.log position_from_bottom ; *)
  (* Js.log position ; *)
  let scroll () =
    element ## scrollTop #= (element##scrollHeight - position_from_bottom)
  in
  scroll () ;
  Js.Global.setTimeout ~f:(fun () -> scroll ()) 250 |> ignore

let scroll_to_id_in_element id element =
  let scroll () =
    match get_element_by_id id |> Js.Nullable.toOption with
    | Some elm ->
        let offset = elm##offsetTop in
        element ## scrollTop #= (offset - 200)
    | None ->
        ()
  in
  scroll () ;
  Js.Global.setTimeout ~f:(fun () -> scroll ()) 50 |> ignore

(* let scroll_down_cmd = *)
(*   Js.log "scrolling_down"; *)
(*   Tea.Cmd.none *)

let current_scroll_height () =
  match get_element_by_id "message-list" |> Js.Nullable.toOption with
  | Some elm ->
      Some elm##scrollHeight
  | None ->
      None

let current_scroll_position_to_bottom () =
  match get_element_by_id "message-list" |> Js.Nullable.toOption with
  | Some elm ->
      Some (elm##scrollHeight - elm##scrollTop)
  | None ->
      None

let message_list_timeout_do ?(time = 100) fn =
  Js.Global.setTimeout
    ~f:(fun () ->
      let () =
        match get_element_by_id "message-list" |> Js.Nullable.toOption with
        | Some elm ->
            fn elm
        | None ->
            ()
      in
      () )
    time

let scroll_to_bottom_timeout ?(_offset = None) ?(time = 100) () =
  message_list_timeout_do ~time (fun element ->
      scroll_to_bottom_of_element element )

let scroll_to_position_from_bottom_timeout ?(time = 100) position_from_bottom =
  message_list_timeout_do ~time (fun element ->
      scroll_to_position_from_bottom_in_element position_from_bottom element )

let scroll_to_position_timeout ?(time = 100) position =
  message_list_timeout_do ~time (fun element ->
      scroll_to_position_in_element position element )

let scroll_to_event_timeout ?(time = 100) event_id =
  message_list_timeout_do ~time (fun element ->
      scroll_to_id_in_element event_id element )

let scrolled_element_props key initial_scroll msg =
  [ Tea.Html.Attributes.id "message-list"
  ; Vdom.onMountCB (function
      | None ->
          (* Js.log "no elem on mount" ; *)
          None
      | Some elm ->
          (* Js.log "setting scroll" ; *)
          (* Js.log elm ; *)
          (* Js.log initial_scroll ; *)
          let element : html_element = Obj.magic elm in
          let () =
            match initial_scroll with
            | Top ->
                ()
            | Bottom ->
                scroll_to_bottom_of_element element
            | Free (position, _) ->
                scroll_to_position_in_element position element
            | Event event_id ->
                scroll_to_id_in_element event_id element
          in
          None )
  ; on_scroll ~key:(key ^ "scroll") msg ]
