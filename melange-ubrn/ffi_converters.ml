[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module UniffiByteArray = Ffi_types.UniffiByteArray
module RustBuffer = Ffi_types.RustBuffer
module StringConverter =
  struct
    module AnonymousInterface0 =
      struct
        type nonrec t
        external stringToBytes :
          t -> s:((string)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
            "stringToBytes"[@@send ]
        external bytesToString :
          t -> ab:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> string =
            "bytesToString"[@@send ]
        external stringByteLength :
          t -> s:((string)[@ns.namedArgLoc ]) -> float = "stringByteLength"
        [@@send ]
        external make :
          stringToBytes:((string -> UniffiByteArray.t)[@ns.namedArgLoc ]) ->
            bytesToString:((UniffiByteArray.t -> string)[@ns.namedArgLoc ])
              -> stringByteLength:((string -> float)[@ns.namedArgLoc ]) -> t
            = ""[@@obj ]
      end
    type nonrec t = AnonymousInterface0.t
  end
module NumberType =
  struct
    type nonrec t = [ `Number of float  | `Bigint of Js.bigint ] Primitive.t
  end
module UniffiTimestamp = struct type nonrec t = Js.Date.t end
module FfiConverterTimestamp =
  struct
    external read : RustBuffer.t -> UniffiTimestamp.t = "read"[@@scope
                                                                "FfiConverterTimestamp"]
    [@@val ]
    external write :
      value:((UniffiTimestamp.t)[@ns.namedArgLoc ]) ->
        into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@scope
                                                                   "FfiConverterTimestamp"]
    [@@val ]
    external allocationSize : UniffiTimestamp.t -> float = "allocationSize"
    [@@scope "FfiConverterTimestamp"][@@val ]
    external lift : UniffiByteArray.t -> Js.Date.t = "lift"[@@scope
                                                          "FfiConverterTimestamp"]
    [@@val ]
    external lower : Js.Date.t -> UniffiByteArray.t = "lower"[@@scope
                                                            "FfiConverterTimestamp"]
    [@@val ]
  end
module FfiConverter =
  struct
    type nonrec ('FfiType, 'TsType) t =
      [ `FfiConverter of ('FfiType * 'TsType) ] intf
    type nonrec ('FfiType, 'TsType) tags =
      [ `FfiConverter of ('FfiType * 'TsType) ]
    type nonrec ('tags, 'FfiType, 'TsType) this =
      'tags intf constraint 'tags =
                  [> `FfiConverter of ('FfiType * 'TsType) ]
    external lift :
      ('tags, 'FfiType, 'TsType) this ->
        value:(('FfiType)[@ns.namedArgLoc ]) -> 'TsType = "lift"[@@send ]
    external lower :
      ('tags, 'FfiType, 'TsType) this ->
        value:(('TsType)[@ns.namedArgLoc ]) -> 'FfiType = "lower"[@@send ]
    external read :
      ('tags, 'FfiType, 'TsType) this ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'TsType = "read"[@@send ]
    external write :
      ('tags, 'FfiType, 'TsType) this ->
        value:(('TsType)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'FfiType, 'TsType) this ->
        value:(('TsType)[@ns.namedArgLoc ]) -> float = "allocationSize"
    [@@send ]
    external castFrom :
      ('tags, 'FfiType, 'TsType) this -> ('FfiType, 'TsType) t = "%identity"
  end
module AbstractFfiConverterByteArray =
  struct
    type nonrec 'TsType t =
      [ `AbstractFfiConverterByteArray of 'TsType 
      | `FfiConverter of (UniffiByteArray.t * 'TsType) ] intf
    type nonrec 'TsType tags =
      [ `AbstractFfiConverterByteArray of 'TsType 
      | `FfiConverter of (UniffiByteArray.t * 'TsType) ]
    type nonrec ('tags, 'TsType) this =
      'tags intf constraint 'tags =
                  [> `AbstractFfiConverterByteArray of 'TsType ]
    external make : unit -> 'TsType t = "AbstractFfiConverterByteArray"
    [@@new ]
    external lift :
      ('tags, 'TsType) this ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> 'TsType = "lift"
    [@@send ]
    external lower :
      ('tags, 'TsType) this ->
        value:(('TsType)[@ns.namedArgLoc ]) -> UniffiByteArray.t = "lower"
    [@@send ]
    external read :
      ('tags, 'TsType) this ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'TsType = "read"[@@send ]
    external write :
      ('tags, 'TsType) this ->
        value:(('TsType)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'TsType) this -> value:(('TsType)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external castFrom : ('tags, 'TsType) this -> 'TsType t = "%identity"
    external asFfiConverter :
      'TsType t -> (UniffiByteArray.t, 'TsType) FfiConverter.t = "%identity"
  end
module FfiConverterOptional =
  struct
    type nonrec 'Item t =
      [ `AbstractFfiConverterByteArray of 'Item option 
      | `FfiConverter of (UniffiByteArray.t * 'Item option) 
      | `FfiConverterOptional of 'Item ] intf
    type nonrec 'Item tags =
      [ `AbstractFfiConverterByteArray of 'Item option 
      | `FfiConverter of (UniffiByteArray.t * 'Item option) 
      | `FfiConverterOptional of 'Item ]
    type nonrec ('tags, 'Item) this =
      'tags intf constraint 'tags = [> `FfiConverterOptional of 'Item ]
    external get_itemConverter : ('tags, 'Item) this -> any = "itemConverter"
    [@@get ]
    external set_itemConverter :
      ('tags, 'Item) this -> any -> unit = "itemConverter"[@@set ]
    external get_flagConverter : any = "flagConverter"[@@scope
                                                        "FfiConverterOptional"]
    [@@val ]
    external make :
      (any, 'Item) FfiConverter.t -> 'Item t = "FfiConverterOptional"
    [@@new ]
    external read :
      ('tags, 'Item) this ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'Item option = "read"
    [@@send ][@@return nullable]
    external write :
      ('tags, 'Item) this ->
        value:(('Item option)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'Item) this ->
        value:(('Item option)[@ns.namedArgLoc ]) -> float = "allocationSize"
    [@@send ]
    external castFrom : ('tags, 'Item) this -> 'Item t = "%identity"
    external asAbstractFfiConverterByteArray :
      'Item t -> 'Item option AbstractFfiConverterByteArray.t = "%identity"
  end
module FfiConverterPrimitive =
  struct
    type nonrec 'T t =
      [ `FfiConverter of ('T * 'T)  | `FfiConverterPrimitive of 'T ] intf
    type nonrec 'T tags =
      [ `FfiConverter of ('T * 'T)  | `FfiConverterPrimitive of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `FfiConverterPrimitive of 'T ]
    external make : unit -> 'T t = "FfiConverterPrimitive"[@@new ]
    external lift :
      ('tags, 'T) this -> value:(('T)[@ns.namedArgLoc ]) -> 'T = "lift"
    [@@send ]
    external lower :
      ('tags, 'T) this -> value:(('T)[@ns.namedArgLoc ]) -> 'T = "lower"
    [@@send ]
    external read :
      ('tags, 'T) this -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'T =
        "read"[@@send ]
    external write :
      ('tags, 'T) this ->
        value:(('T)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'T) this -> value:(('T)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
    external asFfiConverter : 'T t -> ('T, 'T) FfiConverter.t = "%identity"
  end
module FfiConverterNumber =
  struct
    type nonrec 'T t =
      [ `FfiConverter of ('T * 'T)  | `FfiConverterNumber of 'T 
      | `FfiConverterPrimitive of 'T ] intf
    type nonrec 'T tags =
      [ `FfiConverter of ('T * 'T)  | `FfiConverterNumber of 'T 
      | `FfiConverterPrimitive of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `FfiConverterNumber of 'T ]
    external reader :
      ('tags, 'T) this -> view:((Js.arrayBuffer)[@ns.namedArgLoc ]) -> 'T =
        "reader"[@@send ]
    external writer :
      ('tags, 'T) this ->
        view:((Js.arrayBuffer)[@ns.namedArgLoc ]) ->
          value:(('T)[@ns.namedArgLoc ]) -> unit = "writer"[@@send ]
    external get_byteSize : ('tags, 'T) this -> float = "byteSize"[@@get ]
    external set_byteSize : ('tags, 'T) this -> float -> unit = "byteSize"
    [@@set ]
    external make :
      reader:((Js.arrayBuffer -> 'T)[@ns.namedArgLoc ]) ->
        writer:((view:((Js.arrayBuffer)[@ns.namedArgLoc ]) ->
                   value:(('T)[@ns.namedArgLoc ]) -> unit)[@ns.namedArgLoc ])
          -> byteSize:((float)[@ns.namedArgLoc ]) -> 'T t =
        "FfiConverterNumber"[@@new ]
    external read :
      ('tags, 'T) this -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'T =
        "read"[@@send ]
    external write :
      ('tags, 'T) this ->
        value:(('T)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'T) this -> value:(('T)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
    external asFfiConverterPrimitive :
      'T t -> 'T FfiConverterPrimitive.t = "%identity"
  end
module FfiConverterMap =
  struct
    type nonrec ('K, 'V) t =
      [ `AbstractFfiConverterByteArray of ('K, 'V) Js.Map.t 
      | `FfiConverter of (UniffiByteArray.t * ('K, 'V) Js.Map.t) 
      | `FfiConverterMap of ('K * 'V) ] intf
    type nonrec ('K, 'V) tags =
      [ `AbstractFfiConverterByteArray of ('K, 'V) Js.Map.t 
      | `FfiConverter of (UniffiByteArray.t * ('K, 'V) Js.Map.t) 
      | `FfiConverterMap of ('K * 'V) ]
    type nonrec ('tags, 'K, 'V) this =
      'tags intf constraint 'tags = [> `FfiConverterMap of ('K * 'V) ]
    external get_keyConverter : ('tags, 'K, 'V) this -> any = "keyConverter"
    [@@get ]
    external set_keyConverter :
      ('tags, 'K, 'V) this -> any -> unit = "keyConverter"[@@set ]
    external get_valueConverter :
      ('tags, 'K, 'V) this -> any = "valueConverter"[@@get ]
    external set_valueConverter :
      ('tags, 'K, 'V) this -> any -> unit = "valueConverter"[@@set ]
    external get_sizeConverter : any = "sizeConverter"[@@scope
                                                        "FfiConverterMap"]
    [@@val ]
    external make :
      keyConverter:(((any, 'K) FfiConverter.t)[@ns.namedArgLoc ]) ->
        valueConverter:(((any, 'V) FfiConverter.t)[@ns.namedArgLoc ]) ->
          ('K, 'V) t = "FfiConverterMap"[@@new ]
    external read :
      ('tags, 'K, 'V) this ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> ('K, 'V) Js.Map.t = "read"
    [@@send ]
    external write :
      ('tags, 'K, 'V) this ->
        map:((('K, 'V) Js.Map.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'K, 'V) this ->
        map:((('K, 'V) Js.Map.t)[@ns.namedArgLoc ]) -> float = "allocationSize"
    [@@send ]
    external castFrom : ('tags, 'K, 'V) this -> ('K, 'V) t = "%identity"
    external asAbstractFfiConverterByteArray :
      ('K, 'V) t -> ('K, 'V) Js.Map.t AbstractFfiConverterByteArray.t =
        "%identity"
  end
module UniffiDuration = struct type nonrec t = float end
module FfiConverterDuration =
  struct
    external read : RustBuffer.t -> UniffiDuration.t = "read"[@@scope
                                                               "FfiConverterDuration"]
    [@@val ]
    external write :
      value:((UniffiDuration.t)[@ns.namedArgLoc ]) ->
        into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@scope
                                                                   "FfiConverterDuration"]
    [@@val ]
    external allocationSize : UniffiDuration.t -> float = "allocationSize"
    [@@scope "FfiConverterDuration"][@@val ]
    external lift : UniffiByteArray.t -> float = "lift"[@@scope
                                                         "FfiConverterDuration"]
    [@@val ]
    external lower : float -> UniffiByteArray.t = "lower"[@@scope
                                                           "FfiConverterDuration"]
    [@@val ]
  end
module FfiConverterBool =
  struct
    external lift : float -> bool = "lift"[@@scope "FfiConverterBool"]
    [@@val ]
    external lower : bool -> float = "lower"[@@scope "FfiConverterBool"]
    [@@val ]
    external read : RustBuffer.t -> bool = "read"[@@scope "FfiConverterBool"]
    [@@val ]
    external write :
      value:((bool)[@ns.namedArgLoc ]) ->
        into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@scope
                                                                   "FfiConverterBool"]
    [@@val ]
    external allocationSize : bool -> float = "allocationSize"[@@scope
                                                                "FfiConverterBool"]
    [@@val ]
  end
module FfiConverterArrayBuffer =
  struct
    external read : RustBuffer.t -> Js.arrayBuffer = "read"[@@scope
                                                            "FfiConverterArrayBuffer"]
    [@@val ]
    external write :
      value:((Js.arrayBuffer)[@ns.namedArgLoc ]) ->
        into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@scope
                                                                   "FfiConverterArrayBuffer"]
    [@@val ]
    external allocationSize : Js.arrayBuffer -> float = "allocationSize"
    [@@scope "FfiConverterArrayBuffer"][@@val ]
    external lift : UniffiByteArray.t -> Js.arrayBuffer = "lift"[@@scope
                                                                 "FfiConverterArrayBuffer"]
    [@@val ]
    external lower : Js.arrayBuffer -> UniffiByteArray.t = "lower"[@@scope
                                                                   "FfiConverterArrayBuffer"]
    [@@val ]
  end
module FfiConverterArray =
  struct
    type nonrec 'Item t =
      [ `AbstractFfiConverterByteArray of 'Item array 
      | `FfiConverter of (UniffiByteArray.t * 'Item array) 
      | `FfiConverterArray of 'Item ] intf
    type nonrec 'Item tags =
      [ `AbstractFfiConverterByteArray of 'Item array 
      | `FfiConverter of (UniffiByteArray.t * 'Item array) 
      | `FfiConverterArray of 'Item ]
    type nonrec ('tags, 'Item) this =
      'tags intf constraint 'tags = [> `FfiConverterArray of 'Item ]
    external get_itemConverter : ('tags, 'Item) this -> any = "itemConverter"
    [@@get ]
    external set_itemConverter :
      ('tags, 'Item) this -> any -> unit = "itemConverter"[@@set ]
    external get_sizeConverter : any = "sizeConverter"[@@scope
                                                        "FfiConverterArray"]
    [@@val ]
    external make :
      (any, 'Item) FfiConverter.t -> 'Item t = "FfiConverterArray"[@@new ]
    external read :
      ('tags, 'Item) this ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'Item array = "read"
    [@@send ]
    external write :
      ('tags, 'Item) this ->
        array:(('Item array)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'Item) this -> array:(('Item array)[@ns.namedArgLoc ]) -> float
        = "allocationSize"[@@send ]
    external castFrom : ('tags, 'Item) this -> 'Item t = "%identity"
    external asAbstractFfiConverterByteArray :
      'Item t -> 'Item array AbstractFfiConverterByteArray.t = "%identity"
  end
external ffiConverterInt8 : float FfiConverterNumber.t = "FfiConverterInt8"
[@@val ]
external ffiConverterInt16 : float FfiConverterNumber.t = "FfiConverterInt16"
[@@val ]
external ffiConverterInt32 : float FfiConverterNumber.t = "FfiConverterInt32"
[@@val ]
external ffiConverterInt64 :
  Js.bigint FfiConverterNumber.t = "FfiConverterInt64"[@@val ]
external ffiConverterFloat32 :
  float FfiConverterNumber.t = "FfiConverterFloat32"[@@val ]
external ffiConverterFloat64 :
  float FfiConverterNumber.t = "FfiConverterFloat64"[@@val ]
external ffiConverterUInt8 : float FfiConverterNumber.t = "FfiConverterUInt8"
[@@val ]
external ffiConverterUInt16 :
  float FfiConverterNumber.t = "FfiConverterUInt16"[@@val ]
external ffiConverterUInt32 :
  float FfiConverterNumber.t = "FfiConverterUInt32"[@@val ]
external ffiConverterUInt64 :
  Js.bigint FfiConverterNumber.t = "FfiConverterUInt64"[@@val ]
external uniffiCreateFfiConverterString :
  StringConverter.t -> (UniffiByteArray.t, string) FfiConverter.t =
    "uniffiCreateFfiConverterString"[@@val ]
