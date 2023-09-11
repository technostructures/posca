(* type event_content = < body: string ; msgtype: string > Js.t *)
type event_content = string Js.Dict.t

type event =
  < content: event_content
  ; event_id: Common.event_id
  ; origin_server_ts: float
  ; room_id: Common.room_id
  ; sender: Common.user_id >
  Js.t

type dict_event = {content: string Js.Dict.t; state_key: string; type': string}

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
  ; isRelation: unit -> bool [@bs.meth]
  ; getReplyEventId: unit -> Common.event_id [@bs.meth]
  ; getRelation: unit -> Event_relation.event_relation Js.Nullable.t [@bs.meth]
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
