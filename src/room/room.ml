type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.event_id option
  | LoadedTimelineWindow of Matrix.timeline_window
  | ChangeDisplay of string
  | ShowDisplayModal
  | HideDisplayModal
  | SentMessage of (< event_id: string > Js.t, string) result
  | ChangedDisplay of (bool, string) result
  | GotEvent of Matrix.matrix_event * bool
  | FetchedEvent of (Matrix.matrix_event, string) result
  | SubRoomMsg of string * Subroom.msg
[@@deriving accessors]

type model =
  { display: Matrix.room_type
  ; subrooms: Subroom.model Js.Dict.t
  (* ; current_event: Matrix.matrix_event option } *)
  ; current_event: string option }

let display_to_string = function
  | Matrix.Chat ->
      "chat"
  | Forum ->
      "forum"
  | Statuses ->
      "statuses"
  | Media ->
      "media"
  | Space ->
      "space"

let display_to_identifier_string = function
  | Matrix.Chat ->
      "org.technostructures.posca.chat"
  | Forum ->
      "org.technostructures.posca.forum"
  | Statuses ->
      "org.technostructures.posca.statuses"
  | Media ->
      "org.technostructures.posca.media"
  | Space ->
      "org.technostructures.posca.space"

let string_to_display = function
  | "org.technostructures.posca.forum" ->
      Matrix.Forum
  | "org.technostructures.posca.statuses" ->
      Statuses
  | "org.technostructures.posca.media" ->
      Media
  | _ ->
      Chat

let msg_to_string = function
  | GoTo _ ->
      "GoTo"
  | SetCurrent _ ->
      "SetCurrent"
  | LoadedTimelineWindow _ ->
      "LoadedTimelineWindow"
  | ChangeDisplay _ ->
      "ChangeDisplay"
  | ShowDisplayModal ->
      "ShowDisplayModal"
  | HideDisplayModal ->
      "HideDisplayModal"
  | SentMessage _ ->
      "SentMessage"
  | ChangedDisplay _ ->
      "ChangedDisplay"
  | GotEvent _ ->
      "GotEvent"
  | FetchedEvent _ ->
      "FetchedEvent"
  | SubRoomMsg _ ->
      "SubRoomMsg"

