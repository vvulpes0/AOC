module IntPairs =
  struct
    type t = int * int
      let compare (x0,y0) (x1,y1) =
        match Stdlib.compare x0 x1 with
          | 0 -> Stdlib.compare y0 y1
          | c -> c
  end
module PairsMap = Map.Make(IntPairs)
module PairsSet = Set.Make(IntPairs)

let parse lines =
  let parse_char (row, col, m, s) = function
    | '.' -> (row, col + 1, m, PairsSet.add (row, col) s)
    | '#' -> (row, col + 1, m, s)
    |  c  -> (row, col + 1, PairsMap.add (row, col) c m, s)
  in
  let parse_line (row, m, s) str =
    let (_, _, m2, s2) =
      str
      |> String.to_seq
      |> Seq.fold_left parse_char (row, 0, m, s)
    in (row + 1, m2, s2)
  in
  let (_, m, s) =
    List.fold_left parse_line (0, PairsMap.empty, PairsSet.empty) lines
  in (m, s)

let points_up = function
  | Some c -> c |> String.index_opt "|JL" |> Option.is_some
  | _ -> false
let points_down = function
  | Some c -> c |> String.index_opt "|F7" |> Option.is_some
  | _ -> false
let points_left = function
  | Some c -> c |> String.index_opt "-J7" |> Option.is_some
  | _ -> false
let points_right = function
  | Some c -> c |> String.index_opt "-FL" |> Option.is_some
  | _ -> false
let points_not_up = function
  | Some c -> c |> String.index_opt "-F7" |> Option.is_some
  | _ -> true
let points_not_down = function
  | Some c -> c |> String.index_opt "-JL" |> Option.is_some
  | _ -> true
let points_not_left = function
  | Some c -> c |> String.index_opt "|FL" |> Option.is_some
  | _ -> true
let points_not_right = function
  | Some c -> c |> String.index_opt "|J7" |> Option.is_some
  | _ -> true

let up    (r, c) = (r - 1, c)
let down  (r, c) = (r + 1, c)
let left  (r, c) = (r, c - 1)
let right (r, c) = (r, c + 1)

let neighbours p = function
  | '|' -> [down p; up    p]
  | '-' -> [left p; right p]
  | 'F' -> [down p; right p]
  | 'J' -> [left p; up    p]
  | 'L' -> [up   p; right p]
  | '7' -> [left p; down  p]
  | '.' -> [up   p; down  p; left p; right p]
  | _   -> []

let update m s =
  let the direction p point =
    let neighbour = direction point in
    if PairsSet.mem neighbour s then false
    else p (PairsMap.find_opt neighbour m)
  in
  let (&&) p q = fun x -> p x && q x in
  let (||) p q = fun x -> p x || q x in
  let should_bar =
    (the up points_down && the down points_up)
    || (the left points_not_right && the right points_not_left)
  in
  let should_minus =
    (the left points_right && the right points_left)
    || (the up points_not_down && the down points_not_up)
  in
  let should_F =
    (the right points_left && the down points_up)
    || (the left points_not_right && the up points_not_down)
  in
  let should_J =
    (the left points_right && the up points_down)
    || (the right points_not_left && the down points_not_up)
  in
  let should_L =
    (the right points_left && the up points_down)
    || (the left points_not_right && the down points_not_up)
  in
  let should_7 =
    (the left points_right && the down points_up)
    || (the right points_not_left && the up points_not_down)
  in
  let (need_bar,   s2) = PairsSet.partition should_bar   s  in
  let (need_minus, s3) = PairsSet.partition should_minus s2 in
  let (need_F,     s4) = PairsSet.partition should_F     s3 in
  let (need_J,     s5) = PairsSet.partition should_J     s4 in
  let (need_L,     s6) = PairsSet.partition should_L     s5 in
  let (need_7,     s7) = PairsSet.partition should_7     s6 in
  let augment set char map =
    PairsSet.fold (fun x m -> PairsMap.add x char m) set map
  in
  ( m
    |> augment need_bar   '|'
    |> augment need_minus '-'
    |> augment need_F     'F'
    |> augment need_J     'J'
    |> augment need_L     'L'
    |> augment need_7     '7'
  , s7
  )

