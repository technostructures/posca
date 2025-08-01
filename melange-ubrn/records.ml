[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
external uniffiCreateRecord :
  (unit -> 'D) ->
    ('T Partial.t, ('T, any) Omit.t Required.t) Intersection.t2 -> 'T =
    "uniffiCreateRecord"[@@val ]
