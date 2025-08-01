[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module UniffiHandle = struct type nonrec t = Js.bigint end
module UniffiHandleMap =
  struct
    type nonrec 'T t = [ `UniffiHandleMap of 'T ] intf
    type nonrec 'T tags = [ `UniffiHandleMap of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `UniffiHandleMap of 'T ]
    external make : unit -> 'T t = "UniffiHandleMap"[@@new ]
    external get_map : ('tags, 'T) this -> any = "map"[@@get ]
    external set_map : ('tags, 'T) this -> any -> unit = "map"[@@set ]
    external get_currentHandle : ('tags, 'T) this -> any = "currentHandle"
    [@@get ]
    external set_currentHandle :
      ('tags, 'T) this -> any -> unit = "currentHandle"[@@set ]
    external insert :
      ('tags, 'T) this -> value:(('T)[@ns.namedArgLoc ]) -> UniffiHandle.t =
        "insert"[@@send ]
    external get :
      ('tags, 'T) this -> handle:((UniffiHandle.t)[@ns.namedArgLoc ]) -> 'T =
        "get"[@@send ]
    external remove :
      ('tags, 'T) this ->
        handle:((UniffiHandle.t)[@ns.namedArgLoc ]) -> 'T option = "remove"
    [@@send ][@@return nullable]
    external has :
      ('tags, 'T) this -> handle:((UniffiHandle.t)[@ns.namedArgLoc ]) -> bool
        = "has"[@@send ]
    external get_size : ('tags, 'T) this -> float = "size"[@@get ]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
  end
external defaultUniffiHandle : Js.bigint = "defaultUniffiHandle"[@@val ]
