module type OrderedType = sig
  type t
  val compare : t -> t -> int;;
end;;

module type S = sig
  type key;;
  type priority;;
  type t;;
  val empty : t;;
  val add : key -> priority -> t -> t;;
  val next_opt : t -> key option;;
  val remove : key -> t -> t;;
  val split_next_opt : t -> (key * t) option;;
end;;

module Make (Key : OrderedType) (Priority : OrderedType) : S
  with type key = Key.t and type priority = Priority.t = struct
  type key = Key.t;;
  type priority = Priority.t;;
  module KeyMap = Map.Make(Key);;
  module PriorityMap = Map.Make(Priority);;
  type t = key list PriorityMap.t * priority KeyMap.t;;

  let empty = (PriorityMap.empty, KeyMap.empty);;

  let remove k (p2ks, k2p) =
    let aux xs = match List.filter (( <> ) k) xs with
      | [] -> None
      | ys -> Some ys
    in match KeyMap.find_opt k k2p with
      | Some p ->
        ( PriorityMap.update p (fun x -> Option.map aux x |> Option.join) p2ks
        , KeyMap.remove k k2p
        )
      | _ -> (p2ks, k2p);;

  let add k p (p2ks, k2p) =
    let install = function
      | Some list -> Some (k :: list)
      | None -> Some [k]
    in
    let removed = fst @@ remove k (p2ks, k2p) in
    (PriorityMap.update p install removed, KeyMap.add k p k2p);;

  let next_opt (p2ks, k2p) =
    match PriorityMap.min_binding_opt p2ks with
      | Some (_, h :: _) -> Some h
      | _ -> None;;

  let split_next_opt (p2ks, k2p) =
    match PriorityMap.min_binding_opt p2ks with
      | Some (p, [h]) ->
        Some (h, (PriorityMap.remove p p2ks, KeyMap.remove h k2p))
      | Some (p, h :: t) ->
        Some (h, (PriorityMap.add p t p2ks, KeyMap.remove h k2p))
      | _ -> None
end
