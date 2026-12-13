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

type truth = False | Unknown | True
let necessarily p x = p x = True
let possibly p x = p x <> False

let parse lines =
  let parse_char (row, col, m) = function
    | '#' -> (row, col + 1, m)
    |  c  -> (row, col + 1, PairsMap.add (row, col) c m)
  in
  let parse_line (row, m) str =
    let (_, _, m2) =
      str
      |> String.to_seq
      |> Seq.fold_left parse_char (row, 0, m)
    in (row + 1, m2)
  in List.fold_left parse_line (0, PairsMap.empty) lines |> snd

let up    (r, c) = (r - 1, c)
let down  (r, c) = (r + 1, c)
let left  (r, c) = (r, c - 1)
let right (r, c) = (r, c + 1)

let extend p = function
  | '|' -> [up    p; down  p] |> PairsSet.of_list
  | '-' -> [left  p; right p] |> PairsSet.of_list
  | 'F' -> [right p; down  p] |> PairsSet.of_list
  | 'J' -> [left  p; up    p] |> PairsSet.of_list
  | 'L' -> [right p; up    p] |> PairsSet.of_list
  | '7' -> [down  p; left  p] |> PairsSet.of_list
  | '.' -> [up    p; down  p; left p; right p] |> PairsSet.of_list
  | _ -> PairsSet.empty

let neighbours map p = match PairsMap.find_opt p map with
  | Some c -> extend p c
  | _ -> PairsSet.empty

let connects_to map p q =
  if PairsMap.find_opt q map = Some '.' then Unknown
  else if
    neighbours map q
    |> PairsSet.filter (( = ) p)
    |> PairsSet.is_empty
  then False
  else True

let char_of p map =
  let good c =
    extend p c
    |> PairsSet.for_all (necessarily (connects_to map p))
  in
  let anti c =
    extend p c
    |> PairsSet.for_all (Fun.negate (possibly (connects_to map p)))
  in
  if      good '|' || anti '-' then '|'
  else if good '-' || anti '|' then '-'
  else if good 'F' || anti 'J' then 'F'
  else if good 'J' || anti 'F' then 'J'
  else if good 'L' || anti '7' then 'L'
  else if good '7' || anti 'L' then '7'
  else '.'

let update map =
  let go p a = if a = '.' then char_of p map else a in
  PairsMap.mapi go map

let input = stdin |> In_channel.input_lines |> parse

let rec fixpoint_update m =
  let dots x = PairsMap.filter (fun _ a -> a = '.') x |> PairsMap.cardinal in
  let next = update m in
  if dots m = dots next then next
  else (fixpoint_update[@tail_call]) next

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

let partial = fixpoint_update input

let part_a =
  PairsMap.mapi cost partial |> Fun.flip (PairsMap.fold (fun _ -> ( + ))) 0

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
    if a = '.' then acc
    else
      extend key a
      |> PairsSet.filter (necessarily (connects_to map key))
      |> PairsSet.to_list
      |> List.fold_left inner acc
  in PairsMap.fold aux map PairsMap.empty

let update_b map =
  let handle (groups, m) item =
    let grps x =
      neighbours m x
      |> PairsSet.filter (necessarily (connects_to m x))
      |> PairsSet.map (repr groups)
    in
    let (non_dot, dot) =
      neighbours m item
      |> PairsSet.filter    (possibly    (connects_to m item))
      |> PairsSet.partition (necessarily (connects_to m item))
    in
    let shares_group y = not @@ PairsSet.disjoint (grps item) (grps y) in
    match dot |> PairsSet.filter shares_group |> PairsSet.to_list with
      | [] -> (groups, m)
      | y :: _ ->
        let held key =
          key = item || PairsSet.mem key non_dot || PairsSet.mem key dot
        in
        let new_c =
          PairsMap.filter (fun k _ -> held k) m
          |> PairsMap.remove y
          |> char_of item
        in
        match new_c with
          | '.' -> (groups, m)
          | c ->
            ( PairsSet.fold (fun a g -> join a item g) non_dot groups
            , PairsMap.add item c m
            )
  in
  map
  |> PairsMap.filter (fun _ a -> a = '.')
  |> PairsMap.bindings
  |> List.map fst
  |> List.fold_left handle (group map, map)
  |> snd
  |> fixpoint_update

let rec fixpoint_update_b m =
  let dots x = PairsMap.filter (fun _ a -> a = '.') x |> PairsMap.cardinal in
  let next = update_b m in
  if dots m = dots next then next
  else (fixpoint_update_b[@tail_call]) next

let solved = fixpoint_update_b partial

let part_b =
  PairsMap.mapi cost solved |> Fun.flip (PairsMap.fold (fun _ -> ( + ))) 0

let () =
  print_int part_a;
  print_string "\t";
  print_int part_b;
  print_endline ""
