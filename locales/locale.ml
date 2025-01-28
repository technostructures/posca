let lc = ref "en"

let get = lc

let set new_lc = lc := new_lc

let available = [|("en", "English"); ("fr", {js|Français|js})|]
