module IntMap = Map.Make(Int)
module IntSet = Set.Make(Int)

let connect map x y =
  let aux a = function
    | Some s -> s |> IntSet.add a |> Option.some
    | _ -> IntSet.singleton a |> Option.some
  in
  map
  |> IntMap.update x (aux y)
  |> IntMap.update y (aux x)

let[@tail_mod_cons] rec numbers string =
  let is_nondigit x = not @@ Char.Ascii.is_digit x in
  let (_, r) = String.cut_first_while is_nondigit string in
  let (digits, rest) = String.cut_first_while Char.Ascii.is_digit r in
  if String.is_empty digits then
    []
  else
    int_of_string digits :: (numbers[@tail_call]) rest

let make_graph =
  let aux map string = match numbers string with
    | h :: t -> t |> List.fold_left (fun m -> connect m h) map
    | _ -> map
  in List.fold_left aux IntMap.empty

let input = stdin |> In_channel.input_lines |> make_graph

let corners =
  IntMap.filter (fun _ set -> IntSet.cardinal set = 2)

let first_row map =
  let[@tail_mod_cons] rec aux seen piece =
    let neighbours = IntSet.diff (IntMap.find piece map) seen in
    if IntSet.cardinal neighbours < 2 then
      [piece]
    else
      let is_edge i = IntSet.cardinal (IntMap.find i map) < 4 in
      let next_piece = neighbours |> IntSet.filter is_edge |> IntSet.choose in
      let new_seen = IntSet.add piece seen in
      piece :: (aux[@tail_call]) new_seen next_piece
  in corners map |> IntMap.choose |> fst |> aux IntSet.empty

let engrid map =
  let bottom = first_row map in
  let next_row seen = function
    | h :: t ->
      let keep_unseen set = IntSet.diff set seen in
      if IntMap.find h map |> keep_unseen |> IntSet.is_empty then
        Option.None
      else
        let next x = IntMap.find x map |> keep_unseen |> IntSet.choose in
        (h :: t) |> List.map next |> Option.some
    | _ -> Option.None
  in
  let rec aux seen acc row = match next_row seen row with
    | Some r -> (aux[@tail_call])
                (r |> IntSet.of_list |> IntSet.union seen)
                (row :: acc)
                r
    | _ -> row :: acc
  in
  aux (IntSet.of_list bottom) [] bottom

let grid = input |> engrid

let part_a =
  let n = List.length grid / 2 in
  List.nth (List.nth grid n) n

let location n g =
  let len = List.length g in
  List.concat g
  |> List.mapi Pair.make
  |> List.filter (fun (_, x) -> x = n)
  |> List.map fst
  |> List.hd
  |> (fun i -> (i/len, i mod len))

let print_pair (x,y) =
  print_int x;
  print_string ",";
  print_int y

let delta (x0,y0) (x1,y1) = (x1-x0, y1-y0)

let is_aligned g =
  let p1 = location 1 g in
  let p2 = location 2 g in
  let p3 = location 3 g in
  let d12 = delta (47,30) (29,59) in
  let d13 = delta (47,30) (56,35) in
  let d23 = delta (29,59) (56,35) in
  delta p1 p2 = d12 && delta p1 p3 = d13 && delta p2 p3 = d23

let rotate xss =
  xss
  |> List.map List.to_seq
  |> List.to_seq
  |> Seq.transpose
  |> List.of_seq
  |> List.map List.of_seq
  |> List.rev

let rec align g =
  if is_aligned g then
    g
  else
    let reversed = List.rev g in
    if is_aligned reversed then
      reversed
    else
      (align[@tail_call]) @@ rotate g

let part_b =
  let aligned = align grid in
  let p1 = location 1 aligned in
  let (dx,dy) = delta p1 (47, 30) in
  let (x, y) = location 2026 aligned in
  (x + dx, y + dy)

let () =
  print_int part_a;
  print_string "\t";
  print_pair part_b;
  print_endline ""
