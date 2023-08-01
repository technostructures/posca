type tag

type re_emitter

type account_data

type room_summary =
  < info: < title: string > Js.t ; roomId: Common.room_id > Js.t

type timeline = Event.matrix_event array

type event_timeline = < getEvents: unit -> timeline [@bs.meth] > Js.t

type t =
  < accountData: account_data
  ; getAccountData: string -> string Js.Dict.t [@bs.meth]
  ; getType: unit -> string Js.Undefined.t [@bs.meth]
  ; currentState: Room_state.t
  ; myUserId: Common.user_id
  ; name: string
  ; oldState: Room_state.t
  ; reEmitter: re_emitter
  ; roomId: Common.room_id
  ; storageToken: string Js.Undefined.t
  ; summary: room_summary
  ; tags: tag Js.Dict.t
  ; timeline: timeline
  ; getLiveTimeline: unit -> event_timeline [@bs.meth]
  ; getCanonicalAlias: unit -> Common.room_alias Js.Nullable.t [@bs.meth]
  ; getAltAliases: unit -> Common.room_alias array [@bs.meth] >
  Js.t
