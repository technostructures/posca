[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module UniffiEnum =
  struct
    type nonrec t = [ `UniffiEnum ] intf
    type nonrec tags = [ `UniffiEnum ]
    type nonrec 'tags this = 'tags intf constraint 'tags = [> `UniffiEnum ]
    external make : (any, t) NewableVariadic.t0 = "UniffiEnum"[@@val ]
    external castFrom : 'tags this -> t = "%identity"
  end