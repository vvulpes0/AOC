module IntPairs =
  struct
    type t = int * int
      let compare (x0,y0) (x1,y1) =
        match Stdlib.compare x0 x1 with
          | 0 -> Stdlib.compare y0 y1
          | c -> c
  end
module IntPairsList =
  struct
    type t = (int * int) list
      let compare xs ys = List.compare Stdlib.compare xs ys
  end
module PairsMap = Map.Make(IntPairs)
module PairsSet = Set.Make(IntPairs)
module PairsListMap = Map.Make(IntPairsList)
module PQ = PrioQ.Make(IntPairsList)(Int);;

let chars string = string |> String.to_seq |> List.of_seq

let enumerate : type a. a list -> (int * a) list =
  fun (xs : a list) ->
    let[@tail_mod_cons] rec aux n = function
      | h :: t -> (n, h) :: (aux[@tail_call]) (n + 1) t
      | _ -> []
    in aux 0 xs

let neighbours (r, c) =
  [(r - 1, c); (r, c - 1); (r, c + 1); (r + 1, c)] |> PairsSet.of_list

let connections list =
  let xs = list |> PairsSet.of_list in
  List.map (fun p -> (p, PairsSet.inter (neighbours p) xs)) list
  |> PairsMap.of_list

let parse lines =
  let locations c list =
    List.filter (fun (_, x) -> x = c) list |> List.map fst
  in
  let finalize list =
    (List.map fst list |> connections, locations '@' list, locations 'S' list)
  in
  List.map (Fun.compose enumerate chars) lines
  |> enumerate
  |> List.concat_map (fun (r, xs) -> List.map (fun (c, x) -> ((r,c),x)) xs)
  |> List.filter (Fun.compose (( <> ) '#') snd)
  |> finalize

let get_distances graph targetlist =
  let rec aux delta graph closed_set open_set dists =
    if PairsSet.is_empty open_set then dists
    else
      let f x acc = PairsSet.union (PairsMap.find x graph) acc in
      let closed_prime = PairsSet.union closed_set open_set in
      let open_prime =
        PairsSet.diff (PairsSet.fold f open_set PairsSet.empty) closed_prime
      in
      let dists_prime =
        dists |> PairsSet.fold (fun p acc -> PairsMap.add p delta acc) open_set
      in
      (aux[@tail_call]) (delta + 1) graph closed_prime open_prime dists_prime
  in
  let initial_d =
    PairsMap.empty
    |> List.fold_right (fun p acc -> PairsMap.add p 0 acc) targetlist
  in aux 0 graph PairsSet.empty (PairsSet.of_list targetlist) initial_d

let count_of_region (distances, _, bots, _) =
  let go x = PairsMap.find x distances in
  bots |> List.map go |> List.fold_left ( + ) 0

let process (graph, bots, shelters) =
  (get_distances graph shelters, graph, bots, shelters)

let input =
  stdin
  |> In_channel.input_all
  |> String.split_all ~sep:"\n\n" ~drop:String.is_empty
  |> List.map (Fun.compose parse (String.split_on_char '\n'))
  |> List.map process

let part_a =
  input |> List.map count_of_region |> List.fold_left ( * ) 1

let max_distance shelter_distances element =
  element
  |> List.map (fun p -> PairsMap.find p shelter_distances)
  |> List.fold_left max 0

let rec search graph target heuristic distances pq =
  match PQ.split_next_opt pq with
    | None -> -1
    | Some (posns, rest) ->
      let dist = PairsListMap.find posns distances in
      if posns = target then dist
      else
        let add (dr, dc) (r, c) =
          let ns = PairsMap.find (r, c) graph in
          let p = (r + dr, c + dc) in
          if PairsSet.mem p ns then p
          else (r, c)
        in
        let rightq = List.map (add ( 0, 1)) posns in
        let upq    = List.map (add (-1, 0)) posns in
        let leftq  = List.map (add ( 0,-1)) posns in
        let downq  = List.map (add ( 1, 0)) posns in
        let closer ds q =
          match PairsListMap.find_opt q ds with
            | Some d -> dist + 1 < d
            | _ -> true
        in
        let augment q (ds, pqueue) =
          if closer ds q then
              ( PairsListMap.add q (dist + 1) ds
              , PQ.add q (dist + 1 + heuristic q) pqueue
              )
          else
            (ds, pqueue)
        in
        let (new_distances, new_pq) =
          (distances, rest)
          |> augment rightq
          |> augment upq
          |> augment leftq
          |> augment downq
        in
        (search[@tail_call]) graph target heuristic new_distances new_pq

let count_of_region_b (distances, graph, bots, shelters) =
  let distance = max_distance distances in
  let pq = PQ.(empty |> add bots (distance bots)) in
  search graph shelters distance (PairsListMap.singleton bots 0) pq

let part_b =
  input |> List.map count_of_region_b |> List.fold_left ( * ) 1

let () =
  print_int part_a;
  print_string "\t";
  print_int part_b;
  print_endline ""
