module Client = Matrix_client
module Event = Matrix_event
module Subscriptions = Matrix_subscriptions

type room_id = Matrix_sdk.Common.room_id

type room_alias = Matrix_sdk.Common.room_alias

type event_id = Matrix_sdk.Common.event_id

type client = Matrix_sdk.Client.client

type create_room_response = Matrix_sdk.Client.create_room_response

type login_response = Matrix_sdk.Client.login_response

type client_config = Matrix_sdk.Client.client_config

type sync_state = Matrix_sdk.Client.sync_state

type room = Matrix_sdk.Models.room

type room_member = Matrix_sdk.Models.room_member

type user = Matrix_sdk.User.t

type matrix_event = Matrix_sdk.Models.matrix_event

type event_content = Matrix_sdk.Models.event_content

type event_timeline = Matrix_sdk.Models.event_timeline

type event_relation = Matrix_sdk.Event_relation.event_relation

type timeline_window = Matrix_sdk.Timeline_window.t

type room_address = Id of room_id | Alias of room_alias

let get_joined_rooms client =
  client##getJoinedRooms ()
  |> Js.Promise.then_ (fun res ->
         res##joined_rooms |> Belt.List.fromArray |> Js.Promise.resolve )

type prototype

type matrix_error_class = < prototype: prototype > Js.t

external matrix_error_class : matrix_error_class = "MatrixError"
[@@mel.module "matrix-js-sdk/src/http-api"]

let register username password session_id auth =
  Client.client##register username password session_id auth
  |> Js.Promise.catch (fun e ->
         (* we have to do this because of `instanceof MatrixError` in js-sdk returns false if MatrixError has been imported from different places (http-api or http-api/errors) *)
         (* TODO: we probably should do it only if it's a MatrixError (has `errcode`, `data`, `name`) *)
         (* TODO: we probably should do it somewhere else? *)
         let set_prototype : 'a -> prototype -> unit =
          (* CAUTION: don't change the variable names otherwise it'll break :-) *)
          fun _a _b ->
           [%raw {|Object.setPrototypeOf(_a, _b)|}]
         in
         set_prototype e matrix_error_class##prototype ;
         Js.Promise.reject @@ Obj.magic e )

let request_register_email_token email secret attempt =
  Client.client##requestRegisterEmailToken email secret attempt

type client_well_known_part = {base_url: string}

let find_server_config homeserver =
  Matrix_sdk.Client.find_client_config homeserver
  |> Js.Promise.then_ (fun config ->
         let homeserver_wellknown = Js.Dict.unsafeGet config "m.homeserver" in
         match homeserver_wellknown##state with
         | "SUCCESS" ->
             Js.Promise.resolve config
         | _ ->
             let base_url =
               if Js.String.includes ~search:"://" homeserver then homeserver
               else Printf.sprintf "https://%s" homeserver
             in
             let fake_config =
               Js.Dict.fromArray [|("m.homeserver", {base_url})|]
             in
             Matrix_sdk.Client.from_discovery_config (Obj.magic fake_config) )

type room_type = Space | Chat | Forum | Microblogging | Media | DM

let room_type_of_string = function
  | "space" ->
      Space
  | "forum" ->
      Forum
  | "microblogging" ->
      Microblogging
  | "media" ->
      Media
  | "dm" ->
      DM
  | _ ->
      Chat

let string_of_room_type = function
  | Space ->
      "space"
  | Forum ->
      "forum"
  | Microblogging ->
      "microblogging"
  | Media ->
      "media"
  | Chat ->
      "chat"
  | DM ->
      "dm"

let parse_room_type type_string =
  match type_string with
  | "m.space" ->
      Space
  | "m.direct" ->
      DM
  | "org.technostructures.posca.microblogging" ->
      Microblogging
  | "org.technostructures.posca.forum" ->
      Forum
  | "org.technostructures.posca.media" ->
      Media
  | _ ->
      Chat

let room_default_type room =
  match room##getType () |> Js.Undefined.toOption with
  | Some type_string ->
      parse_room_type type_string
  | None ->
      Chat

let room_type room =
  let state_type = room##getType () |> Js.Undefined.toOption in
  let account_data_type =
    match
      room##getAccountData "org.technostructures.posca.display"
      |> Js.Undefined.toOption
    with
    | None ->
        None
    | Some event ->
        let content = event##getContent () in
        Js.Dict.get content "display"
  in
  match (state_type, account_data_type) with
  | _, Some type_string ->
      parse_room_type type_string
  | Some type_string, None ->
      parse_room_type type_string
  | None, None ->
      Chat

let create_room ?(invite = [||]) ?(alias = None) ?(visibility = "public")
    ?(topic = "") ?(display = Chat) name =
  let type' =
    match display with
    | Space ->
        Some ("type", "m.space")
    | Chat ->
        None
    | Microblogging ->
        Some ("type", "org.technostructures.posca.microblogging")
    | Forum ->
        Some ("type", "org.technostructures.posca.forum")
    | Media ->
        Some ("type", "org.technostructures.posca.media")
    | DM ->
        Some ("type", "m.direct")
  in
  let creation_content =
    Belt.Option.map type' (fun tup -> Js.Dict.fromList [tup])
    |> Js.Undefined.fromOption
  in
  (* let initial_state = match space with *)
  (* | Some space_id -> [| *)
  (*   { state_key = space_id *)
  (*   ; type' = "m.space.parent" *)
  (*   ;  *)
  (* |] *)
  (* | None -> [||] *)
  (* in *)
  let options : Matrix_sdk.Client.create_room_options =
    { invite
    ; name
    ; topic
    ; visibility
    ; is_direct= false
    ; creation_content
    ; room_alias_name= Js.Undefined.fromOption alias
    ; initial_state=
        [| { type'= "m.room.guest_access"
           ; content= Js.Dict.fromList [("guest_access", "can_join")]
           ; state_key= "" }
         ; { type'= "m.room.history_visibility"
           ; content= Js.Dict.fromList [("history_visibility", "world_readable")]
           ; state_key= "" } |] }
    (* [%mel.obj {invite; name; room_alias_name= alias; topic; visibility}] *)
  in
  Client.client##createRoom options

let create_dm user =
  let creation_content =
    Belt.Option.map
      (Some ("type", "m.direct"))
      (fun tup -> Js.Dict.fromList [tup])
    |> Js.Undefined.fromOption
  in
  let options : Matrix_sdk.Client.create_room_options =
    { invite= user
    ; name= ""
    ; topic= ""
    ; visibility= "private"
    ; is_direct= true
    ; creation_content
    ; room_alias_name= Js.Undefined.fromOption None
    ; initial_state=
        [| { type'= "m.room.guest_access"
           ; content= Js.Dict.fromList [("guest_access", "forbidden")]
           ; state_key= "" }
         ; { type'= "m.room.history_visibility"
           ; content= Js.Dict.fromList [("history_visibility", "shared")]
           ; state_key= "" } |] }
    (* [%mel.obj {invite; name; room_alias_name= alias; topic; visibility}] *)
  in
  Client.client##createRoom options

let current_user () =
  Client.client##getUserId ()
  |. Js.Nullable.toOption
  |. Belt.Option.flatMap (fun user_id ->
         Client.client##getUser user_id |> Js.Nullable.toOption )

let current_user_name () =
  current_user ()
  |. Belt.Option.flatMap (function user ->
         user##displayName |> Js.Undefined.toOption )

let like_emoji = {js|👍️|js}

let upvote_emoji = {js|👍️|js}

let downvote_emoji = {js|👎️|js}

let reaction_count room event_id emoji =
  match
    room##relations##getChildEventsForEvent event_id "m.annotation" "m.reaction"
    |> Js.Undefined.toOption
  with
  | None ->
      0
  | Some relations -> (
      let sorted_annotations = relations##getSortedAnnotationsByKey () in
      match Js.Array.find ~f:(fun (a, _) -> a = emoji) sorted_annotations with
      | Some (_, set) ->
          set.Matrix_sdk.Set.size
      | None ->
          0 )

let personal_reaction room event_id emoji =
  match
    room##relations##getChildEventsForEvent event_id "m.annotation" "m.reaction"
    |> Js.Undefined.toOption
  with
  | None ->
      None
  | Some relations -> (
      let sorted_annotations = relations##getSortedAnnotationsByKey () in
      match Js.Array.find ~f:(fun (a, _) -> a = emoji) sorted_annotations with
      | None ->
          None
      | Some (_, set) ->
          Js.Array.find
            ~f:(fun e -> Client.client##getSafeUserId () = e##getSender ())
            (Matrix_sdk.Set.to_array set) )

let like_count room event_id = reaction_count room event_id like_emoji

let personal_like room event_id = personal_reaction room event_id like_emoji

let upvote_count room event_id = reaction_count room event_id upvote_emoji

let downvote_count room event_id = reaction_count room event_id downvote_emoji

let score room event_id =
  upvote_count room event_id - downvote_count room event_id

let personal_upvote room event_id = personal_reaction room event_id upvote_emoji

let personal_downvote room event_id =
  personal_reaction room event_id downvote_emoji

let remove_mx_reply formatted_body =
  let regexp =
    Js.Re.fromStringWithFlags ~flags:"s" "^<mx-reply>.+<\\/mx-reply>"
  in
  Js.String.replaceByRe ~regexp ~replacement:"" formatted_body

let remove_title body =
  let regexp = [%re "/^#+ (.*?)\\n\\n/s"] in
  Js.String.replaceByRe ~regexp ~replacement:"" body

let remove_title_formatted body =
  let regexp = [%re "/^(<h[1-5]>.+?<\\/h[1-5]>)/"] in
  Js.String.replaceByRe ~regexp ~replacement:"" body

(* inspired by https://github.com/element-hq/element-web/blob/c659afa8db8e0dde59dd96ea43e927b54bf72a11/src/Unread.ts#L25 *)
(* very simplified *)
let event_triggers_unread_count event =
  if event##getSender () = Client.client##getSafeUserId () then false
  else if event##getType () = "m.room.message" && not (event##isRedacted ())
  then true
  else false

type membership = Ban | Invite | Join | Knock | Leave | Other

let get_my_membership room =
  match room##getMyMembership () with
  | "ban" ->
      Ban
  | "invite" ->
      Invite
  | "join" ->
      Join
  | "knock" ->
      Knock
  | "leave" ->
      Leave
  | _ ->
      Other

let upload_file file =
  Client.client##uploadContent file (Js.Dict.empty ())
  |> Js.Promise.then_ (fun res -> Js.Promise.resolve res##content_uri)

let is_direct room =
  match Client.client##getAccountData "m.direct" |> Js.Undefined.toOption with
  | None ->
      false
  | Some direct_data_event ->
      let direct_data_content = direct_data_event##getContent () in
      (* dirty hack because we have event_content = string Js.Dict.t but here it is a string array Js.Dict.t *)
      direct_data_content |> Obj.magic |> Js.Dict.values
      |> Belt.Array.concatMany
      |. Belt.Array.some (fun room_id -> room_id = room##roomId)
