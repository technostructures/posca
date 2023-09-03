type t =
  < getRelations: unit -> Event.matrix_event [@bs.meth]
  ; getSortedAnnotationsByKey: unit -> (string * Event.matrix_event Set.t) array
        [@bs.meth] >
  Js.t
