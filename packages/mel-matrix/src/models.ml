(* type event_content = < body: string ; msgtype: string > Js.t *)
type event_content = string Js.Dict.t

type dict_event =
  {content: string Js.Dict.t; state_key: string; type': string [@bs.as "type"]}

type tag

type re_emitter

type account_data

type room_summary =
  < info: < title: string > Js.t ; roomId: Common.room_id > Js.t

type matrix_event =
  < error:
      string Js.Nullable.t
      (* ; event : event *)
      (* should not be used *)
  ; forwardLooking: bool
  ; sender: Room_member.t
  ; status: string Js.Nullable.t
  ; target: string Js.Nullable.t
  ; replyEventId: string Js.Undefined.t
  ; isRedaction: unit -> bool [@bs.meth]
  ; isRelation: string Js.Undefined.t -> unit -> bool [@bs.meth]
  ; getReplyEventId: unit -> Common.event_id [@bs.meth]
  ; getRelation: unit -> Event_relation.event_relation Js.Nullable.t [@bs.meth]
  ; getThread: unit -> thread Js.Undefined.t [@bs.meth]
  ; getId: unit -> Common.event_id [@bs.meth]
  ; getSender: unit -> Common.user_id [@bs.meth]
  ; getType: unit -> string [@bs.meth]
  ; getWireType: unit -> string [@bs.meth]
  ; getRoomId: unit -> Common.room_id [@bs.meth]
  ; getTs: unit -> int [@bs.meth]
  ; getDate: unit -> Js.Date.t [@bs.meth]
  ; getOriginalContent: unit -> event_content [@bs.meth]
  ; getContent: unit -> event_content [@bs.meth]
  ; getWireContent: unit -> event_content [@bs.meth]
  ; getPrevContent: unit -> event_content [@bs.meth]
  ; getAge: unit -> int [@bs.meth]
  ; getLocalAge: unit -> int [@bs.meth]
  ; getStateKey: unit -> string Js.Undefined.t [@bs.meth]
  ; isState: unit -> bool [@bs.meth] >
  Js.t

and thread =
  < (* lastReply: (Event.event -> bool) -> Event.event Js.Undefined.t [@bs.meth] *)
  id: string
  ; getUnfilteredTimelineSet: unit -> event_timeline_set [@bs.meth]
  ; liveTimeline: event_timeline >
  Js.t

and event_timeline =
  < getEvents: unit -> matrix_event array [@bs.meth]
  ; getState:
         (* [`forwards [@bs.as "f"] | `backwards [@bs.as "b"]] *)
         string
      -> room_state Js.Undefined.t
        [@bs.meth] >
  Js.t

and event_timeline_set =
  < thread: thread Js.Undefined.t
  ; getLiveTimeline: unit -> event_timeline [@bs.meth] >
  Js.t

and room =
  < accountData: account_data
  ; getAccountData: string -> matrix_event Js.Undefined.t [@bs.meth]
  ; getType: unit -> string Js.Undefined.t [@bs.meth]
  ; currentState: room_state
  ; myUserId: Common.user_id
  ; name: string
  ; relations: relations_container
  ; createThreadsTimelineSets: unit -> unit Js.Promise.t [@bs.meth]
  ; fetchRoomThreads: unit -> unit Js.Promise.t
        [@bs.meth]
        (* ; processThreadedEvents: matrix_event array -> unit [@bs.meth] *)
  ; createThread: string -> matrix_event -> matrix_event array -> thread
        [@bs.meth]
  ; oldState: room_state
  ; reEmitter: re_emitter
  ; roomId: Common.room_id
  ; storageToken: string Js.Undefined.t
  ; summary: room_summary
  ; tags: tag Js.Dict.t
  ; maySendMessage: unit -> bool [@bs.meth]
  ; timeline: matrix_event array
  ; getUnfilteredTimelineSet: unit -> event_timeline_set [@bs.meth]
  ; getLiveTimeline: unit -> event_timeline [@bs.meth]
  ; findEventById: Common.event_id -> matrix_event Js.Undefined.t [@bs.meth]
  ; getAvatarUrl: string -> int -> int -> string -> string Js.Nullable.t
        [@bs.meth]
        (* getAvatarUrl(baseUrl, width, height, resizeMethod, allowDefault?, allowDirectLinks): null | string *)
  ; getCanonicalAlias: unit -> Common.room_alias Js.Nullable.t [@bs.meth]
  ; getAltAliases: unit -> Common.room_alias array [@bs.meth]
  ; loadMembersIfNeeded: unit -> unit [@bs.meth] >
  Js.t

and relations =
  < getRelations: unit -> matrix_event [@bs.meth]
  ; getSortedAnnotationsByKey: unit -> (string * matrix_event Set.t) array
        [@bs.meth] >
  Js.t

and relations_container =
  < getChildEventsForEvent:
      string -> string -> string -> relations Js.Undefined.t
        [@bs.meth] >
  Js.t

and room_state =
  < getStateEvents: string -> matrix_event array [@bs.meth] > Js.t
