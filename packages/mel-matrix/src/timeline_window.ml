type t =
  < getEvents: unit -> Models.matrix_event array [@bs.meth]
  ; load: string Js.Undefined.t -> unit Js.Promise.t [@bs.meth]
  ; paginate: string -> int -> bool Js.Promise.t [@bs.meth]
  ; timelineSet: Models.event_timeline_set >
  Js.t

external create : Client.client -> Models.event_timeline_set -> t
  = "TimelineWindow"
[@@bs.new] [@@bs.module "matrix-js-sdk"]
