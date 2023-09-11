type tag

type re_emitter

type account_data

type room_summary =
  < info: < title: string > Js.t ; roomId: Common.room_id > Js.t

type t =
  < accountData: account_data
  ; getAccountData: string -> string Js.Dict.t [@bs.meth]
  ; getType: unit -> string Js.Undefined.t [@bs.meth]
  ; currentState: Room_state.t
  ; myUserId: Common.user_id
  ; name: string
  ; relations: Relations_container.t
  ; oldState: Room_state.t
  ; reEmitter: re_emitter
  ; roomId: Common.room_id
  ; storageToken: string Js.Undefined.t
  ; summary: room_summary
  ; tags: tag Js.Dict.t
  ; maySendMessage: unit -> bool [@bs.meth]
  ; timeline: Event.matrix_event array
  ; getUnfilteredTimelineSet: unit -> Event_timeline_set.t [@bs.meth]
  ; getLiveTimeline: unit -> Event_timeline.t [@bs.meth]
  ; findEventById: Common.event_id -> Event.matrix_event Js.Undefined.t
        [@bs.meth]
  ; getAvatarUrl: string -> int -> int -> string -> string Js.Nullable.t
        [@bs.meth]
        (* getAvatarUrl(baseUrl, width, height, resizeMethod, allowDefault?, allowDirectLinks): null | string *)
  ; getCanonicalAlias: unit -> Common.room_alias Js.Nullable.t [@bs.meth]
  ; getAltAliases: unit -> Common.room_alias array [@bs.meth] >
  Js.t
