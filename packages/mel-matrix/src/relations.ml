type t =
  < getRelations: unit -> Event.matrix_event [@bs.meth]
  ; getSortedAnnotationsByKey: unit -> (string * Set.t) array [@bs.meth] >
  Js.t