let subroom_id_of_event display event =
  match display with
  | Matrix.Chat ->
      ""
  | _ -> (
    match event##getThread () |> Js.Undefined.toOption with
    | None ->
        event##getId ()
    | Some thread ->
        thread##id )

let get_subroom room model maybe_event =
  let subroom_id =
    match maybe_event with
    | None ->
        ""
    | Some event ->
        subroom_id_of_event model.display event
  in
  Js.Dict.get model.subrooms subroom_id

let get_current_subroom room model = get_subroom room model model.current_event

let fetch_event_cmd room event_id =
  ( match room##findEventById event_id |> Js.Undefined.toOption with
  | Some e ->
      Js.Promise.resolve e
  | None ->
      Matrix.client##fetchRoomEvent room##roomId event_id
      |> Js.Promise.then_ (fun t ->
             let e = [%raw {| matrixc.getEventMapper()(t)|}] in
             Js.Promise.resolve e ) )
  |. Tea_promise.result fetchedEvent

let load_timeline_window_live_cmd timeline_window =
  timeline_window##load Js.Undefined.empty
  |> Js.Promise.then_ (fun _ -> Js.log "loaded live"; timeline_window##paginate "b" 200)
  |> Js.Promise.then_ (fun _ -> Js.log "paginated live"; Js.Promise.resolve timeline_window)
  (* |. Tea_promise.result (loadedTimelineWindow None) *)
  |. Tea_promise.result (fun result ->
      Js.log "end of live load cmd"; 
         SubRoomMsg ("", Subroom.LoadedTimelineWindow (None, result)) )

let init_room_cmd room maybe_event_id =
  (* we have deactivated thread support so those functions do nothing *)
  (* room##createThreadsTimelineSets () *)
  (* |> Js.Promise.then_ (fun _ -> room##fetchRoomThreads ()) *)
  (* |> Js.Promise.catch (fun _ -> Js.Promise.resolve ()) *)
  (* |. Tea_promise.cmd (fun _ -> Some (LoadedTimelineWindow maybe_event_id)) *)
      let timeline_set = room##getUnfilteredTimelineSet () in
      let timeline_window =
        Matrix_sdk.Timeline_window.create Matrix.client timeline_set
      in
            Js.log "load timeline window at init" ;
            load_timeline_window_live_cmd timeline_window

(* let load_timeline_window_event_cmd display timeline_window event = *)
(*   Js.log "0"; *)
(*   let event_id = event##getId () in *)
(*   timeline_window##load (Js.Undefined.return event_id) *)
(*   |> Js.Promise.then_ (fun _ -> timeline_window##paginate "f" 200) *)
(*   |> Js.Promise.then_ (fun _ -> timeline_window##paginate "b" 200) *)
(*   |> Js.Promise.then_ (fun _ -> Js.Promise.resolve timeline_window) *)
(*   (* |. Tea_promise.result (loadedTimelineWindow (Some event)) *) *)
(*   |. Tea_promise.result (fun result -> *)
(*          SubRoomMsg *)
(*            ( subroom_id_of_event display event *)
(*            , Subroom.LoadedTimelineWindow (Some event, result) ) ) *)

let init room ?timeline_set maybe_event_id =
  let () = Js.log "INIT ROOM" in
  (* ( { new_post_title= "" *)
  (*   ; send_editor= Editor.init room##roomId *)
  ( { display= Matrix.room_type room
    ; subrooms= Js.Dict.empty ()
    ; current_event= None }
  (* , Tea.Cmd.batch [init_room_cmd room maybe_event_id; Tea.Cmd.msg (SetCurrent maybe_event_id)] ) *)
  (* , Tea.Cmd.msg (SetCurrent maybe_event_id) ) *)
  , init_room_cmd room maybe_event_id )

let change_display_cmd display room =
  let content : string Js.Dict.t = Js.Dict.fromList [("display", display)] in
  Tea_promise.result
    (Matrix.client##setRoomAccountData
       room##roomId "org.technostructures.posca.display" content )
    changedDisplay

(* let get_current_timeline_window room model = *)
(*   let thread_id = *)
(*     Belt.Option.flatMap model.current_event (fun event -> *)
(*         event##getThread () |> Js.Undefined.toOption ) *)
(*     |. Belt.Option.map (fun thread -> thread##id) *)
(*     |. Belt.Option.getWithDefault "" *)
(*   in *)
(*   match Js.Dict.get model.subrooms thread_id with *)
(*   | Some tv -> *)
(*       tv.timeline_window *)
(*   | None -> *)
(*       (* this should not happen? *) *)
(*       Matrix_sdk.Timeline_window.create Matrix.client *)
(*         (room##getUnfilteredTimelineSet ()) *)

(* let update_events_for_current_view model f = *)
(*   let thread_id = *)
(*     Belt.Option.flatMap model.current_event (fun event -> *)
(*         event##getThread () |> Js.Undefined.toOption ) *)
(*     |. Belt.Option.map (fun thread -> thread##id) *)
(*     |. Belt.Option.getWithDefault "" *)
(*   in *)
(*   match Js.Dict.get model.subrooms thread_id with *)
(*   | Some tw -> *)
(*       Js.Dict.set model.subrooms thread_id {tw with events= f tw.events} *)
(*   | None -> *)
(*       Js.log "NO TW: update_events_for_current_view" *)

(* let update_events_cmd_for_current_view model f = *)
(*   let thread_id = *)
(*     Belt.Option.flatMap model.current_event (fun event -> *)
(*         event##getThread () |> Js.Undefined.toOption ) *)
(*     |. Belt.Option.map (fun thread -> thread##id) *)
(*     |. Belt.Option.getWithDefault "" *)
(*   in *)
(*   match Js.Dict.get model.subrooms thread_id with *)
(*   | Some tw -> *)
(*       let events, cmd = f tw.events in *)
(*       Js.Dict.set model.subrooms thread_id {tw with events} ; *)
(*       cmd *)
(*   | None -> *)
(*       Js.log "NO TW: update_events_cmd_for_current_view" ; *)
(*       Tea.Cmd.none *)

let update_events_for_relevant_views model room event f =
  (* Js.log @@ event##getContent (); *)
  let thread_cmd =
    event##getThread ()
    |> Js.Undefined.toOption
    |. Belt.Option.map (fun thread ->
           let thread_id = thread##id in
           match Js.Dict.get model.subrooms thread_id with
           | Some tw ->
               let () =
                 Js.Dict.set model.subrooms thread_id
                   {tw with events= f tw.events}
               in
               Tea.Cmd.none
           | None ->
               Js.log "NO TW: update_events_for_relevant_view thread" ;
               Tea.Cmd.none
           (* let timeline_window = *)
           (*   Matrix_sdk.Timeline_window.create Matrix.client *)
           (*     (room##getUnfilteredTimelineSet ()) *)
           (* in *)
           (* let () = *)
           (*   Js.Dict.set model.subrooms "" *)
           (*     {timeline_window; status= Loaded; events= f [||]} *)
           (* in *)
           (* Js.log "1"; *)
           (* load_timeline_window_live_cmd timeline_window *) )
    |. Belt.Option.getWithDefault Tea.Cmd.none
  in
  match Js.Dict.get model.subrooms "" with
  | Some tw ->
      Js.Dict.set model.subrooms "" {tw with events= f tw.events} ;
      thread_cmd
  | None ->
      Js.log "NO TW: update_events_for_relevant_view no thread" ;
      Tea.Cmd.none
(* let timeline_window = *)
(*   Matrix_sdk.Timeline_window.create Matrix.client *)
(*     (room##getUnfilteredTimelineSet ()) *)
(* in *)
(* Js.Dict.set model.subrooms "" *)
(*   {timeline_window; status= Loaded; events= f [||]} ; *)
(* Tea.Cmd.batch [load_timeline_window_live_cmd timeline_window; thread_cmd] *)

let maybe_thread_event room event = function
  | Matrix.Chat ->
      ()
  | _ -> (
    match event##getThread () |> Js.Undefined.toOption with
    | Some _ ->
        ()
    | None ->
        room##createThread (event##getId ()) event [||] |> ignore )

let events_for_thread model thread_id =
  match Js.Dict.get model.subrooms "" with
  | None -> [||]
  | Some {events; _} -> Belt.Array.keep events (fun event -> event.event##getId () = thread_id)

let update room model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent current_event ->
      let fetch_cmd = match current_event with
      | None -> Tea.Cmd.none
      | Some event_id -> fetch_event_cmd room event_id
      in
      ({model with current_event}, Tea.Cmd.batch [fetch_cmd])
  (* | SetCurrent None -> *)
  (*     Js.log "sc"; *)
  (*     let cmd1 = *)
  (*       match Js.Dict.get model.subrooms "" with *)
  (*       | Some tw -> *)
  (*           Tea.Cmd.none *)
  (*       | None -> *)
  (*           let timeline_window = *)
  (*             Matrix_sdk.Timeline_window.create Matrix.client *)
  (*               (room##getUnfilteredTimelineSet ()) *)
  (*           in *)
  (*           Js.log "2" ; *)
  (*           load_timeline_window_live_cmd timeline_window *)
  (*     in *)
  (*     let cmd2 = *)
  (*       Tea.Cmd.msg *)
  (*         (SubRoomMsg *)
  (*            ( "" *)
  (*            , Subroom.SetCurrent None ) ) *)
  (*     in *)
  (*     ({model with current_event= None}, Tea.Cmd.batch [cmd1; cmd2]) *)
  (* | SetCurrent (Some event_id) -> *)
  (*     Js.log "s"; *)
  (*     (model, fetch_event_cmd room event_id) *)
  | LoadedTimelineWindow timeline_window ->
      (* TODO: remove the maybe_event *)
      Js.log "3" ;
      let subroom = Subroom.init "" model.current_event timeline_window in
      let () = Js.Dict.set model.subrooms "" subroom in
      (* (model, load_timeline_window_live_cmd timeline_window) *)
      (model, Tea.Cmd.none)
  (* | LoadedTimelineWindow (Some event_id) -> *)
  (*     (model, fetch_event_cmd room event_id) *)
  | ChangeDisplay display ->
      (* Js.log display ; *)
      let modal = Html.get_element_by_id "display_modal" in
      let () = Html.close_modal_unsafe modal in
      let cmd = change_display_cmd display room in
      ({model with display= string_to_display display}, cmd)
  | ShowDisplayModal ->
      let modal = Html.get_element_by_id "display_modal" in
      let () = Html.show_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | HideDisplayModal ->
      let modal = Html.get_element_by_id "display_modal" in
      let () = Html.close_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | FetchedEvent (Ok event) ->
      Js.log "f";
      (* maybe_thread_event room event model.display ; *)
      (* let thread = event##getThread () |> Js.Undefined.toOption in *)
      (* let thread_id = *)
      (*   match thread with Some thread -> thread##id | None -> "" *)
      (* in *)
      (* let timeline_window = *)
      (*   match Js.Dict.get model.subrooms thread_id with *)
      (*   | Some {timeline_window; _} -> *)
      (*       timeline_window *)
      (*   | None -> *)
      (*       let timeline_set = *)
      (*         (* match thread with *) *)
      (*         (* | Some thread -> *) *)
      (*             (* thread##getUnfilteredTimelineSet () *) *)
      (*         (* | None -> *) *)
      (*             room##getUnfilteredTimelineSet () *)
      (*       in *)
      (*       Js.log timeline_set; *)
      (*       Matrix_sdk.Timeline_window.create Matrix.client timeline_set *)
      (* in *)
      (* let subroom_id = subroom_id_of_event model.display event in *)
      (* let cmd1 = *)
      (*   match Js.Dict.get model.subrooms subroom_id with *)
      (*   | Some _subroom -> *)
      (*       Tea.Cmd.none *)
      (*   | None -> *)
      (*       let subroom = *)
      (*         Subroom.init ~events:(events_for_thread model thread_id) subroom_id model.current_event timeline_window *)
      (*       in *)
      (*       let () = Js.Dict.set model.subrooms subroom_id subroom in *)
      (*       load_timeline_window_event_cmd model.display timeline_window event *)
      (* in *)
      (* let cmd2 = *)
      (*   Tea.Cmd.msg *)
      (*     (SubRoomMsg *)
      (*        ( subroom_id *)
      (*        , Subroom.SetCurrent (Some event) ) ) *)
      (* in *)
      (* ({model with current_event= Some event}, Tea.Cmd.batch [cmd1; cmd2]) *)
      (model, Tea.Cmd.none)
  | FetchedEvent (Error err) ->
      let () = Js.log "EVENT NOT FOUND" in
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | ChangedDisplay (Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | ChangedDisplay (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | SentMessage (Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | SentMessage (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GotEvent (matrix_event, is_current) ->
      (* let is_current_subroom = *)
      (*   match model.current_event with *)
      (*   | None -> *)
      (*       is_current && subroom_id_of_event model.display matrix_event = "" *)
      (*   | Some current_event -> *)
      (*       is_current *)
      (*       && subroom_id_of_event model.display matrix_event *)
      (*          = subroom_id_of_event model.display current_event *)
      (* in *)
      (* (* let update_cmd = *) *)
      (* (*   update_events_for_relevant_views model room matrix_event (fun events -> *) *)
      (* (*       Event.add_event events matrix_event ) *) *)
      (* (* in *) *)
      (* (* Js.log update_cmd; *) *)
      (* (* let scroll_cmd = *) *)
      (* (*   new_event_scroll_cmd model.scrolled_position model.display *) *)
      (* (* in *) *)
      (* (* Js.log events ; *) *)
      (* (* Js.log model.timeline_windows ; *) *)
      (* let cmd = *)
      (*   Tea.Cmd.msg *)
      (*     (SubRoomMsg *)
      (*        ( subroom_id_of_event model.display matrix_event *)
      (*        , Subroom.GotEvent (matrix_event, is_current_subroom) ) ) *)
      (* in *)
      (* (model, cmd) *)
      (model, Tea.Cmd.none)
  | SubRoomMsg (_room, GoTo route) ->
      (model, Tea.Cmd.msg (GoTo route))
  | SubRoomMsg (subroom_id, msg) -> (
    match Js.Dict.get model.subrooms subroom_id with
    | None ->
        let () = Js.log "subroommsg for non existing subroom" in
        (* let () = Js.log msg in *)
        (model, Tea.Cmd.none)
    | Some subroom ->
        let subroom_model, subroom_cmd =
          Subroom.update room model.display subroom msg
        in
        let () = Js.Dict.set model.subrooms subroom_id subroom_model in
        (model, Tea.Cmd.map (subRoomMsg subroom_id) subroom_cmd) )