let input = stdin |> In_channel.input_lines |> parse

let rec fixpoint_update m s =
  let next = update m s in
  if PairsSet.cardinal s = PairsSet.cardinal (snd next) then next
  else (fixpoint_update[@tail_call]) (fst next) (snd next)

let cost (r, c) x =
  let base = function
    | '|' -> 2
    | '-' -> 3
    | 'F' -> 5
    | '7' -> 7
    | 'L' -> 11
    | 'J' -> 13
    | _   -> 0
  in base x * (1 + r + 1000*c)

let partial = fixpoint_update (fst input) (snd input)

let part_a =
  fst partial
  |> PairsMap.mapi cost
  |> (fun m -> PairsMap.fold (fun _ -> ( + )) m 0)

let rec repr m p =
  match PairsMap.find_opt p m with
    | Some q -> if p = q then p else (repr[@tail_call]) m q
    | _ -> p

let join p q m =
  let augment point map =
    match PairsMap.find_opt point map with
      | None -> PairsMap.add point point map
      | _ -> map
  in
  let new_m = m |> augment p |> augment q in
  new_m |> PairsMap.add (repr new_m p) (repr new_m q)

let group map =
  let aux key a acc =
    let inner grp x = grp |> join key x in
    neighbours key a |> List.fold_left inner acc
  in PairsMap.fold aux map PairsMap.empty

let update_b map set =
  let in_m p = PairsMap.mem p map in
  let in_s p = PairsSet.mem p set in
  let grouped = group map in
  let subcircuit p = repr grouped p in
  let the direction p point =
    let neighbour = direction point in
    if PairsSet.mem neighbour set then false
    else p (PairsMap.find_opt neighbour map)
  in
  let dot_neighbours p = neighbours p '.' |> List.filter in_s in
  let map_neighbours p =
       (if the left  points_right p then List.cons (left  p) else (fun x -> x))
    @@ (if the right points_left  p then List.cons (right p) else (fun x -> x))
    @@ (if the up    points_down  p then List.cons (up    p) else (fun x -> x))
    @@ (if the down  points_up    p then List.cons (down  p) else (fun x -> x))
    []
  in
  let parts x =
    map_neighbours x
    |> List.map subcircuit
    |> PairsSet.of_list
  in
  let handle (m, s) item =
    let is_safe x = PairsSet.disjoint (parts item) (parts x) in
    let (safe, scary) = dot_neighbours item |> List.partition is_safe in
    let go (mx, sx) y =
      let around = neighbours item '.' |> List.filter (( <> ) y) in
      let (map_ns, set_ns) = List.partition in_m around in
      let minimap =
        map_ns
        |> List.map (fun x -> (x, PairsMap.find x mx))
        |> PairsMap.of_list
      in
      let miniset =
        set_ns
        |> PairsSet.of_list
        |> PairsSet.inter set
        |> PairsSet.add item
      in
      let (new_m, _) = update minimap miniset in
      match PairsMap.find_opt item new_m with
        | Some c -> (PairsMap.add item c mx, PairsSet.remove item sx)
        | _ -> (mx, sx)
    in scary |> List.fold_left go (m, s)
  in
  let (m2, s2) = List.fold_left handle (map, set) (PairsSet.to_list set) in
  fixpoint_update m2 s2

let rec fixpoint_update_b m s =
  let next = update_b m s in
  if PairsSet.cardinal s = PairsSet.cardinal (snd next) then next
  else (fixpoint_update_b[@tail_call]) (fst next) (snd next)

let solved = fixpoint_update_b (fst partial) (snd partial)

let part_b =
  fst solved
  |> PairsMap.mapi cost
  |> (fun m -> PairsMap.fold (fun _ -> ( + )) m 0)

let () =
  print_int part_a;
  print_string "\t";
  print_int part_b;
  print_endline ""
