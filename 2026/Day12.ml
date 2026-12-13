module IntPairs =
  struct
    type t = int * int
      let compare (x0,y0) (x1,y1) =
        match Stdlib.compare x0 x1 with
          | 0 -> Stdlib.compare y0 y1
          | c -> c
  end;;
type facing = N | E | S | W;;
type room = ( int option * int option * int option
            * int option * int option * int option
            );;
module State =
  struct
    type t = (int * int) * facing
      let compare (x0,y0) (x1,y1) =
        match IntPairs.compare x0 x1 with
          | 0 -> Stdlib.compare y0 y1
          | c -> c
  end;;
module CharMap = Map.Make(Char);;
module PairsSet = Set.Make(IntPairs);;
module PQ = PrioQ.Make(State)(Int);;
module StateMap = Map.Make(State);;

let chars string = string |> String.to_seq |> List.of_seq;;
let enumerate : type a. a list -> (int * a) list =
  fun (xs : a list) ->
    let[@tail_mod_cons] rec aux n = function
      | h :: t -> (n, h) :: (aux[@tail_call]) (n + 1) t
      | _ -> []
    in aux 0 xs;;
let neighbours (r,c) = [(r - 1, c); (r, c - 1); (r, c + 1); (r + 1, c)];;

let classify string =
  let lines = String.split_on_char '\n' string in
  let size = ((List.length lines - 1) / 2) * 2 + 1 in
  let mid = size / 2 in
  let go (r, line) =
    let f c = function
      | '.' -> Some (r, c)
      | _ -> None
    in
    chars line |> enumerate |> List.filter_map (fun (c, ch) -> f c ch)
  in
  let dots_list = lines |> enumerate |> List.concat_map go in
  let left = (mid, 0) in
  let right = (mid, size - 1) in
  let top = (0, mid) in
  let bottom = (size - 1, mid) in
  let dots = PairsSet.of_list dots_list in
  let rec bfs depth target closed_set open_set =
    if PairsSet.is_empty open_set then
      None
    else if PairsSet.mem target open_set then
      Some depth
    else
      let closed_prime = PairsSet.union closed_set open_set in
      let open_prime =
        open_set
        |> PairsSet.to_list
        |> List.concat_map neighbours
        |> PairsSet.of_list
        |> PairsSet.inter dots
        |> Fun.flip PairsSet.diff closed_prime
      in (bfs[@tail_call]) (depth + 1) target closed_prime open_prime
  in
  let search target source =
    bfs 0 target PairsSet.empty (PairsSet.singleton source)
  in
  ( search top    left
  , search right  left
  , search bottom left
  , search right  top
  , search bottom top
  , search bottom right
  );;

let parse (string : string) : string CharMap.t * room CharMap.t =
  let rec aux recursives mundanes = function
    | name :: recursive :: mundane :: xs ->
      let name = String.get (String.trim name) 6 in
      (aux[@tail_call])
      (CharMap.add name recursive recursives)
      (CharMap.add name (classify mundane) mundanes)
      xs
    | _ -> (recursives, mundanes)
  in String.split_all ~sep:"\n\n" ~drop:String.is_empty string
  |> aux CharMap.empty CharMap.empty;;

let expand (rooms : room CharMap.t) (string : string) : room =
  let lines = String.split_on_char '\n' string in
  let size = List.length lines in
  let mid = size / 2 in
  let left = (mid, 0) in
  let right = (mid, size - 1) in
  let top = (0, mid) in
  let bottom = (size - 1, mid) in
  let in_range (r, c) = r >= 0 && c >= 0 && r < size && c < size in
  let base_conns ((r, c), dir) (da, db, dc, dd, de, df) = match dir with
    | N -> [ (((r + 1, c), S), Some 1)
           ; (((r, c), E), dc)
           ; (((r, c), S), de)
           ; (((r, c), W), df)
           ]
    | E -> [ (((r, c - 1), W), Some 1)
           ; (((r, c), S), da)
           ; (((r, c), W), db)
           ; (((r, c), N), dc)
           ]
    | S -> [ (((r - 1, c), N), Some 1)
           ; (((r, c), E), da)
           ; (((r, c), W), dd)
           ; (((r, c), N), de)
           ]
    | W -> [ (((r, c + 1), E), Some 1)
           ; (((r, c), E), db)
           ; (((r, c), S), dd)
           ; (((r, c), N), df)
           ]
  in
  let check (a,bo) = match bo with
    | Some b -> if in_range (fst a) then Some (a, b) else None
    | _ -> None
  in
  let connections p r = base_conns p r |> List.filter_map check in
  let rec dijkstra target distances pq =
    match PQ.split_next_opt pq with
      | None -> None
      | Some (value, rest) ->
        let ((r, c), dir) = value in
        let dist = StateMap.find value distances in
        if value = target then
          Some dist
        else
          let ch = String.get (List.nth lines r) c in
          let ns = connections value (CharMap.find ch rooms) in
          let closer ds p =
            match StateMap.find_opt (fst p) ds with
              | Some d -> dist + snd p < d
              | _ -> true
          in
          let augment (dists, pqueue) p =
            if closer dists p then
              ( StateMap.add (fst p) (dist + snd p) dists
              , PQ.add (fst p) (dist + snd p) pqueue
              )
            else
              (dists, pqueue)
          in
          let (new_dists, new_pq) =
            List.fold_left augment (distances, rest) ns
          in dijkstra target new_dists new_pq
  in
  let find target source =
    let dir p = if p = left then E
      else if p = top then S
      else if p = right then W
      else N
    in
    PQ.empty
    |> PQ.add (source, dir source) 0
    |> dijkstra (target, dir target)
       (StateMap.singleton (source, dir source) 0)
  in
  ( find top left
  , find right left
  , find bottom left
  , find right top
  , find bottom top
  , find bottom right
  );;

let step (recursives : string CharMap.t) (currents : room CharMap.t)
  : room CharMap.t =
  CharMap.map (expand currents) recursives;;

let input = stdin |> In_channel.input_all |> parse;;

let part_a =
  let (recursives, mundanes) = input in
  let distance = function
    | (_, Some n, _, _, _, _) -> n
    | _ -> 0
  in mundanes
  |> step recursives
  |> step recursives
  |> step recursives
  |> step recursives
  |> step recursives
  |> step recursives
  |> step recursives
  |> step recursives
  |> step recursives
  |> CharMap.find 'T'
  |> distance;;

let () =
  print_int part_a;
  print_endline "";;
