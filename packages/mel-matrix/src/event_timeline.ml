type t =
  < getEvents: unit -> Event.matrix_event array [@bs.meth]
  ; getState:
         (* [`forwards [@bs.as "f"] | `backwards [@bs.as "b"]] *)
         string
      -> Room_state.t Js.Undefined.t
        [@bs.meth] >
  Js.t
