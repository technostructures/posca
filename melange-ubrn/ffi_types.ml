[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module UniffiByteArray = struct type nonrec t = Js.uint8Array end
module RustBuffer =
  struct
    type nonrec t = [ `RustBuffer ] intf
    type nonrec tags = [ `RustBuffer ]
    type nonrec 'tags this = 'tags intf constraint 'tags = [> `RustBuffer ]
    external get_readOffset : 'tags this -> any = "readOffset"[@@get ]
    external set_readOffset : 'tags this -> any -> unit = "readOffset"
    [@@set ]
    external get_writeOffset : 'tags this -> any = "writeOffset"[@@get ]
    external set_writeOffset : 'tags this -> any -> unit = "writeOffset"
    [@@set ]
    external get_capacity : 'tags this -> any = "capacity"[@@get ]
    external set_capacity : 'tags this -> any -> unit = "capacity"[@@set ]
    external get_arrayBuffer : 'tags this -> Js.arrayBuffer = "arrayBuffer"
    [@@get ]
    external set_arrayBuffer :
      'tags this -> Js.arrayBuffer -> unit = "arrayBuffer"[@@set ]
    external make : unit -> t = "RustBuffer"[@@new ]
    external withCapacity : float -> t = "withCapacity"[@@scope "RustBuffer"]
    [@@val ]
    external empty : unit -> t = "empty"[@@scope "RustBuffer"][@@val ]
    external fromArrayBuffer : Js.arrayBuffer -> t = "fromArrayBuffer"
    [@@scope "RustBuffer"][@@val ]
    external fromByteArray : UniffiByteArray.t -> t = "fromByteArray"
    [@@scope "RustBuffer"][@@val ]
    external get_length : 'tags this -> float = "length"[@@get ]
    external get_byteArray : 'tags this -> UniffiByteArray.t = "byteArray"
    [@@get ]
    external readArrayBuffer :
      'tags this -> numBytes:((float)[@ns.namedArgLoc ]) -> Js.arrayBuffer
        = "readArrayBuffer"[@@send ]
    external readByteArray :
      'tags this -> numBytes:((float)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "readByteArray"[@@send ]
    external writeArrayBuffer :
      'tags this -> buffer:((Js.arrayBuffer)[@ns.namedArgLoc ]) -> unit =
        "writeArrayBuffer"[@@send ]
    external writeByteArray :
      'tags this -> src:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> unit =
        "writeByteArray"[@@send ]
    external readWithView :
      'tags this ->
        numBytes:((float)[@ns.namedArgLoc ]) ->
          reader:((Js.arrayBuffer -> 'T)[@ns.namedArgLoc ]) -> 'T =
        "readWithView"[@@send ]
    external writeWithView :
      'tags this ->
        numBytes:((float)[@ns.namedArgLoc ]) ->
          writer:((Js.arrayBuffer -> unit)[@ns.namedArgLoc ]) -> unit =
        "writeWithView"[@@send ]
    external checkOverflow :
      'tags this ->
        start:((float)[@ns.namedArgLoc ]) ->
          numBytes:((float)[@ns.namedArgLoc ]) -> float = "checkOverflow"
    [@@send ]
    external castFrom : 'tags this -> t = "%identity"
  end
