module Common = Matrixclient_common
module Event = Matrixclient_event
module Room = Matrixclient_room
module RoomMember = Matrixclient_room_member
module RoomState = Matrixclient_room_state
module Store = Matrixclient_store

type user_id = string

type access_token = string

type home_server = string

type device_id = string

type login_map = string Js.Dict.t

type data

type event_emitter

type event_type = string

(* ([ | `room_message [@bs.as "m.room.message"] ] [@bs.string]) *)

type login_response =
  < user_id: user_id
  ; access_token: access_token
  ; home_server: home_server
  ; device_id: device_id >
  Js.t

type create_room_options =
  < room_alias_name: string option
  ; visibility: string
  ; (* either public or private *)
  invite: user_id array
  ; name: string
  ; topic: string >
  Js.t

type create_room_response =
  < room_id: Matrixclient_common.room_id ; room_alias: string option > Js.t

type client_config_part =
  < base_url: string Js.Nullable.t
  ; error: string Js.Nullable.t
  ; state: string >
  Js.t

type client_config = client_config_part Js.Dict.t

type auto_discovery =
  < findClientConfig: string -> client_config Js.Promise.t [@bs.meth] > Js.t

type paginate_opts = < backwards: bool ; limit: int > Js.t

type client =
  < credentials: < userId: user_id > Js.t
  ; clientRunning: bool
  ; getAccessToken: unit -> access_token [@bs.meth]
  ; startClient: unit -> unit [@bs.meth]
  ; stopClient: unit -> unit [@bs.meth]
  ; login: string -> string Js.Dict.t -> login_response Js.Promise.t [@bs.meth]
  ; loginWithPassword: string -> string -> login_response Js.Promise.t
        [@bs.meth]
  ; register:
         string
      -> string
      -> string option
      -> < session: string ; _type: string > Js.t option
      -> login_response Js.Promise.t
        [@bs.meth]
  ; logout: unit -> string Js.Dict.t [@bs.meth]
  ; isLoggedIn: unit -> bool [@bs.meth]
  ; getAccountData: string -> Matrixclient_event.matrix_event [@bs.meth]
  ; setRoomAccountData:
         Matrixclient_common.room_id
      -> string
      -> string Js.Dict.t
      -> bool Js.Promise.t
        [@bs.meth]
  ; createRoom: create_room_options -> create_room_response Js.Promise.t
        [@bs.meth]
  ; getUserId: unit -> user_id [@bs.meth]
  ; getUser: user_id -> Matrixclient_user.t Js.Nullable.t [@bs.meth]
  ; getJoinedRooms:
         unit
      -> < joined_rooms: Matrixclient_common.room_id array > Js.t Js.Promise.t
        [@bs.meth]
  ; sendMessage:
         Matrixclient_common.room_id
      -> Matrixclient_event.event_content
      -> < event_id: string > Js.t Js.Promise.t
        [@bs.meth]
  ; store: Matrixclient_store.t
  ; getRoom: Matrixclient_common.room_id -> Matrixclient_room.t Js.Nullable.t
        [@bs.meth]
  ; resolveRoomAlias:
      Matrixclient_common.room_id -> < room_id: string > Js.t Js.Promise.t
        [@bs.meth]
  ; peekInRoom: Matrixclient_common.room_id -> Matrixclient_room.t Js.Promise.t
        [@bs.meth]
  ; _AutoDiscovery: auto_discovery
  ; paginateEventTimeline:
      Matrixclient_room.event_timeline -> paginate_opts -> bool Js.Promise.t
        [@bs.meth] >
  Js.t

(* external matrixcs : client = "matrixcs" [@@bs.val] *)
(* external matrixcs : client = "matrixc" [@@bs.scope "window"] *)

external find_client_config : string -> client_config Js.Promise.t
  = "findClientConfig"
[@@bs.scope "AutoDiscovery"] [@@bs.module "matrix-js-sdk"]

(* external sendStateEventStatement : *)
(*      client *)
(*   -> Matrixclient_common.room_id *)
(*   -> string (1* event type *1) *)
(*   -> [%bs.obj: < objects : string array > ] (1* can be anything *1) *)
(*   -> string (1* state key *1) *)
(*   -> string Js.Promise.t = "sendStateEvent" *)
(*   [@@bs.send] *)

(* external sendStateEventType : *)
(*      client *)
(*   -> Matrixclient_common.room_id *)
(*   -> string (1* event type *1) *)
(*   -> [%bs.obj: < _type : string > ] (1* can be anything *1) *)
(*   -> string (1* state key *1) *)
(*   -> string Js.Promise.t = "sendStateEvent" *)
(*   [@@bs.send] *)

(* external sendStateEventId : *)
(*      client *)
(*   -> Matrixclient_common.room_id *)
(*   -> string (1* event type *1) *)
(*   -> [%bs.obj: < id : string > ] (1* can be anything *1) *)
(*   -> string (1* state key *1) *)
(*   -> string Js.Promise.t = "sendStateEvent" *)
(*   [@@bs.send] *)

external on :
     client
  -> ([ `timeline of
           Matrixclient_event.matrix_event
        -> Matrixclient_room.t Js.Nullable.t
        -> bool (* toStartOfTimeLine *)
        -> bool (* removed *)
        -> data
        -> unit
        [@bs.as "Room.timeline"]
      | `room_accountdata of
           Matrixclient_event.matrix_event
        -> Matrixclient_room.t
        -> Matrixclient_event.matrix_event
        -> unit
        [@bs.as "Room.accountData"] ]
     [@bs.string] )
  -> event_emitter = "on"
[@@bs.send]

external off :
     client
  -> ([ `timeline of
           Matrixclient_event.matrix_event
        -> Matrixclient_room.t Js.Nullable.t
        -> bool
        -> bool
        -> data
        -> unit
        [@bs.as "Room.timeline"] ]
     [@bs.string] )
  -> event_emitter = "off"
[@@bs.send]

external once :
     client
  -> ([ `sync of
           string (* state *)
        -> string (* prevState *)
        -> string (* data *)
        -> unit
      | `logged_out of string -> unit [@bs.as "Session.logged_out"] ]
     [@bs.string] )
  -> event_emitter = "once"
[@@bs.send]

external create_client : < baseUrl: string > Js.t -> client = "createClient"
[@@bs.module "matrix-js-sdk"]

external create_client_params :
  < baseUrl: string ; userId: string ; accessToken: string > Js.t -> client
  = "createClient"
[@@bs.module "matrix-js-sdk"]

module type CustomStateEvent = sig
  type t
end

module MakeStateAccessors (S : CustomStateEvent) = struct
  type event = < state_key: string ; getContent: unit -> S.t [@bs.meth] > Js.t

  external get : RoomState.t -> string -> event array = "getStateEvents"
  [@@bs.send]

  external get_one : RoomState.t -> string -> string -> event Js.Nullable.t
    = "getStateEvents"
  [@@bs.send]

  let get_one_exn event type_ state_key =
    get_one event type_ state_key
    |> Js.Nullable.toOption |> Tablecloth.Option.unwrap_unsafe

  external send :
       client
    -> Matrixclient_common.room_id
    -> string (* event type *)
    -> S.t (* can be anything *)
    -> string (* state key *)
    -> string Js.Promise.t = "sendStateEvent"
  [@@bs.send]
end
